/**
 * CodeMie Proxy Extension for pi
 *
 * Registers codemie-proxy as an OpenAI-compatible provider from a saved copy of
 * its model list, without touching the proxy. The proxy is checked, and started
 * if down, only when a CodeMie request is about to be sent. The proxy handles
 * SSO auth, header injection, metrics sync, and MCP OAuth.
 *
 * Architecture:
 *   pi → codemie-proxy (localhost:PORT) → codemie.lab.epam.com/code-assistant-api → LLMs
 */

import type { ExtensionAPI } from "@earendil-works/pi-coding-agent";
import { execFile } from "child_process";
import * as fs from "fs";
import * as os from "os";
import * as path from "path";
import { promisify } from "util";

// The fields used from ~/.codemie/proxy-daemon.json
interface Endpoint {
  url: string;
  gatewayKey: string;
  profile: string;
}

// ~/.codemie/pi-models.json: what is needed to register without a running proxy
interface Cache extends Endpoint {
  modelIds: string[];
}

const PROVIDER = "codemie-proxy";
const START_TIMEOUT_MS = 30_000;

const DEFAULT_CACHE: Cache = {
  url: "http://127.0.0.1:4001",
  gatewayKey: "codemie-proxy",
  profile: "default",
  modelIds: [
    "claude-sonnet-4-6",
    "claude-opus-4-7",
    "claude-haiku-4-5-20251001",
    "deepseek-r1",
    "gpt-5.4-2026-03-05",
    "gemini-3.1-pro",
  ],
};

// Shape of the /v1/models OpenAI-compatible response
interface OpenAIModel {
  id: string;
  object: string;
  created: number;
  owned_by: string;
}

// Models we know have vision/image input support
const IMAGE_CAPABLE_MODELS = new Set([
  "claude-sonnet-4-6",
  "claude-sonnet-4-5-20250929",
  "claude-opus-4-5-20251101",
  "claude-opus-4-6-20260205",
  "claude-opus-4-7",
  "claude-haiku-4-5-20251001",
  "claude-4-5-sonnet",
  "claude-4-5-sonnet-vertex",
  "claude-sonnet-4-6-vertex",
  "claude-opus-4-6-vertex",
  "gpt-4.1",
  "gpt-4-vision",
  "gpt-5-2025-08-07",
  "gpt-5.4-2026-03-05",
  "gpt-5.5-2026-04-24",
  "gemini-3-flash",
  "gemini-3.1-flash-image-preview",
  "gemini-3.1-pro",
]);

// Models that support extended reasoning/thinking
const REASONING_MODELS = new Set([
  "claude-opus-4-7",
  "claude-opus-4-6-20260205",
  "claude-opus-4-6-vertex",
  "deepseek-r1",
  "o1",
  "o3-mini",
  "o3-2025-04-16",
  "o4-mini-2025-04-16",
  "gemini-3.1-pro",
  "moonshotai.kimi-k2.5",
]);

// Context window sizes (tokens) by model prefix/name
function getContextWindow(id: string): number {
  if (id.startsWith("claude-opus-4-7") || id.startsWith("claude-opus-4-6") || id.startsWith("claude-sonnet-4-6")) return 200000;
  if (id.startsWith("claude")) return 200000;
  if (id.startsWith("gpt-5") || id.startsWith("gpt-4")) return 128000;
  if (id.startsWith("gemini-3.1")) return 1000000;
  if (id.startsWith("gemini")) return 128000;
  if (id.startsWith("deepseek")) return 64000;
  if (id.startsWith("o1") || id.startsWith("o3") || id.startsWith("o4")) return 128000;
  if (id.includes("kimi")) return 131072;
  if (id.includes("qwen")) return 131072;
  return 128000;
}

function getMaxTokens(id: string): number {
  if (id.startsWith("claude-opus-4-7") || id.startsWith("claude-opus-4-6")) return 32000;
  if (id.startsWith("claude-sonnet-4-6")) return 16384;
  if (id.startsWith("claude")) return 16384;
  if (id.startsWith("gpt-5.5")) return 32768;
  if (id.startsWith("gpt-5")) return 16384;
  if (id.startsWith("gpt-4")) return 8192;
  if (id.startsWith("gemini-3.1")) return 16384;
  if (id.startsWith("gemini")) return 8192;
  if (id.startsWith("deepseek")) return 8192;
  if (id.startsWith("o1") || id.startsWith("o3") || id.startsWith("o4")) return 16384;
  return 8192;
}

function modelDisplayName(id: string): string {
  return `CodeMie: ${id}`;
}

