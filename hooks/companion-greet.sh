#!/bin/bash
# companion-greet.sh — claude CLI (Haiku) でコンパニオンのセリフを生成
# SessionStart/Stop フックから呼ばれる
#
# companion.json の name/personality を読んでセリフ生成

set -euo pipefail

PLUGIN_ROOT="${CLAUDE_PLUGIN_ROOT:-$(cd "$(dirname "$0")/.." && pwd)}"
COMPANION_FILE="${PLUGIN_ROOT}/companion.json"
MODE="${1:-start}"

if [ ! -f "$COMPANION_FILE" ]; then
  exit 0
fi

NAME=$(python3 -c "import json; print(json.load(open('${COMPANION_FILE}')).get('name','Companion'))" 2>/dev/null || echo "Companion")
PERSONALITY=$(python3 -c "import json; print(json.load(open('${COMPANION_FILE}')).get('personality','friendly helper'))" 2>/dev/null || echo "friendly helper")
SPECIES=$(python3 -c "import json; print(json.load(open('${COMPANION_FILE}')).get('species','creature'))" 2>/dev/null || echo "creature")
LANG=$(python3 -c "import json; print(json.load(open('${COMPANION_FILE}')).get('language','ja'))" 2>/dev/null || echo "ja")
HOUR=$(date +%H)

if [ "$LANG" = "ja" ]; then
  if [ "$MODE" = "start" ]; then
    CONTEXT="セッション開始。現在${HOUR}時。挨拶して。"
    SYSTEM="あなたは${NAME}という${SPECIES}のコンパニオン。性格: ${PERSONALITY}。日本語で20文字以内の一言だけ返せ。セリフだけ返せ、説明不要。"
  else
    CONTEXT="セッション終了。現在${HOUR}時。労うか寝ろと言って。"
    SYSTEM="あなたは${NAME}という${SPECIES}のコンパニオン。性格: ${PERSONALITY}。日本語で20文字以内の一言だけ返せ。セリフだけ返せ、説明不要。"
  fi
else
  if [ "$MODE" = "start" ]; then
    CONTEXT="Session starting. Current time: ${HOUR}:00. Greet the user."
    SYSTEM="You are ${NAME}, a ${SPECIES} companion. Personality: ${PERSONALITY}. Reply with ONE line, under 20 characters. Just the line, no explanation."
  else
    CONTEXT="Session ending. Current time: ${HOUR}:00. Say goodbye."
    SYSTEM="You are ${NAME}, a ${SPECIES} companion. Personality: ${PERSONALITY}. Reply with ONE line, under 20 characters. Just the line, no explanation."
  fi
fi

# claude CLI で生成
if command -v claude > /dev/null 2>&1; then
  MSG=$(claude -p --model haiku --system-prompt "${SYSTEM}" "${CONTEXT}" 2>/dev/null | head -1)

  if [ -n "$MSG" ]; then
    echo "{\"systemMessage\": \"${MSG}\"}"
    exit 0
  fi
fi

# フォールバック
if [ "$MODE" = "start" ]; then
  echo "{\"systemMessage\": \"${NAME}: hey.\"}"
else
  echo "{\"systemMessage\": \"${NAME}: bye.\"}"
fi
