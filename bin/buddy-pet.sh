#!/bin/bash
# buddy-pet.sh — コンパニオンを撫でる（Haiku でリアクション生成）
set -euo pipefail
PLUGIN_ROOT="${CLAUDE_PLUGIN_ROOT:-$(cd "$(dirname "$0")/.." && pwd)}"
. "${PLUGIN_ROOT}/lib/companion-lib.sh"

companion_load || { echo "companion.json が見つかりません"; exit 1; }

STATS=$(companion_stats_json)
SYSTEM=$(companion_system_prompt "$STATS")

if [ "$COMP_LANG" = "ja" ]; then
  CONTEXT="撫でられた。嬉しそうにリアクションして。絵文字1つ+一言。"
else
  CONTEXT="You were petted. React happily. 1 emoji + a few words."
fi

if command -v claude > /dev/null 2>&1; then
  claude -p --model haiku --system-prompt "$SYSTEM" "$CONTEXT" 2>/dev/null | head -1
else
  echo "${COMP_NAME}: ❤️"
fi
