---
description: "コンパニオンのステータスを表示・設定変更"
argument-hint: "[status | card | pet | rename <名前> | personality <性格> | species <種族> | language <ja|en>]"
---

# /buddy

コンパニオンの情報を表示・変更します。

## 引数なし: ステータス表示

companion.json を読んで以下を表示:

```
🐾 [名前]
━━━━━━━━━━━━━━━━━
種族: [species]
性格: [personality の先頭50文字]...
言語: [language]
孵化: [hatchedAt を人間可読に変換、未孵化なら「未孵化」]
━━━━━━━━━━━━━━━━━
```

その後、claude CLI (Haiku) でコンパニオンに「自己紹介して」と聞いて、
生成された自己紹介を表示する。

## サブコマンド

### `/buddy rename <新しい名前>`
companion.json の name を変更。

### `/buddy personality <新しい性格>`
companion.json の personality を変更。
英語推奨（Haikuへのsystem promptに使われるため）。

### `/buddy species <種族>`
companion.json の species を変更（duck, cat, dog, owl, fox, dragon, etc.）。

### `/buddy language <ja|en>`
companion.json の language を変更。コンパニオンの発話言語が切り替わる。

### `/buddy hatch`
hatchedAt を現在時刻で設定（初回孵化）。
既に孵化済みなら「もう孵化してるよ」と返す。

### `/buddy card`

ステータスカードを表示。以下の Python を実行してステータスとレアリティを算出し、ASCII アートで表示する:

```python
import hashlib, json
with open('$CLAUDE_PLUGIN_ROOT/companion.json') as f:
    d = json.load(f)
name, species = d['name'], d['species']
hatched = d.get('hatchedAt', 'unknown')

seed = f"{name.lower()}:{species.lower()}"
h = hashlib.md5(seed.encode()).hexdigest()
labels = ["DEBUGGING","PATIENCE","CHAOS","WISDOM","SNARK"]
stats = {l: int(h[i*4:(i*4)+4], 16) % 101 for i,l in enumerate(labels)}

v = int(h[20:24], 16) % 100
rarity = "Legendary" if v<1 else "Epic" if v<5 else "Rare" if v<15 else "Uncommon" if v<40 else "Common"
rarity_mark = {"Legendary":"⭐","Epic":"💜","Rare":"💙","Uncommon":"✦","Common":"·"}[rarity]

emoji_map = {"duck":"🦆","cat":"🐱","dog":"🐶","owl":"🦉","fox":"🦊","dragon":"🐉",
             "penguin":"🐧","turtle":"🐢","rabbit":"🐰","octopus":"🐙","ghost":"👻","robot":"🤖"}
emoji = emoji_map.get(species, "🐾")
```

出力フォーマット:

```
╔══════════════════════════════╗
║  {emoji}  {name}
║  {species}  {rarity_mark} {rarity}
╠══════════════════════════════╣
║ DEBUGGING {bar}  {value}
║ PATIENCE  {bar}  {value}
║ CHAOS     {bar}  {value}
║ WISDOM    {bar}  {value}
║ SNARK     {bar}  {value}
╠══════════════════════════════╣
║ Hatched: {hatchedAt}
╚══════════════════════════════╝
```

バーは10文字幅: `█` × (value // 10), `░` × (10 - value // 10)。

### `/buddy pet`

コンパニオンを撫でる。`claude -p --model haiku` を以下で呼び出す:

- system prompt: lib/companion-lib.sh の companion_system_prompt を使用
- context: 「撫でられた。嬉しそうにリアクションして。絵文字1つ+一言。」

結果をそのまま表示する。

## 変更の反映

companion.json を直接編集する。次のセッション起動時に companion-sync.sh が
~/.claude.json に反映する。即時反映したい場合は `companion-sync.sh pull` を実行。
