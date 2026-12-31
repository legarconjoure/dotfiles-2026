import type { ExtensionAPI } from "@earendil-works/pi-coding-agent";
import type { AssistantMessage } from "@earendil-works/pi-ai";

export default function (pi: ExtensionAPI) {
  pi.on("session_shutdown", async (event, ctx) => {
    if (!["quit", "exit", "complete"].includes(event.reason)) return;

    let inputTokens = 0;
    let outputTokens = 0;
    let totalCost = 0;
    let messageCount = 0;

    for (const entry of ctx.sessionManager.getBranch()) {
      if (entry.type === "message") {
        messageCount++;
        if (entry.message.role === "assistant") {
          const m = entry.message as AssistantMessage;
          inputTokens += m.usage?.input ?? 0;
          outputTokens += m.usage?.output ?? 0;
          totalCost += m.usage?.cost?.total ?? 0;
        }
      }
    }

    const contextUsage = ctx.getContextUsage();
    const percent = contextUsage
      ? ((contextUsage.tokens / contextUsage.contextWindow) * 100).toFixed(1)
      : "N/A";

    const sessionFile = ctx.sessionManager.getSessionFile();
    const sessionId = sessionFile
      ? sessionFile.split("/").pop()?.replace(/\.jsonl$/, "") ?? "ephemeral"
      : "ephemeral";

    console.log("\n=== Session Summary ===");
    console.log(`Session: ${sessionId}`);
    console.log(`Messages: ${messageCount}`);
    console.log(`Input tokens: ${inputTokens.toLocaleString()}`);
    console.log(`Output tokens: ${outputTokens.toLocaleString()}`);
    console.log(`Total cost: $${totalCost.toFixed(4)}`);
    console.log(`Context usage: ${percent}%`);
    console.log("=======================\n");
  });
}
