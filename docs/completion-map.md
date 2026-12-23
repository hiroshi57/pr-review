# pr-review 半自動化ツール ― 完了物マップ

> 作成日: 2026-12-22 / 対象: 共有スキル `pr-review` と `watch-reviews` コマンド（PRレビューの一次レビュー半自動化・L2）

GitHub の PR レビューに時間がかかる課題に対し、**一次レビュー（下読み＋指摘の下書き）を半自動化**するツールを構築・導入した記録。承認・投稿・マージは人間が握る（下書きのみ）。

---

## 完了物（どこに何があるか）

| 項目 | 場所 | 状態 |
|---|---|---|
| スキル本体 | `.claude/_shared-ai/skills/pr-review/` | main にマージ済み |
| 設置（symlink） | `~/.claude/skills/pr-review` → 上記 | 設置済み（`scripts/install.sh`） |
| コマンド | 正本 `.claude/_shared-ai/skills/pr-review/commands/watch-reviews.md`／設置先 `~/.claude/commands/watch-reviews.md` | 設置済み |
| 一覧登録 | `CLAUDE.md`／`AGENTS.md`「業務スキル」表 | 登録済み（整合チェック NG:0） |
| 提案書 | `harness-proposals/2026-12-17-pr-review-skill.md` | 反映済み |
| 周知資料（HTML/URL） | claude.ai アーティファクト | 作成済み（共有は要設定） |

### スキルの構成
- `SKILL.md` … 目的・棲み分け（`/harness-review` とは別）・手順・安全・観点の運用
- `references/kanten-tier1.md` … **ユーザー固有の観点**（証跡ゲート／スコープ分離／正本一元化／回帰テスト必須／CI失敗の切り分け／URL・パス正規化／SSRF 等）
- `references/kanten-tier2.md` … 一般観点（可読性・性能・テスト網羅・互換性・型・UI 等）
- `references/output-format.md` … 下書きの様式（`[MUST]`/`[ASK]`/`[IMO]`/`[NITS]` ＋重大度）
- `references/risk-lanes.md` ＋ `references/risk-map.template.md` … リスクレーン A/B/C と、リポジトリ別の上書き（`.pr-review/risk-map.md`）
- `scripts/install.sh` … 設置（冪等・Windows は junction フォールバック）
- `scripts/collect-my-review-style.sh` … 観点更新用に過去コメントを収集（読み取り専用）
- `scripts/report-metrics.sh` … 計測ログ（`~/.claude/state/pr-review/log.jsonl`）の集計

---

## 使い方（次回セッション以降・要 jq）

| 目的 | コマンド |
|---|---|
| 単発レビュー | `/watch-reviews <PR番号>` |
| 依頼を検知して一次レビュー | `/watch-reviews` |
| 定期監視（重複排除あり） | `/loop 5m /watch-reviews` |
| 計測の確認 | `bash ~/.claude/_shared-ai/skills/pr-review/scripts/report-metrics.sh` |

- 出力は**ターミナルの下書きのみ**。GitHub への投稿・承認・マージは人間が行う。
- `Lane B`（認証・決済・DBスキーマ・インフラ・CI・ハーネス本体・公開API・大規模）は「人間レビュー必須」と明記される。
- `state`/`log` はホームにメタ情報のみ記録（PR本文・コメント・コードは保存しない）。

---

## 構築の経緯（PR #5）

- v0.1（観点スキル＋検知）→ v0.2（設置・処理済みPR記録・危険度マップ・計測）を同一 PR に積んだ。
- レビューは **AI 2系統（Codex ＋ 独立レビュー担当）× 複数ラウンド**。独立担当が `install.sh` の非冪等（Blocking）を実機で検出するなど、実在の不具合を解消した。
- 観点の出所: ①体系化済みの `.claude/rules/`（証跡ゲート＝self-review-evidence、スコープ分離＝parallelism-policy、Evidence 必須＝memory-evidence）②過去94PRのコメント分析 ③13本の実践記事。

---

## 運用者に残る操作

1. **jq を導入**（`/loop` の重複排除・計測に必要。下書き自体は jq なしでも動く）
2. **次回セッションで `/watch-reviews` を実レビューに当てる**（＋計測を貯めて効果を確認）
3. 周知 HTML を共有する場合は、claude.ai のアーティファクト画面で共有範囲を設定

> 本ツールは L2（一次レビューの下書きまで）。「段階的に自動化を上げる」方針のため、採用率・所要時間・見逃し率を計測してから次段階（修正の自動化等）を検討する。
