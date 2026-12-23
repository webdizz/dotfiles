import { basename } from "node:path";
import type { ExtensionAPI, ExtensionContext } from "@earendil-works/pi-coding-agent";

// Shows the active pi profile (from PI_CODING_AGENT_DIR) after the model in the
// pi-open-tui footer, or as a regular status when that footer is not active.
export default function (pi: ExtensionAPI) {
	const key = "profile";
	let ctx: ExtensionContext | undefined;
	let lifecycle: string | undefined;

	const publish = () => {
		if (!ctx) return;
		const dir = process.env.PI_CODING_AGENT_DIR;
		// \uf2c1 = Nerd Font id badge
		const text = ctx.ui.theme.fg("mdLink", `\uf2c1 ${dir ? basename(dir) : "default"}`);
		ctx.ui.setStatus(key, lifecycle ? undefined : text);
		if (lifecycle) {
			pi.events.emit("open-tui:footer:set", { lifecycle, key, position: { after: "model" }, text });
		}
	};

	pi.events.on("open-tui:footer:state", (data) => {
		const state = data as { available?: boolean; lifecycle?: string } | undefined;
		lifecycle = state?.available ? state.lifecycle : undefined;
		publish();
	});

	pi.on("session_start", (_event, nextCtx) => {
		ctx = nextCtx;
		publish();
		pi.events.emit("open-tui:footer:query", undefined);
	});

	pi.on("session_shutdown", () => {
		ctx = undefined;
		lifecycle = undefined;
	});
}
