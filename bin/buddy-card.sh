#!/bin/bash
# buddy-card.sh — ステータスカード表示（LLM不要、純粋な計算）
set -euo pipefail
PLUGIN_ROOT="${CLAUDE_PLUGIN_ROOT:-$(cd "$(dirname "$0")/.." && pwd)}"
COMPANION_FILE="${PLUGIN_ROOT}/companion.json"

python3 -c "
import hashlib, json, os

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

emoji_map = {'duck':'🦆','cat':'🐱','dog':'🐶','owl':'🦉','fox':'🦊','dragon':'🐉',
             'penguin':'🐧','turtle':'🐢','rabbit':'🐰','octopus':'🐙','ghost':'👻','robot':'🤖'}
emoji = emoji_map.get(species, '🐾')

def bar(val):
    filled = val // 10
    return '█' * filled + '░' * (10 - filled)

print('╔══════════════════════════════╗')
print(f'║  {emoji}  {name:<25}║')
print(f'║  {species:<6}{rarity_mark} {rarity:<19}║')
print('╠══════════════════════════════╣')
for l in labels:
    v = stats[l]
    print(f'║ {l:<10}{bar(v)}  {v:<4}║')
print('╠══════════════════════════════╣')
h_display = hatched[:10] if hatched != 'unknown' else 'unknown'
print(f'║ Hatched: {h_display:<20}║')
print('╚══════════════════════════════╝')
"
