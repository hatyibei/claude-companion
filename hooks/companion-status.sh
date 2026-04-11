#!/bin/bash
# companion-status.sh — statusLine 用。ミニスプライト + Haiku で気分を生成
# 5分キャッシュで呼び出し回数を抑制

set -euo pipefail

PLUGIN_ROOT="${CLAUDE_PLUGIN_ROOT:-$(cd "$(dirname "$0")/.." && pwd)}"
COMPANION_FILE="${PLUGIN_ROOT}/companion.json"
CACHE_FILE="/tmp/companion-status-cache"
CACHE_TTL=300

if [ ! -f "$COMPANION_FILE" ]; then
  echo ""
  exit 0
fi

NAME=$(python3 -c "import json; print(json.load(open('${COMPANION_FILE}')).get('name',''))" 2>/dev/null || echo "")
if [ -z "$NAME" ]; then echo ""; exit 0; fi

# キャッシュ有効ならそれを返す
if [ -f "$CACHE_FILE" ]; then
  CACHE_AGE=$(( $(date +%s) - $(stat -c %Y "$CACHE_FILE" 2>/dev/null || stat -f %m "$CACHE_FILE" 2>/dev/null || echo 0) ))
  if [ "$CACHE_AGE" -lt "$CACHE_TTL" ]; then
    cat "$CACHE_FILE"
    exit 0
  fi
fi

SPECIES=$(python3 -c "import json; print(json.load(open('${COMPANION_FILE}')).get('species','creature'))" 2>/dev/null || echo "creature")
LANG=$(python3 -c "import json; print(json.load(open('${COMPANION_FILE}')).get('language','ja'))" 2>/dev/null || echo "ja")
HOUR=$(date +%H)

# ミニスプライト取得
MINI=$(python3 -c "
import sys
sys.path.insert(0, '${PLUGIN_ROOT}/lib')
from sprites import get_mini_sprite
lines = get_mini_sprite('${SPECIES}')
print(lines[0])
print(lines[1])
" 2>/dev/null || echo "")

# 気分生成
MOOD=""
if command -v claude > /dev/null 2>&1; then
  if [ "$LANG" = "ja" ]; then
    MOOD=$(claude -p --model haiku "あなたは${NAME}という${SPECIES}。皮肉屋。現在${HOUR}時。今の気分を絵文字1つ+8文字以内で返せ。セリフだけ。" 2>/dev/null | head -1)
  else
    MOOD=$(claude -p --model haiku "You are ${NAME}, a ${SPECIES}. Snarky. It's ${HOUR}:00. Your mood in 1 emoji + under 8 words. Just the line." 2>/dev/null | head -1)
  fi
fi

MOOD="${MOOD:-🐾}"

# 出力: ミニスプライト1行目 + 名前 + 気分 / ミニスプライト2行目
if [ -n "$MINI" ]; then
  MINI_L1=$(echo "$MINI" | head -1)
  MINI_L2=$(echo "$MINI" | tail -1)
  RESULT="${MINI_L1} ${NAME} ${MOOD}
${MINI_L2}"
else
  RESULT="${NAME} ${MOOD}"
fi

echo "$RESULT" > "$CACHE_FILE"
echo "$RESULT"
