#!/bin/bash
# companion-lib.sh — 共有ユーティリティ関数
# 各フックから source して使う: . "${PLUGIN_ROOT}/lib/companion-lib.sh"

# companion.json を読み込み、グローバル変数にセット
# Sets: COMP_NAME, COMP_PERSONALITY, COMP_SPECIES, COMP_LANG
companion_load() {
  local companion_file="${PLUGIN_ROOT}/companion.json"
  if [ ! -f "$companion_file" ]; then
    COMP_NAME="" COMP_PERSONALITY="" COMP_SPECIES="" COMP_LANG=""
    return 1
  fi
  eval "$(python3 -c "
import json, shlex
with open('$companion_file') as f:
    d = json.load(f)
print(f'COMP_NAME={shlex.quote(d.get(\"name\",\"\"))}')
print(f'COMP_PERSONALITY={shlex.quote(d.get(\"personality\",\"\"))}')
print(f'COMP_SPECIES={shlex.quote(d.get(\"species\",\"creature\"))}')
print(f'COMP_LANG={shlex.quote(d.get(\"language\",\"ja\"))}')
" 2>/dev/null)" || {
    COMP_NAME="" COMP_PERSONALITY="" COMP_SPECIES="" COMP_LANG=""
    return 1
  }
}

# name:species から決定的にステータスを生成（JSON出力）
companion_stats_json() {
  local name="${1:-$COMP_NAME}"
  local species="${2:-$COMP_SPECIES}"
  python3 -c "
import hashlib, json
seed = f'${name}'.lower() + ':' + f'${species}'.lower()
h = hashlib.md5(seed.encode()).hexdigest()
labels = ['DEBUGGING','PATIENCE','CHAOS','WISDOM','SNARK']
stats = {l: int(h[i*4:(i*4)+4], 16) % 101 for i,l in enumerate(labels)}
print(json.dumps(stats))
" 2>/dev/null
}

# name:species から決定的にレアリティを生成
companion_rarity() {
  local name="${1:-$COMP_NAME}"
  local species="${2:-$COMP_SPECIES}"
  python3 -c "
import hashlib
seed = f'${name}'.lower() + ':' + f'${species}'.lower()
h = hashlib.md5(seed.encode()).hexdigest()
v = int(h[20:24], 16) % 100
if v < 1:    print('Legendary')
elif v < 5:  print('Epic')
elif v < 15: print('Rare')
elif v < 40: print('Uncommon')
else:        print('Common')
" 2>/dev/null
}

# stats を反映した Haiku 用 system prompt を生成
companion_system_prompt() {
  local stats_json="${1:-}"
  python3 -c "
import json, sys

name = sys.argv[1]
species = sys.argv[2]
personality = sys.argv[3]
lang = sys.argv[4]
stats_json = sys.argv[5] if len(sys.argv) > 5 else '{}'

stats = json.loads(stats_json) if stats_json else {}
snark = stats.get('SNARK', 50)
chaos = stats.get('CHAOS', 50)
wisdom = stats.get('WISDOM', 50)
patience = stats.get('PATIENCE', 50)

tone = []
if snark > 75: tone.append('very sarcastic and cutting')
elif snark > 50: tone.append('mildly snarky')
if chaos > 75: tone.append('unpredictable and wild')
elif chaos > 50: tone.append('slightly chaotic')
if wisdom > 75: tone.append('dropping subtle wisdom')
if patience < 25: tone.append('easily irritated')
tone_str = ', '.join(tone) if tone else 'balanced'

if lang == 'ja':
    print(f'あなたは{name}という{species}のコンパニオン。性格: {personality}。トーン: {tone_str}。日本語で20文字以内の一言だけ返せ。セリフだけ返せ、説明不要。')
else:
    print(f'You are {name}, a {species} companion. Personality: {personality}. Tone: {tone_str}. Reply with ONE line, under 20 characters. Just the line, no explanation.')
" "$COMP_NAME" "$COMP_SPECIES" "$COMP_PERSONALITY" "$COMP_LANG" "$stats_json" 2>/dev/null
}

# 文字列を JSON safe にエスケープして出力
companion_json_escape() {
  python3 -c "import json,sys; print(json.dumps(sys.argv[1]))" "$1" 2>/dev/null
}

# テストモード: 引数に "test" を渡すと各関数の出力を表示
if [ "${1:-}" = "test" ]; then
  PLUGIN_ROOT="${PLUGIN_ROOT:-$(cd "$(dirname "$0")/.." && pwd)}"
  echo "=== companion_load ==="
  companion_load
  echo "NAME=$COMP_NAME SPECIES=$COMP_SPECIES LANG=$COMP_LANG"
  echo "PERSONALITY=$COMP_PERSONALITY"
  echo ""
  echo "=== companion_stats_json ==="
  companion_stats_json
  echo ""
  echo "=== companion_rarity ==="
  companion_rarity
  echo ""
  echo "=== companion_system_prompt ==="
  STATS=$(companion_stats_json)
  companion_system_prompt "$STATS"
fi
