---
description: "コンパニオンのステータスを表示・設定変更"
argument-hint: "[status | card | pet | rename <名前> | personality <性格> | species <種族> | language <ja|en>]"
model: haiku
---

# /buddy

コンパニオンの情報を表示・変更します。
companion.json の場所: `${CLAUDE_PLUGIN_ROOT}/companion.json`

引数に応じて以下を実行する。

## 引数なし: ステータス表示

!`bash ${CLAUDE_PLUGIN_ROOT}/bin/buddy-status.sh`

上の出力をそのまま表示する。

## `/buddy card`

!`bash ${CLAUDE_PLUGIN_ROOT}/bin/buddy-card.sh`

上の出力をそのまま表示する。

## `/buddy pet`

!`bash ${CLAUDE_PLUGIN_ROOT}/bin/buddy-pet.sh`

上の出力をそのまま表示する。

## `/buddy rename <新しい名前>`
companion.json の name を $1 に変更。

## `/buddy personality <新しい性格>`
companion.json の personality を $ARGUMENTS から "personality " を除いた部分に変更。

## `/buddy species <種族>`
companion.json の species を $1 に変更。

## `/buddy language <ja|en>`
companion.json の language を $1 に変更。

## `/buddy hatch`
hatchedAt を現在時刻の ISO 8601 で設定。既に孵化済みなら「もう孵化してるよ」と返す。

## 変更の反映
companion.json を直接 Edit で変更する。
