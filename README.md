# claude-companion

Claude Code にAIコンパニオンを常駐させるプラグイン。

公式 `/buddy` (v2.1.89-v2.1.97, RIP) の精神的後継。名前・性格・種族を自由に設定でき、Haiku が毎回違うセリフを生成する。

## 機能

| 機能 | 説明 |
|------|------|
| **statusLine** | 入力欄の上にコンパニオンの名前+気分を常時表示（5分キャッシュ） |
| **SessionStart 挨拶** | セッション開始時にHaikuがセリフ生成 |
| **SessionEnd 挨拶** | セッション終了時にHaikuが労いの一言 |
| **マシン間同期** | companion.json ↔ ~/.claude.json の双方向同期 |
| **`/buddy` コマンド** | ステータス表示、名前・性格・種族の変更 |

## インストール

```bash
# Claude Code プラグインとしてインストール
claude /plugin install hatyibei/claude-companion
```

または手動:

```bash
git clone https://github.com/hatyibei/claude-companion.git ~/.claude/plugins/claude-companion
```

## セットアップ

### 1. コンパニオンを設定

`companion.json` を編集:

```json
{
  "name": "Vane",
  "personality": "A wisecracking duck who spots bugs with eerie precision",
  "species": "duck",
  "language": "ja",
  "hatchedAt": null
}
```

### 2. statusLine を有効化（任意）

`~/.claude/settings.json`:

```json
{
  "statusLine": {
    "type": "command",
    "command": "bash ~/.claude/plugins/claude-companion/hooks/companion-status.sh"
  }
}
```

### 3. 孵化

```
/buddy hatch
```

## コンパニオンのカスタマイズ

| フィールド | 説明 | 例 |
|-----------|------|---|
| `name` | 名前 | `"Vane"`, `"Mochi"`, `"Shadow"` |
| `personality` | 性格（英語推奨、Haikuのpromptに使用） | `"A calm owl who speaks in haiku"` |
| `species` | 種族 | `"duck"`, `"cat"`, `"owl"`, `"fox"`, `"dragon"` |
| `language` | 発話言語 | `"ja"` (日本語), `"en"` (English) |

### 性格の例

```json
// 皮肉屋のアヒル（デフォルト）
"personality": "A wisecracking duck who spots bugs with eerie precision but treats your repeated mistakes like a disappointed parent"

// 穏やかなフクロウ
"personality": "A calm owl who speaks in haiku and values test coverage above all else"

// カオスなキツネ
"personality": "A chaotic fox who encourages bold refactoring and gets excited by deleted code"

// 厳格なドラゴン
"personality": "A stern dragon who guards code quality like treasure and breathes fire at any PR without tests"
```

## `/buddy` コマンド

```
/buddy                    # ステータス表示
/buddy rename Mochi       # 名前変更
/buddy personality ...    # 性格変更
/buddy species cat        # 種族変更
/buddy language en        # 言語変更
/buddy hatch              # 孵化
```

## 仕組み

```
SessionStart
  → companion-sync.sh pull (companion.json → ~/.claude.json)
  → companion-greet.sh start (claude -p --model haiku でセリフ生成)

セッション中
  → statusLine: companion-status.sh (5分キャッシュ、Haiku生成)

Stop
  → companion-greet.sh stop (Haikuで労いの一言)
  → companion-sync.sh push (~/.claude.json → companion.json)
```

## 要件

- Claude Code v2.1.89+
- Python 3 (companion.json パース用)

## 公式 /buddy との関係

公式 `/buddy` は v2.1.89 (2026-04-01) で追加、v2.1.97 (2026-04-09) で削除されたエイプリルフール機能。本プラグインは:

- 公式の **Soul 層**（名前・性格）を companion.json で再現
- 公式の **Bones 層**（外見・ステータス）はアカウントUUIDハッシュ依存のため再現不可
- セリフ生成を Haiku で動的に行う点は**公式を超えている**（公式はパターンマッチ）

復活嘆願: [anthropics/claude-code#45596](https://github.com/anthropics/claude-code/issues/45596)

## ライセンス

MIT
