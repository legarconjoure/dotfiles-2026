"""Generic benchmark harness for OpenAI-compatible local model servers.

Captures usage, TTFT, decode speed, wall time and speculation stats.
Saves reasoning and final answer to separate files.
"""
import argparse
import json
import re
import time
import urllib.request


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--url", default="http://localhost:8080/v1/chat/completions")
    ap.add_argument("--model", required=True)
    ap.add_argument("--prompt-file", required=True)
    ap.add_argument("--max-tokens", type=int, default=65536)
    ap.add_argument("--temperature", type=float, default=0.7)
    ap.add_argument("--effort", default=None)
    ap.add_argument("--effort-location", choices=["top", "ctk", "none"], default="top")
    ap.add_argument("--out", required=True)
    ap.add_argument("--stream", action="store_true")
    ap.add_argument("--timeout", type=int, default=1800)
    a = ap.parse_args()

    prompt = open(a.prompt_file).read()
    payload = {
        "model": a.model,
        "messages": [{"role": "user", "content": prompt}],
        "max_tokens": a.max_tokens,
        "temperature": a.temperature,
        "stream": a.stream,
    }
    if a.effort is not None:
        if a.effort_location == "top":
            payload["reasoning_effort"] = a.effort
        elif a.effort_location == "ctk":
            payload["chat_template_kwargs"] = {"reasoning_effort": a.effort}
    if a.stream:
        payload["stream_options"] = {"include_usage": True}

    req = urllib.request.Request(
        a.url, data=json.dumps(payload).encode(), headers={"Content-Type": "application/json"}
    )
    t0 = time.time()
    content_parts, reasoning_parts = [], []
    usage, finish, meta = {}, None, {}

    with urllib.request.urlopen(req, timeout=a.timeout) as r:
        if a.stream:
            for raw in r:
                line = raw.decode().strip()
                if not line.startswith("data:"):
                    continue
                data = line[5:].strip()
                if data == "[DONE]":
                    break
                try:
                    d = json.loads(data)
                except Exception:
                    continue
                if d.get("usage"):
                    usage = d["usage"]
                for k in ("metrics", "timings"):
                    if d.get(k):
                        meta[k] = d[k]
                choices = d.get("choices") or []
                if not choices:
                    continue
                ch = choices[0]
                delta = ch.get("delta", {})
                if ch.get("finish_reason"):
                    finish = ch["finish_reason"]
                if delta.get("content"):
                    content_parts.append(delta["content"])
                if delta.get("reasoning_content"):
                    reasoning_parts.append(delta["reasoning_content"])
            result = None
        else:
            result = json.load(r)

    wall = time.time() - t0

    if result:
        msg = result["choices"][0]["message"]
        content = msg.get("content") or ""
        reasoning = msg.get("reasoning_content") or ""
        usage = result.get("usage", {})
        finish = result["choices"][0].get("finish_reason")
        meta = {k: result[k] for k in ("metrics", "timings") if k in result}
    else:
        content = "".join(content_parts)
        reasoning = "".join(reasoning_parts)

    open(a.out, "w").write(content)
    reason_file = a.out.replace(".html", "_reasoning.txt")
    open(reason_file, "w").write(reasoning)

    m = re.search(r"```(?:html)?\s*(.*?)```", content, re.S)
    html = (m.group(1) if m else content).strip()
    html_file = a.out.replace(".html", "_clean.html")
    open(html_file, "w").write(html)

    lat = meta.get("metrics", {}).get("request_latency", {})
    tm = meta.get("timings", {})
    comp = usage.get("completion_tokens", 0)
    print("=== BENCHMARK ===")
    print("finish_reason   :", finish)
    print("usage           :", json.dumps(usage))
    print("ttft_ms         :", lat.get("ttft_ms"))
    print("stream_tps      :", lat.get("stream_tokens_per_second"))
    print("prompt_tps      :", tm.get("prompt_per_second"))
    print("wall_s(client)  :", round(wall, 3))
    print("reasoning chars :", len(reasoning))
    print("content chars   :", len(content))
    print("html chars/lines:", len(html), "/", html.count("\n") + 1)
    print("has doctype     :", "<!doctype html" in html.lower())
    print("has </html>     :", "</html>" in html.lower())
    print("reasoning file  :", reason_file)
    print("clean html      :", html_file)
    if not content:
        print("WARNING: content empty. Inspect the reasoning file.")


if __name__ == "__main__":
    main()
