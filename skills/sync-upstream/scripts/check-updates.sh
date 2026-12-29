#!/usr/bin/env bash
# Check upstream GitHub repos (obra/superpowers & mattpocock/skills) for new commits.
# Uses `git ls-remote` (no GitHub API rate limits) with a short timeout so offline
# sessions never hang.
#
# Usage:
#   bash check-updates.sh           # Human-readable status for both repos
#   bash check-updates.sh --hook    # Silent unless updates exist; prints concise alert
#   bash check-updates.sh --json    # Machine-readable JSON output

set -euo pipefail

MODE="human"
if [[ "${1:-}" == "--hook" ]]; then
  MODE="hook"
elif [[ "${1:-}" == "--json" ]]; then
  MODE="json"
fi

script_dir="$(cd "$(dirname "$0")" && pwd)"
plugin_root="$(cd "${script_dir}/../../.." && pwd)"
state_file="${plugin_root}/upstream-state.json"

if [[ ! -r "$state_file" ]]; then
  if [[ "$MODE" == "hook" ]]; then
    exit 0
  fi
  echo "Error: upstream-state.json not found at $state_file" >&2
  exit 1
fi

python3 - "$state_file" "$MODE" <<'PY'
import json, subprocess, sys

state_file, mode = sys.argv[1], sys.argv[2]
with open(state_file, "r", encoding="utf-8") as f:
    state = json.load(f)

results = []
updates = []

for key, repo in state.get("repos", {}).items():
    url = repo["url"]
    web_url = repo.get("web_url", url.removesuffix(".git"))
    name = repo.get("name", key)
    synced = repo.get("synced_sha", "")
    remote_sha = None
    error = None

    try:
        proc = subprocess.run(
            [
                "git",
                "-c", "http.lowSpeedLimit=1",
                "-c", "http.lowSpeedTime=3",
                "ls-remote",
                url,
                "HEAD",
            ],
            capture_output=True,
            text=True,
            timeout=4,
            env={"GIT_TERMINAL_PROMPT": "0", "PATH": "/usr/bin:/bin:/usr/local/bin:/opt/homebrew/bin"},
        )
        if proc.returncode == 0 and proc.stdout.strip():
            remote_sha = proc.stdout.strip().split()[0]
        else:
            error = (proc.stderr or "unreachable").strip().splitlines()[-1] if proc.stderr else "unreachable"
    except Exception as e:
        error = str(e)

    has_update = bool(remote_sha and synced and remote_sha != synced)
    entry = {
        "key": key,
        "name": name,
        "web_url": web_url,
        "synced_sha": synced,
        "remote_sha": remote_sha,
        "has_update": has_update,
        "error": error,
        "compare_url": f"{web_url}/compare/{synced[:10]}...{remote_sha[:10]}" if has_update else None,
    }
    results.append(entry)
    if has_update:
        updates.append(entry)

if mode == "json":
    print(json.dumps({"has_updates": bool(updates), "repos": results}, indent=2))
elif mode == "hook":
    if updates:
        lines = [
            "Upstream updates detected for prompt-and-pray:",
        ]
        for u in updates:
            lines.append(
                f"- {u['name']}: {u['synced_sha'][:8]} -> {u['remote_sha'][:8]} ({u['compare_url']})"
            )
        lines.append(
            "Invoke prompt-and-pray:sync-upstream to inspect what changed and ask your human partner if they want to update."
        )
        print("\n".join(lines))
else:
    for r in results:
        if r["error"]:
            print(f"[OFFLINE/ERROR] {r['name']}: {r['error']}")
        elif r["has_update"]:
            print(f"[UPDATE AVAILABLE] {r['name']}: {r['synced_sha'][:8]} -> {r['remote_sha'][:8]}")
            print(f"  Compare: {r['compare_url']}")
        else:
            print(f"[UP TO DATE] {r['name']}: {r['synced_sha'][:8]}")
PY
