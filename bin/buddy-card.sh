#!/bin/bash
# buddy-card.sh — ステータスカード表示（ASCIIアート付き）
set -euo pipefail
PLUGIN_ROOT="${CLAUDE_PLUGIN_ROOT:-$(cd "$(dirname "$0")/.." && pwd)}"
COMPANION_FILE="${PLUGIN_ROOT}/companion.json"

python3 -c "
import hashlib, json, sys
sys.path.insert(0, '${PLUGIN_ROOT}/lib')
from sprites import get_sprite

with open('${COMPANION_FILE}') as f:
    d = json.load(f)
name, species = d['name'], d['species']
hatched = d.get('hatchedAt', 'unknown')

seed = f'{name.lower()}:{species.lower()}'
h = hashlib.md5(seed.encode()).hexdigest()
labels = ['DEBUGGING','PATIENCE','CHAOS','WISDOM','SNARK']
stats = {l: int(h[i*4:(i*4)+4], 16) % 101 for i,l in enumerate(labels)}

v = int(h[20:24], 16) % 100
rarity = 'Legendary' if v<1 else 'Epic' if v<5 else 'Rare' if v<15 else 'Uncommon' if v<40 else 'Common'
rarity_mark = {'Legendary':'⭐','Epic':'💜','Rare':'💙','Uncommon':'✦','Common':'·'}[rarity]

sprite = get_sprite(species)

def bar(val):
    filled = val // 10
    return '█' * filled + '░' * (10 - filled)

W = 40
print('╔' + '═' * W + '╗')

# スプライト + 名前/種族を横並び
info_lines = [
    f'{name}',
    f'{species}  {rarity_mark} {rarity}',
    '',
    f'Hatched: {hatched[:10] if hatched != \"unknown\" else \"unknown\"}',
]
for i in range(max(len(sprite), len(info_lines))):
    s = sprite[i] if i < len(sprite) else '            '
    info = info_lines[i] if i < len(info_lines) else ''
    line = f'  {s:<12} {info}'
    print(f'║{line:<{W}}║')

print('╠' + '═' * W + '╣')
for l in labels:
    v = stats[l]
    line = f'  {l:<10} {bar(v)}  {v}'
    print(f'║{line:<{W}}║')
print('╚' + '═' * W + '╝')
"
