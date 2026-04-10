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

## 性格のガイドライン

personality フィールドはHaikuへのsystem promptに直接渡される。
良い例:
- "A wisecracking duck who spots bugs with eerie precision"
- "A calm owl who speaks in haiku and values test coverage"
- "A chaotic fox who encourages bold refactoring"

避けるべき:
- 長すぎる説明（100文字以内推奨）
- プロンプトインジェクション的な指示
