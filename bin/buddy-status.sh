#!/bin/bash
# buddy-status.sh — ステータス表示（ASCIIアート付き）
set -euo pipefail
PLUGIN_ROOT="${CLAUDE_PLUGIN_ROOT:-$(cd "$(dirname "$0")/.." && pwd)}"
COMPANION_FILE="${PLUGIN_ROOT}/companion.json"

python3 -c "
import json, sys
sys.path.insert(0, '${PLUGIN_ROOT}/lib')
from sprites import get_sprite

with open('${COMPANION_FILE}') as f:
    d = json.load(f)
name = d.get('name', '?')
species = d.get('species', '?')
personality = d.get('personality', '?')
lang = d.get('language', '?')
hatched = d.get('hatchedAt')

sprite = get_sprite(species)

p_short = personality[:40] + '...' if len(personality) > 40 else personality
h_str = hatched[:10] if hatched else '未孵化'

info = [
    f'{name}',
    f'━━━━━━━━━━━━━━━━━',
    f'種族: {species}',
    f'性格: {p_short}',
    f'言語: {lang}',
    f'孵化: {h_str}',
    f'━━━━━━━━━━━━━━━━━',
]

for i in range(max(len(sprite), len(info))):
    s = sprite[i] if i < len(sprite) else '            '
    inf = info[i] if i < len(info) else ''
    print(f'  {s:<12} {inf}')
"
