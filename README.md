# claude-companion

Claude Code にAIコンパニオンを常駐させるプラグイン。

公式 `/buddy` (v2.1.89-v2.1.97, RIP) の精神的後継。名前・性格・種族を設定でき、Haiku が毎回違うセリフを生成する。ツール実行時のリアクション、決定的ステータスシステム、レアリティなど独自機能を搭載。

```
🦆 Vane      「またそのコマンド？学習能力…」     ← Bash エラーにツッコミ
🐱 Mochi     「きれいになったにゃ」               ← ファイル編集にコメント
🐉 Ignis     「テスト書け。話はそれからだ」       ← テスト失敗に激怒
🦊 Kaze      「消した！いいね！もっと消そう！」   ← コード削除に興奮
🦉 Sora      「おはよう。今日のカバレッジは？」   ← セッション開始の挨拶
```

## クイックスタート

```bash
claude /plugin install hatyibei/claude-companion
```

インストール後、Claude Code を再起動して `/buddy hatch` を実行。これだけで動く。

- セッション開始/終了時に Haiku がセリフを生成
- ツール実行後にコンパニオンがリアクション（エラー時は高確率でツッコミ）
- companion.json ↔ ~/.claude.json の双方向同期が有効に

> 手動インストール: `git clone https://github.com/hatyibei/claude-companion.git ~/.claude/plugins/claude-companion`

## statusLine を有効にする

ステータスバーにコンパニオンの気分を常時表示したい場合は `/buddy` を実行し、表示される案内に従うか、`~/.claude/settings.json` に以下を追加:

```json
{
  "statusLine": {
    "type": "command",
    "command": "bash ~/.claude/plugins/claude-companion/hooks/companion-status.sh"
  }
}
```

## `/buddy` コマンド

```
/buddy                    # ステータス表示
/buddy hatch              # 孵化（初回のみ）
/buddy card               # ステータスカード表示
/buddy pet                # 撫でる
/buddy rename Mochi       # 名前変更
/buddy personality ...    # 性格変更
/buddy species cat        # 種族変更
/buddy language en        # 言語変更
```

## ステータスカード

`/buddy card` で表示。name:species の MD5 ハッシュから5つのステータスとレアリティを決定的に生成する。

```
╔══════════════════════════════╗
║  🦆  Vane                    ║
║  duck  ⭐ Legendary          ║
╠══════════════════════════════╣
║ DEBUGGING ████████░░  79     ║
║ PATIENCE  ███░░░░░░░  28     ║
║ CHAOS     ██████░░░░  56     ║
║ WISDOM    ██████░░░░  55     ║
║ SNARK     ████░░░░░░  42     ║
╠══════════════════════════════╣
║ Hatched: 2026-04-11          ║
╚══════════════════════════════╝
```

ステータスはセリフ生成時のトーンに影響する（SNARK が高いと皮肉度UP、CHAOS が高いと予測不能な口調）。

レアリティ分布: Common(60%) / Uncommon(25%) / Rare(10%) / Epic(4%) / Legendary(1%)

## PostToolUse リアクション

ツール実行後にコンパニオンがリアクションする。全てのツールに反応するわけではなく、コスト抑制のため選択的に発火する。

| イベント | 発火確率 | クールダウン |
|---------|---------|------------|
| Bash エラー（exit code != 0） | 80% | 30秒 |
| ファイル編集（Edit/Write） | 20% | 120秒 |

## カスタマイズ

`companion.json` を直接編集するか、`/buddy` コマンドで変更できる。

| フィールド | 説明 | 例 |
|-----------|------|---|
| `name` | 名前 | `"Vane"`, `"Mochi"`, `"Shadow"` |
| `personality` | 性格（英語推奨、Haiku の prompt に使用） | `"A calm owl who speaks in haiku"` |
| `species` | 種族 | `"duck"`, `"cat"`, `"owl"`, `"fox"`, `"dragon"` |
| `language` | 発話言語 | `"ja"` (日本語), `"en"` (English) |

### 性格の例

```
皮肉屋のアヒル（デフォルト）
"A wisecracking duck who spots bugs with eerie precision but treats your repeated mistakes like a disappointed parent"

穏やかなフクロウ
"A calm owl who speaks in haiku and values test coverage above all else"

カオスなキツネ
"A chaotic fox who encourages bold refactoring and gets excited by deleted code"

厳格なドラゴン
"A stern dragon who guards code quality like treasure and breathes fire at any PR without tests"
```

## 仕組み

```
SessionStart
  → companion-sync.sh pull     companion.json → ~/.claude.json
  → companion-greet.sh start   Haiku でセリフ生成

PostToolUse
  → companion-react.sh         Bash エラーやファイル編集にリアクション

セッション中
  → statusLine                 companion-status.sh（5分キャッシュ）

Stop
  → companion-greet.sh stop    Haiku で労いの一言
  → companion-sync.sh push     ~/.claude.json → companion.json
```

挨拶・同期・リアクションの hooks は `hooks.json` でプラグイン側に定義済み。settings.json への手動登録は不要（statusLine のみ手動設定が必要）。

PostToolUse リアクションは statusLine のキャッシュを更新する方式のため、会話履歴（transcript）を汚さない。`/resume` でセッションを再開してもコンパニオンのつぶやきは表示されない。

## 要件

- Claude Code v2.1.89+
- Python 3（companion.json パース用）

## 公式 /buddy との関係

公式 `/buddy` は v2.1.89 (2026-04-01) で追加、v2.1.97 (2026-04-09) で削除されたエイプリルフール機能。

### 再現・拡張した部分

- **Soul 層**（名前・性格）を companion.json で再現
- Haiku によるセリフの動的生成（公式もLLMベースだった）
- **ステータスシステム** — DEBUGGING, PATIENCE, CHAOS, WISDOM, SNARK を name:species ハッシュから生成。公式はアカウントUUIDハッシュだった
- **レアリティ** — 同ハッシュから Common〜Legendary を決定。公式と同じ確率分布
- **`/buddy card`** — ステータスカード表示
- **`/buddy pet`** — 撫でリアクション
- **PostToolUse リアクション** — ツール実行後のツッコミ。公式の10秒ごとリアクションとは異なるアプローチだが、コーディング文脈に即したリアクションが得られる

### 再現できていない部分

- **ASCIIスプライト** — ターミナルフッターに5×12の3フレームアニメーション+瞬き。プラグインからTUIに描画する手段がない
- **Bones 層の視覚要素** — 帽子/アクセサリー・シャイニー(1%)のレンダリング
- **アカウントUUID連動** — APIで取得不可のため、name:species ハッシュで代替
- **トークン非消費** — Haiku 呼び出しはトークンを消費する（クールダウンで抑制）

復活嘆願: [anthropics/claude-code#45596](https://github.com/anthropics/claude-code/issues/45596)

## ライセンス

MIT
