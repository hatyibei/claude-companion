#!/bin/bash
# companion-greet.sh — claude CLI (Haiku) でコンパニオンのセリフを生成
# SessionStart/Stop フックから呼ばれる

set -euo pipefail

PLUGIN_ROOT="${CLAUDE_PLUGIN_ROOT:-$(cd "$(dirname "$0")/.." && pwd)}"
. "${PLUGIN_ROOT}/lib/companion-lib.sh"

MODE="${1:-start}"

companion_load || exit 0
[ -z "$COMP_NAME" ] && exit 0

HOUR=$(date +%H)
STATS=$(companion_stats_json)
SYSTEM=$(companion_system_prompt "$STATS")

if [ "$COMP_LANG" = "ja" ]; then
  if [ "$MODE" = "start" ]; then
    CONTEXT="セッション開始。現在${HOUR}時。挨拶して。"
  else
    CONTEXT="セッション終了。現在${HOUR}時。労うか寝ろと言って。"
  fi
else
  if [ "$MODE" = "start" ]; then
    CONTEXT="Session starting. Current time: ${HOUR}:00. Greet the user."
  else
    CONTEXT="Session ending. Current time: ${HOUR}:00. Say goodbye."
  fi
fi

if command -v claude > /dev/null 2>&1; then
  MSG=$(claude -p --model haiku --system-prompt "$SYSTEM" "$CONTEXT" 2>/dev/null | head -1)

  if [ -n "$MSG" ]; then
    MSG_ESC=$(companion_json_escape "$MSG")
    echo "{\"systemMessage\": ${MSG_ESC}}"
    exit 0
  fi
fi

# フォールバック
if [ "$MODE" = "start" ]; then
  echo "{\"systemMessage\": \"${COMP_NAME}: hey.\"}"
else
  echo "{\"systemMessage\": \"${COMP_NAME}: bye.\"}"
fi
