// /Users/vince/.local/share/caveman-blocks/bin/caveman-blocks hook --harness generic
// Caveman Blocks for OpenCode. Forwards each bash call to `caveman-blocks hook --harness generic`
// (docs/INTEGRATION.md, layer 1) and appends the one-line hint to the tool output, since OpenCode's
// before-hook has no context field. Never blocks, never rewrites, fails open: without the binary, or
// on any error, OpenCode runs exactly as it would without this file.
//
// Install: `caveman-blocks hooks install --harness opencode` writes this file with the binary path
// baked in, or copy it to ~/.config/opencode/plugins/ or .opencode/plugins/ yourself.
import { spawnSync } from "node:child_process";
import { existsSync } from "node:fs";
import { homedir } from "node:os";
import { join } from "node:path";

const INSTALLED = "/Users/vince/.local/share/caveman-blocks/bin/caveman-blocks";

function binary() {
  for (const p of [INSTALLED, process.env.CAVEMAN_BLOCKS_BIN, join(homedir(), ".local/share/caveman-blocks/bin/caveman-blocks" + (process.platform === "win32" ? ".exe" : ""))]) {
    if (p && existsSync(p)) return p;
  }
  return "caveman-blocks"; // PATH; a missing binary is swallowed by hook()
}

function hook(req) {
  try {
    const r = spawnSync(binary(), ["hook", "--harness", "generic"], {
      input: JSON.stringify({ protocol: 1, harness: "opencode", ...req }),
      encoding: "utf8",
      timeout: 5000,
    });
    return r.status === 0 && r.stdout ? JSON.parse(r.stdout).hint || "" : "";
  } catch {
    return "";
  }
}

// OpenCode 2 plugin contract: a default definition with an id and setup().
// The old V1 named-export factory had no default export and failed to load.
export default {
  id: "caveman-blocks",
  async setup(ctx) {
    const hints = new Map(); // call ID -> hint from the pre phase, delivered after the call
    await ctx?.tool?.hook?.("execute.before", (event) => {
      if (event.tool !== "shell") return;
      const args = event.input ?? {};
      const command = String(args.command ?? "");
      const hint = hook({
        phase: "pre",
        session: event.sessionID,
        call_id: event.id,
        cwd: args.workdir || ctx.location?.directory,
        command,
      });
      if (hint) hints.set(event.id, hint);
    });
    await ctx?.tool?.hook?.("execute.after", (event) => {
      const hint = hints.get(event.id);
      hints.delete(event.id);
      if (!hint || event.status !== "completed") return;
      const content = event.result.content;
      const next = typeof content === "string" ? `${content}\n\n${hint}`
        : Array.isArray(content) ? [...content, { type: "text", text: hint }]
        : hint;
      event.result = { ...event.result, content: next };
    });
  },
};
