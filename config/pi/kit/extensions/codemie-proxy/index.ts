/**
 * CodeMie Proxy Extension for pi
 *
 * Reads ~/.codemie/proxy-daemon.json at startup and registers the running
 * codemie-proxy as an Anthropic-compatible provider. The proxy handles SSO
 * auth, header injection, metrics sync, and MCP OAuth — pi just talks to it
 * like any other Anthropic endpoint.
 *
 * Architecture:
 *   pi → codemie-proxy (localhost:PORT) → codemie.lab.epam.com/code-assistant-api → LLMs
 */

import type { ExtensionAPI } from "@earendil-works/pi-coding-agent";
import * as fs from "fs";
import * as os from "os";
import * as path from "path";

// Shape of ~/.codemie/proxy-daemon.json
interface ProxyDaemon {
  pid: number;
  port: number;
  url: string;
  profile: string;
  gatewayKey: string;
  targetUrl: string;
  provider: string;
  clientType: string;
  startedAt: string;
}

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

export default async function (pi: ExtensionAPI) {
  // 1. Read proxy daemon state file
  const daemonFile = path.join(os.homedir(), ".codemie", "proxy-daemon.json");

  let daemon: ProxyDaemon;
  try {
    const raw = fs.readFileSync(daemonFile, "utf-8");
    daemon = JSON.parse(raw) as ProxyDaemon;
  } catch {
    // Proxy not running or not configured — skip registration silently
    return;
  }

  const proxyUrl = daemon.url; // e.g. "http://127.0.0.1:4001"
  const apiKey = daemon.gatewayKey; // "codemie-proxy"

  // 2. Fetch live model list from the proxy
  let modelIds: string[] = [];
  try {
    const res = await fetch(`${proxyUrl}/v1/models`, {
      headers: { Authorization: `Bearer ${apiKey}` },
      signal: AbortSignal.timeout(5000),
    });
    const payload = (await res.json()) as { data: OpenAIModel[] };
    modelIds = payload.data
      .map((m) => m.id)
      // Skip embedding models — they're not chat models
      .filter((id) => !id.includes("embedding") && id !== "codemie");
  } catch {
    // Proxy running but models endpoint failed — use safe fallback set
    modelIds = [
      "claude-sonnet-4-6",
      "claude-opus-4-7",
      "claude-haiku-4-5-20251001",
      "deepseek-r1",
      "gpt-5.4-2026-03-05",
      "gemini-3.1-pro",
    ];
  }

  // 3. Build model definitions
  const models = modelIds.map((id) => ({
    id,
    name: modelDisplayName(id),
    reasoning: REASONING_MODELS.has(id),
    input: (IMAGE_CAPABLE_MODELS.has(id) ? ["text", "image"] : ["text"]) as ("text" | "image")[],
    cost: { input: 0, output: 0, cacheRead: 0, cacheWrite: 0 }, // billed via SSO quota
    contextWindow: getContextWindow(id),
    maxTokens: getMaxTokens(id),
  }));

  // 4. Register the provider
  // The proxy only validates the Authorization: Bearer header, not x-api-key.
  // Pi's anthropic-messages API sends x-api-key, which the proxy rejects with 401.
  // Use openai-completions so pi sends Authorization: Bearer, which the proxy accepts.
  pi.registerProvider("codemie-proxy", {
    name: `CodeMie (${daemon.profile})`,
    baseUrl: proxyUrl,
    apiKey: apiKey,
    api: "openai-completions",
    compat: {
      supportsDeveloperRole: false,
      supportsReasoningEffort: false,
    },
    models,
  });

  // 5. Strip stream_options when stream=false — Azure rejects it otherwise
  pi.on("before_provider_request", (event) => {
    if (event.provider !== "codemie-proxy") return undefined;
    const payload = event.payload as Record<string, unknown>;
    if (!payload.stream && payload.stream_options !== undefined) {
      const { stream_options: _, ...rest } = payload;
      return rest;
    }
    return undefined;
  });
}
