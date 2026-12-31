#!/usr/bin/env python3
"""Check merge status of GitHub PRs in ai-dynamo/dynamo repo using gh CLI."""

import json
import subprocess
import sys


def check_pr(pr_number: str) -> dict:
    """Check a single PR's merge status."""
    try:
        result = subprocess.run(
            ["gh", "pr", "view", pr_number, "--repo", "ai-dynamo/dynamo",
             "--json", "number,state,mergedAt,title"],
            capture_output=True, text=True, timeout=15
        )
        if result.returncode == 0:
            data = json.loads(result.stdout)
            return {
                "number": data.get("number"),
                "state": data.get("state"),
                "merged": data.get("state") == "MERGED",
                "mergedAt": data.get("mergedAt"),
                "title": data.get("title", ""),
            }
        else:
            return {"number": int(pr_number), "state": "ERROR", "merged": False, "error": result.stderr.strip()}
    except Exception as e:
        return {"number": int(pr_number), "state": "ERROR", "merged": False, "error": str(e)}


def main():
    if len(sys.argv) < 2:
        print("Usage: check_prs.py <PR1> [PR2] [PR3] ...", file=sys.stderr)
        sys.exit(1)

    pr_numbers = sys.argv[1:]
    results = {}
    for pr in pr_numbers:
        pr = pr.strip()
        if not pr:
            continue
        results[pr] = check_pr(pr)

    print(json.dumps(results, indent=2))


if __name__ == "__main__":
    main()
