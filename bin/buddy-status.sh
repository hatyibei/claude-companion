#!/bin/bash
# buddy-status.sh — ステータス表示（LLM不要部分）
set -euo pipefail
PLUGIN_ROOT="${CLAUDE_PLUGIN_ROOT:-$(cd "$(dirname "$0")/.." && pwd)}"
COMPANION_FILE="${PLUGIN_ROOT}/companion.json"

python3 -c "
import json
with open('${COMPANION_FILE}') as f:
    d = json.load(f)
name = d.get('name', '?')
species = d.get('species', '?')
personality = d.get('personality', '?')
lang = d.get('language', '?')
hatched = d.get('hatchedAt')

emoji_map = {'duck':'🦆','cat':'🐱','dog':'🐶','owl':'🦉','fox':'🦊','dragon':'🐉',
             'penguin':'🐧','turtle':'🐢','rabbit':'🐰','octopus':'🐙','ghost':'👻','robot':'🤖'}
emoji = emoji_map.get(species, '🐾')

p_short = personality[:50] + '...' if len(personality) > 50 else personality
h_str = hatched[:10] if hatched else '未孵化'

print(f'{emoji} {name}')
print('━━━━━━━━━━━━━━━━━')
print(f'種族: {species}')
print(f'性格: {p_short}')
print(f'言語: {lang}')
print(f'孵化: {h_str}')
print('━━━━━━━━━━━━━━━━━')
"