function readJson<T>(file: string): T | undefined {
  try {
    return JSON.parse(fs.readFileSync(file, "utf-8")) as T;
  } catch {
    return undefined;
  }
}

async function isHealthy(url: string): Promise<boolean> {
  try {
    const res = await fetch(`${url}/health`, { signal: AbortSignal.timeout(2000) });
    return res.ok;
  } catch {
    return false;
  }
}

async function fetchModelIds({ url, gatewayKey }: Endpoint): Promise<string[]> {
  const res = await fetch(`${url}/v1/models`, {
    headers: { Authorization: `Bearer ${gatewayKey}` },
    signal: AbortSignal.timeout(5000),
  });
  if (!res.ok) throw new Error(`/v1/models returned ${res.status}`);
  const payload = (await res.json()) as { data: OpenAIModel[] };
  return payload.data
    .map((m) => m.id)
    // Skip embedding models — they're not chat models
    .filter((id) => !id.includes("embedding") && id !== "codemie");
}

export default function (pi: ExtensionAPI) {
  const home = path.join(os.homedir(), ".codemie");
  const daemonFile = path.join(home, "proxy-daemon.json");
  const cacheFile = path.join(home, "pi-models.json");

  const cached = readJson<Cache>(cacheFile);
  // CodeMie was never set up on this machine — skip registration silently
  if (!cached && !fs.existsSync(path.join(home, "codemie-cli.config.json"))) return;

  let current = cached ?? DEFAULT_CACHE;

  const register = () => {
    const models = current.modelIds.map((id) => ({
      id,
      name: modelDisplayName(id),
      reasoning: REASONING_MODELS.has(id),
      input: (IMAGE_CAPABLE_MODELS.has(id) ? ["text", "image"] : ["text"]) as ("text" | "image")[],
      cost: { input: 0, output: 0, cacheRead: 0, cacheWrite: 0 }, // billed via SSO quota
      contextWindow: getContextWindow(id),
      maxTokens: getMaxTokens(id),
    }));

    // The proxy only validates the Authorization: Bearer header, not x-api-key.
    // Pi's anthropic-messages API sends x-api-key, which the proxy rejects with 401.
    // Use openai-completions so pi sends Authorization: Bearer, which the proxy accepts.
    pi.registerProvider(PROVIDER, {
      name: `CodeMie (${current.profile})`,
      baseUrl: current.url,
      apiKey: current.gatewayKey,
      api: "openai-completions",
      compat: {
        supportsDeveloperRole: false,
        supportsReasoningEffort: false,
      },
      models,
    });
  };

  let refreshed = false;

  // Save the live endpoint and model list for this and later sessions
  const refresh = async () => {
    const daemon = readJson<Endpoint>(daemonFile);
    if (!daemon) return;
    const { url, gatewayKey, profile } = daemon;
    const moved = url !== current.url || gatewayKey !== current.gatewayKey;
    if (refreshed && !moved) return;
    const modelIds = await fetchModelIds(daemon);
    current = { url, gatewayKey, profile, modelIds };
    fs.writeFileSync(cacheFile, JSON.stringify(current, null, 2));
    refreshed = true;
    // The request in flight still has the old address; later ones get the new one
    if (moved) register();
  };

  const ensureProxy = async () => {
    const url = readJson<Endpoint>(daemonFile)?.url ?? current.url;
    if (!(await isHealthy(url))) {
      await promisify(execFile)("codemie", ["proxy", "start"], { timeout: START_TIMEOUT_MS });
    }
    await refresh();
  };

  register();

  // Shared so that parallel requests start the proxy once
  let pending: Promise<void> | undefined;

  // Headers hook rather than payload hook: it also covers compaction requests
  pi.on("before_provider_headers", async (_event, ctx) => {
    if (ctx.model?.provider !== PROVIDER) return;
    pending ??= ensureProxy().finally(() => (pending = undefined));
    try {
      await pending;
    } catch (error) {
      const { stderr, message } = error as Error & { stderr?: string };
      const text = `CodeMie proxy is not ready: ${stderr?.trim() || message}\nRun \`codemie proxy start\` to see why.`;
      if (ctx.hasUI) ctx.ui.notify(text, "error");
      else console.error(text);
    }
  });

  // Strip stream_options when stream=false — Azure rejects it otherwise
  pi.on("before_provider_request", (event, ctx) => {
    if (ctx.model?.provider !== PROVIDER) return undefined;
    const payload = event.payload as Record<string, unknown>;
    if (!payload.stream && payload.stream_options !== undefined) {
      const { stream_options: _, ...rest } = payload;
      return rest;
    }
    return undefined;
  });
}
