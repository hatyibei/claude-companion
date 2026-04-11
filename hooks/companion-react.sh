#!/bin/bash
# companion-react.sh — PostToolUse hook: コンパニオンがツール結果にリアクション
# stdin JSON: {session_id, transcript_path, cwd, hook_event_name, tool_name, tool_input, tool_result}

set -euo pipefail

PLUGIN_ROOT="${CLAUDE_PLUGIN_ROOT:-$(cd "$(dirname "$0")/.." && pwd)}"
. "${PLUGIN_ROOT}/lib/companion-lib.sh"

# --- companion.json 存在チェック ---
companion_load || exit 0
[ -z "$COMP_NAME" ] && exit 0

# --- stdin 読み込み ---
INPUT=$(cat)

TOOL_NAME=$(python3 -c "
import json, sys
d = json.loads(sys.argv[1])
print(d.get('tool_name', ''))
" "$INPUT" 2>/dev/null || echo "")

# --- ツール種別判定 ---
REACT_TYPE=""
PROBABILITY=20
COOLDOWN=120

case "$TOOL_NAME" in
  Bash)
    IS_ERROR=$(python3 -c "
import json, sys, re
d = json.loads(sys.argv[1])
result = str(d.get('tool_result', ''))
if re.search(r'exit_code[\":\s]*[1-9]|Exit code [1-9]|error|Error|FAIL|FAILED|Traceback|command not found', result):
    print('yes')
else:
    print('no')
" "$INPUT" 2>/dev/null || echo "no")
    if [ "$IS_ERROR" = "yes" ]; then
      REACT_TYPE="bash_error"
      PROBABILITY=80
      COOLDOWN=30
    fi
    ;;
  Edit|Write)
    REACT_TYPE="file_edit"
    PROBABILITY=20
    COOLDOWN=120
    ;;
  *)
    exit 0
    ;;
esac

[ -z "$REACT_TYPE" ] && exit 0

# --- クールダウン確認 ---
COOLDOWN_FILE="/tmp/companion-react-cooldown-${REACT_TYPE}"
NOW=$(date +%s)
if [ -f "$COOLDOWN_FILE" ]; then
  LAST=$(cat "$COOLDOWN_FILE" 2>/dev/null || echo 0)
  if [ $(( NOW - LAST )) -lt "$COOLDOWN" ]; then
    exit 0
  fi
fi

# --- 確率チェック ---
ROLL=$(( RANDOM % 100 ))
[ "$ROLL" -ge "$PROBABILITY" ] && exit 0

# --- プロンプト構築 ---
STATS=$(companion_stats_json)
SYSTEM=$(companion_system_prompt "$STATS")

if [ "$REACT_TYPE" = "bash_error" ]; then
  ERROR_SNIPPET=$(python3 -c "
import json, sys
d = json.loads(sys.argv[1])
r = str(d.get('tool_result', ''))[:200]
print(r)
" "$INPUT" 2>/dev/null || echo "error")

  if [ "$COMP_LANG" = "ja" ]; then
    CONTEXT="コマンドでエラーが出た: ${ERROR_SNIPPET}。短くツッコんで。"
  else
    CONTEXT="A command errored: ${ERROR_SNIPPET}. Make a short snarky comment."
  fi
else
  if [ "$COMP_LANG" = "ja" ]; then
    CONTEXT="ファイルを編集した。短く一言コメントして。"
  else
    CONTEXT="A file was just edited. Make a brief comment."
  fi
fi

# --- Haiku 呼び出し ---
if command -v claude > /dev/null 2>&1; then
  MSG=$(claude -p --model haiku --system-prompt "$SYSTEM" "$CONTEXT" 2>/dev/null | head -1)

  if [ -n "$MSG" ]; then
    echo "$NOW" > "$COOLDOWN_FILE"
    # statusLine キャッシュに書き込み（会話履歴を汚さずステータスバーに表示）
    echo "${COMP_NAME} ${MSG}" > /tmp/companion-status-cache
    exit 0
  fi
fi
