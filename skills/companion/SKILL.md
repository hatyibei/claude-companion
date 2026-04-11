# Companion Management

## いつ使うか

- ユーザーが `/buddy` コマンドを実行したとき
- ユーザーがコンパニオンについて言及したとき（「Vaneは？」「相棒」「ペット」等）
- companion.json の編集が必要なとき

## companion.json の構造

```json
{
  "name": "コンパニオンの名前",
  "personality": "性格の説明（英語推奨、Haikuのsystem promptに使用）",
  "species": "種族（duck, cat, owl, fox, dragon 等）",
  "language": "発話言語（ja または en）",
  "hatchedAt": null または Unixタイムスタンプ（ミリ秒）
}
```

## ファイルの場所

プラグインルートの `companion.json`。
`$CLAUDE_PLUGIN_ROOT/companion.json` で参照可能。

## 編集時の注意

- companion.json を Edit で直接変更する
- 変更後は `hooks/companion-sync.sh pull` で ~/.claude.json に反映
- name と personality は必須、他はオプション

## 孵化 (hatch)

hatchedAt が null なら未孵化。`/buddy hatch` で現在時刻を設定:
```json
"hatchedAt": 1775776393478
```

## ステータスシステム

name:species（小文字、コロン区切り）の MD5 ハッシュから5つのステータスとレアリティを決定的に生成する。

```python
import hashlib
seed = f"{name.lower()}:{species.lower()}"
h = hashlib.md5(seed.encode()).hexdigest()
labels = ["DEBUGGING","PATIENCE","CHAOS","WISDOM","SNARK"]
stats = {l: int(h[i*4:(i*4)+4], 16) % 101 for i,l in enumerate(labels)}

# レアリティ
v = int(h[20:24], 16) % 100
# <1→Legendary, <5→Epic, <15→Rare, <40→Uncommon, else→Common
```

ステータスはセリフ生成時のトーンに影響する:
- SNARK > 75 → 皮肉度UP
- CHAOS > 75 → 予測不能な口調
- WISDOM > 75 → さりげない知恵
- PATIENCE < 25 → すぐイラつく

## 性格のガイドライン

personality フィールドはHaikuへのsystem promptに直接渡される。
良い例:
- "A wisecracking duck who spots bugs with eerie precision"
- "A calm owl who speaks in haiku and values test coverage"
- "A chaotic fox who encourages bold refactoring"

避けるべき:
- 長すぎる説明（100文字以内推奨）
- プロンプトインジェクション的な指示
