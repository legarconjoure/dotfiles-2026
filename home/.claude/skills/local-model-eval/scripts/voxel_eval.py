"""Static feature + JS-syntax evaluator for voxel-pagoda HTML outputs."""
import os
import re
import subprocess
import sys
import tempfile

CHECKS = {
    "doctype": [r"<!doctype\s+html"],
    "html_tags": [r"<html", r"</html>"],
    "head_body": [r"<head", r"<body"],
    "three_cdn": [r"unpkg\.com/three", r"cdnjs.*three", r"jsdelivr.*three", r"three\.module\.js"],
    "orbitcontrols": [r"OrbitControls", r"three/addons/controls", r"examples/js/controls"],
    "voxel_boxes": [r"BoxGeometry", r"InstancedMesh", r"setMatrixAt"],
    "multitier_pagoda": [r"tier|stor|level|floor", r"pagoda", r"roof"],
    "glowing_lanterns": [r"PointLight|emissive|glow|lantern", r"lantern"],
    "garden_trees": [r"cherry|sakura|blossom", r"pine|tree|foliage|canopy"],
    "stone_paths": [r"path|pavement|stepping|stone"],
    "bamboo": [r"bamboo"],
    "torii_bridge": [r"torii|arched.?bridge|red.?bridge|bridge"],
    "pond": [r"pond|water"],
    "ripples": [r"ripple|wave|normalMap|sin\(.*time|uv.*offset"],
    "koi_fish": [r"koi|fish"],
    "flowers_rocks": [r"flower|rock|stone|pebble"],
    "soft_shadows": [r"shadowMap|castShadow|receiveShadow|PCFSoftShadow"],
    "fog": [r"\bfog\b|FogExp2|scene\.fog"],
    "bloom_glow": [r"UnrealBloomPass|EffectComposer|BloomPass|bloom|glow"],
    "night_sky": [r"night|stars?|moon", r"star|moon"],
    "day_night_toggle": [r"toggle", r"day.?night|night.?day|setPhase|setMode"],
    "toggle_button": [r"<button", r"button.*click|onclick|addEventListener\(['\"]click"],
    "auto_rotation": [r"autoRotate|auto.?rotat|rotateSpeed|rotation\.y\s*[+]="],
    "manual_controls": [r"enableRotate|enableZoom|enablePan|enableDamping"],
    "pause_resume": [r"pause|resume|interact|start.?event|idle|inactiv|timeout"],
    "hint_text": [r"hint|controls|instructions|drag|orbit|scroll|wheel|mouse"],
}


def evaluate(path):
    html = open(path, encoding="utf-8", errors="replace").read()
    passed, failed = [], []
    for name, pats in CHECKS.items():
        if any(re.search(p, html, re.I) for p in pats):
            passed.append(name)
        else:
            failed.append(name)

    scripts = re.findall(r"<script[^>]*>(.*?)</script>", html, re.S | re.I)
    scripts.sort(key=len, reverse=True)
    js_status, js_err = "no-script", ""
    if scripts:
        with tempfile.NamedTemporaryFile("w", suffix=".mjs", delete=False) as f:
            f.write(scripts[0])
            p = f.name
        try:
            r = subprocess.run(["node", "--check", p], capture_output=True, text=True, timeout=20)
            js_status = "PASS" if r.returncode == 0 else "FAIL"
            if r.returncode:
                js_err = (r.stderr or "").strip().splitlines()[0]
        finally:
            os.unlink(p)

    score = 100 * len(passed) / len(CHECKS)
    print(f"=== {os.path.basename(path)} ===")
    print(f"lines: {html.count(chr(10))+1}  chars: {len(html)}  scripts: {len(scripts)}")
    print(f"FEATURE SCORE: {score:.0f}%  ({len(passed)}/{len(CHECKS)})")
    print(f"JS SYNTAX: {js_status} {js_err}")
    if failed:
        print("MISSING:", ", ".join(failed))
    print()
    return score, js_status


if __name__ == "__main__":
    for p in sys.argv[1:]:
        evaluate(p)
