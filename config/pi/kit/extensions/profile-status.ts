import { basename } from "node:path";
import type { ExtensionAPI } from "@earendil-works/pi-coding-agent";

// Shows the active pi profile (from PI_CODING_AGENT_DIR) in the footer.
export default function (pi: ExtensionAPI) {
	pi.on("session_start", (_event, ctx) => {
		const dir = process.env.PI_CODING_AGENT_DIR;
		// \uf2c1 = Nerd Font id badge
		ctx.ui.setStatus("profile", `\uf2c1 ${dir ? basename(dir) : "default"}`);
	});
}
