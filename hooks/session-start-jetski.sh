#!/usr/bin/env bash
# Jetski/Antigravity SessionStart hook for the prompt-and-pray plugin.
# Emits a SessionStartHookResult protojson payload injecting using-superpowers.

set -euo pipefail

plugin_root="${PLUGIN_ROOT:-}"
if [[ -z "$plugin_root" ]]; then
  case "$0" in
    */*) script_dir="${0%/*}" ;;
    *) script_dir="." ;;
  esac
  plugin_root="${script_dir}/.."
fi

skill_md="${plugin_root}/skills/using-prompt-and-pray/SKILL.md"
if [[ ! -r "$skill_md" ]]; then
  exit 0
fi

IFS= read -r -d '' content < "$skill_md" || true
while [[ "$content" == *$'\n' ]]; do
  content="${content%$'\n'}"
done
if [[ -z "$content" ]]; then
  exit 0
fi

s="$content"
s="${s//\\/\\\\}"
s="${s//\"/\\\"}"
s="${s//$'\n'/\\n}"
s="${s//$'\r'/\\r}"
s="${s//$'\t'/\\t}"

header="<EXTREMELY_IMPORTANT>\\nYou have prompt-and-pray.\\n\\n"
header+="**Below is the full content of your 'prompt-and-pray:using-prompt-and-pray'"
header+=" skill - your introduction to using skills:**\\n\\n"

update_block=""
check_script="${plugin_root}/skills/sync-upstream/scripts/check-updates.sh"
if [[ -r "$check_script" ]]; then
  update_raw="$(bash "$check_script" --hook 2>/dev/null || true)"
  if [[ -n "$update_raw" ]]; then
    u="$update_raw"
    u="${u//\\/\\\\}"
    u="${u//\"/\\\"}"
    u="${u//$'\n'/\\n}"
    u="${u//$'\r'/\\r}"
    u="${u//$'\t'/\\t}"
    update_block="\\n\\n<UPSTREAM_UPDATES_AVAILABLE>\\n${u}\\n</UPSTREAM_UPDATES_AVAILABLE>"
  fi
fi

msg="${header}${s}${update_block}\\n</EXTREMELY_IMPORTANT>"

trap '' PIPE
printf '{"injectSteps":[{"systemMessage":{"systemMessage":"%s"}}]}\n' \
  "$msg" 2>/dev/null || true
