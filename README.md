# pr-review — PRレビュー一次レビューの半自動化（Claude Code 共有スキル）

GitHub の PR レビューで、**差分の下読みと指摘の下書き**までを自動化する Claude Code 用スキル。
承認・投稿・マージは人間が握る（出力は下書きのみ）。

## 中身

| パス | 内容 |
|---|---|
| `index.html` | 非エンジニア向けのやさしい説明ページ |
| `skill/` | スキル本体（`SKILL.md`＋`references/`＋`scripts/`＋`commands/`） |
| `docs/completion-map.md` | 完了物マップ（配置・使い方・経緯） |

## 導入（別の Claude Code harness に入れる）

1. `skill/` の中身を harness の `.claude/_shared-ai/skills/pr-review/` に置く。
2. `skill/scripts/install.sh` を実行して symlink とコマンドを設置（冪等）。
3. 次回セッションから `pr-review` スキルと `/watch-reviews` コマンドが有効。
4. `/loop` の重複排除と計測には `jq` が必要。

## 使い方

- 単発: `/watch-reviews <PR番号>`
- 依頼検知: `/watch-reviews`
- 定期: `/loop 5m /watch-reviews`

## 安全方針

出力は下書きのみ・投稿は人間／PR本文やコメントは未信頼データ扱い（注入対策）／秘密情報を読まない／Lane B（認証・決済・DBスキーマ・インフラ等）は人間レビュー必須。

---
由来: `ai-harness` の共有スキルから pr-review のみを独立。観点はユーザー固有(Tier1)＋記事由来の標準(Tier2)。
