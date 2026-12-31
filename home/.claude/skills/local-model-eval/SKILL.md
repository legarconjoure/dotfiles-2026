---
name: local-model-eval
description: Benchmark and compare local LLM servers with the voxel-pagoda code-generation task. Collect server, thinking, speed, intelligence, and memory requirements; run a fixed prompt; then score and render the output. Use when the user asks to test, benchmark, compare, or evaluate a local model served on a port (llama.cpp, Splash, Ollama, vLLM, MLX, or OpenAI-compatible endpoints). Triggers on "test my local model", "benchmark model on 8080", "compare these local models", "voxel pagoda test", or "evaluate intelligence and speed".
argument-hint: "<port or model endpoint>"
allowed-tools: Bash, Read, Write
---

# Local Model Eval

Evaluate a local model on one fixed, hard code-generation task. Report speed and intelligence. Keep the prompt and sampling constants identical across models so results compare.

## Input

`$ARGUMENTS` may be a port (e.g. `8080`), a full URL, or a model ID. If missing, ask the user which endpoint to test.

## Step 0 — Collect requirements before running

Record these for every model. Never skip this step; it explains later differences.

### Server and environment
- Endpoint URL and API shape: OpenAI `/v1/chat/completions`, native `/completion`, or other.
- Engine and version (llama.cpp, Splash, MLX, vLLM, Ollama).
- Model ID, GGUF file, quantization, parameter count, architecture.
- Hardware: chip, RAM, GPU offload, threads.
- Context window, max output tokens, KV-cache quantization.
- Speculative decoding: draft model and acceptance rate.
- Memory cap and memory accounts, if the server exposes them.

Probe with:
```bash
curl -s http://HOST:PORT/v1/models
curl -s http://HOST:PORT/health
curl -s http://HOST:PORT/props          # llama.cpp
curl -s http://HOST:PORT/metrics        # Splash
lsof -nP -iTCP:PORT -sTCP:LISTEN
ps -eo pid,rss,command | grep -i ENGINE
```

### Thinking behavior
- Does the model think? Which knob controls it?
  - llama.cpp: top-level `reasoning_effort` (float) or `chat_template_kwargs`.
  - Splash: top-level `reasoning_effort` string (`minimal|low|medium|high|xhigh`).
  - Some templates force a thinking block; a raw `/completion` assistant prefill (`<|message_model|><|content_text|><!DOCTYPE html>`) can bypass it. Label such runs as "forced direct output": they are diagnostic, not the standard path.
- Which channel carries the final answer: `content` or `reasoning_content`?
- Token cost of thinking on this task. This is often 20k–35k tokens.

### Budget
- Context must exceed thinking tokens + answer tokens. For this task, use **at least 64k context** and **at least 60k max output** when thinking is on. The default 4096 context fails: the model plans until it fills and emits zero answer.
- If the live server has a small context, start a temporary second instance on another port with `-c 65536`. Do not change the user's server. Shut the temp instance down afterward.

## Step 1 — Run the benchmark

Use the fixed prompt in `scripts/prompt.txt`. Do not edit it between models. Use temperature 0.7 and the model's default high thinking effort unless the user asks otherwise.

```bash
python3 ~/.claude/skills/local-model-eval/scripts/bench_chat.py \
  --url http://localhost:8000/v1/chat/completions \
  --model "MODEL_ID" \
  --prompt-file ~/.claude/skills/local-model-eval/scripts/prompt.txt \
  --max-tokens 65536 --effort high --effort-location top \
  --out /tmp/voxel_output.html
```

The script saves reasoning and content separately and prints usage, TTFT, decode tok/s, prompt tok/s, wall time, finish reason, and speculation stats. For llama.cpp use `--effort 0.9 --effort-location top`. Add `--stream` to time streaming chunks. Always capture the answer from `content`; if `content` is empty, inspect `reasoning_content` before declaring failure.

### Memory sampling (optional but recommended)
Start the sampler just before the run:
```bash
zsh ~/.claude/skills/local-model-eval/scripts/mem_sample.sh /tmp/mem.log 1800 PID1,PID2 &
```
It samples RSS and free pages once per second. Pass comma-separated PIDs. After the run report peak RSS and minimum free pages. Native engines often expose better figures at `/metrics` (Splash: `splash_memory_account_bytes`). Prefer the server's own accounts when available.

## Step 2 — Score intelligence

```bash
python3 ~/.claude/skills/local-model-eval/scripts/voxel_eval.py /tmp/voxel_output.html
```

The evaluator checks 26 requirements (HTML structure, Three.js CDN, OrbitControls, voxel boxes, multi-tier pagoda, glowing lanterns, garden trees, stone paths, bamboo, torii bridge, pond, ripples, koi, flowers/rocks, soft shadows, fog, bloom, night sky, day/night toggle, button, auto rotation, manual controls, pause/resume, hint text). It also runs `node --check` on the largest script block.

A truncated file will fail syntax and miss features. Only judge a complete file (doctype and `</html>` present).

### Render check
No browser tool is needed. Headless Chrome with SwiftShader works:
```bash
"/Applications/Google Chrome.app/Contents/MacOS/Google Chrome" \
  --headless=new --no-sandbox --user-data-dir=/tmp/chrome-eval \
  --enable-unsafe-swiftshader --use-gl=angle --use-angle=swiftshader \
  --virtual-time-budget=12000 --enable-logging=stderr --log-level=0 \
  --dump-dom file:///tmp/voxel_output.html > /tmp/dom.html 2> /tmp/chrome.log
grep -E "INFO:CONSOLE" /tmp/chrome.log | grep -viE "GPU stall|GL Driver|CVDisplayLink"
```
Ignore GPU performance warnings. Report real JS errors only. Add `--screenshot=/tmp/render.png --window-size=1280,800` and view the image to confirm the scene is visible, not just error-free.

## Step 3 — Report

Give a short table with: completion tokens, reasoning tokens, answer tokens, decode tok/s, prompt tok/s, TTFT, wall time, speculation acceptance, memory. Then state: feature score, JS syntax result, render result, visual quality notes, and any real code bugs.

Compare against any prior model results with the same fixed prompt. Do not mix a forced-direct-output run with a thinking-enabled run in the same comparison.

## Known failure modes

- **All tokens in reasoning, no answer.** Increase context and max output. Confirm the template is not forcing endless thinking.
- **Output truncated mid-file.** The output window was too small. Re-run, do not score the partial file.
- **`reasoning_effort` ignored.** Try `chat_template_kwargs`, or a system message, or the raw prefill workaround.
- **Engine budget caps context at 4096** (llama.cpp `--engine-budget-mib`). Remove that flag for the temp instance.
- **RSS reads near zero after a run.** macOS pages out an idle process. Use the server's memory metrics instead.
- **Prompt prefix caching** can make a second run look much faster. Report `cached_tokens` and prefer cold runs.
