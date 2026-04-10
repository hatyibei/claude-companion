#!/bin/bash
# companion-sync.sh — companion.json のソウルデータを ~/.claude.json と同期
#
# pull: companion.json → ~/.claude.json (SessionStart)
# push: ~/.claude.json → companion.json (Stop)

set -euo pipefail

PLUGIN_ROOT="${CLAUDE_PLUGIN_ROOT:-$(cd "$(dirname "$0")/.." && pwd)}"
REPO_FILE="${PLUGIN_ROOT}/companion.json"
LOCAL_FILE="${HOME}/.claude.json"
MODE="${1:-auto}"

get_local_companion() {
  python3 -c "
import json
try:
    with open('${LOCAL_FILE}') as f:
        d = json.load(f)
    print(json.dumps(d.get('companion', {}), ensure_ascii=False))
except:
    print('{}')
" 2>/dev/null
}

set_local_companion() {
  local companion_json="$1"
  python3 << PYEOF
import json
companion = json.loads('''${companion_json}''')
try:
    with open('${LOCAL_FILE}') as f:
        d = json.load(f)
except:
    d = {}
d['companion'] = companion
with open('${LOCAL_FILE}', 'w') as f:
    json.dump(d, f, indent=2, ensure_ascii=False)
    f.write('\n')
PYEOF
}

do_pull() {
  if [ ! -f "$REPO_FILE" ]; then exit 0; fi
  local repo_data
  repo_data=$(python3 -c "import json; d=json.load(open('${REPO_FILE}')); print(json.dumps({k:v for k,v in d.items() if k in ('name','personality','hatchedAt')}, ensure_ascii=False))" 2>/dev/null)
  if [ "$repo_data" = "{}" ] || [ -z "$repo_data" ]; then exit 0; fi
  set_local_companion "$repo_data"
}

do_push() {
  local local_data
  local_data=$(get_local_companion)
  if [ "$local_data" = "{}" ] || [ -z "$local_data" ]; then exit 0; fi

  # companion.json のメタフィールド (species, language) を保持しつつソウルを更新
  python3 << PYEOF
import json
with open('${REPO_FILE}') as f:
    repo = json.load(f)
local_data = json.loads('''${local_data}''')
repo['name'] = local_data.get('name', repo.get('name', ''))
repo['personality'] = local_data.get('personality', repo.get('personality', ''))
repo['hatchedAt'] = local_data.get('hatchedAt', repo.get('hatchedAt'))
with open('${REPO_FILE}', 'w') as f:
    json.dump(repo, f, indent=2, ensure_ascii=False)
    f.write('\n')
PYEOF
}

case "$MODE" in
  pull)  do_pull ;;
  push)  do_push ;;
  *)     echo "Usage: $0 {pull|push}"; exit 1 ;;
esac
