#!/usr/bin/env bash
# 任意の読み取り専用補助スクリプト。結果は人が確認してから利用する。
# GitHub への投稿やデータ変更は行わない。
set -euo pipefail

USER_NAME="${1:-hiroshi57}"
LIMIT="${2:-100}"

if ! command -v gh >/dev/null 2>&1; then
  printf 'gh CLI が見つかりません。\n' >&2
  exit 127
fi

if ! [[ "$LIMIT" =~ ^[0-9]+$ ]] || (( LIMIT < 1 || LIMIT > 1000 )); then
  printf 'LIMIT は 1〜1000 の整数で指定してください。\n' >&2
  exit 2
fi

printf '# レビュー傾向の収集結果（読み取り専用）\n'
printf '# 対象ユーザー: %s / 最大件数: %s\n' "$USER_NAME" "$LIMIT"
printf '# 出力は候補です。人が確認してから Tier1 の更新に使ってください。\n'

had_error=0
for MODE in commenter reviewed-by author; do
  printf '\n## %s\n' "$MODE"
  [[ "$MODE" == author ]] && printf '# 注: author は自分が作成したPR。他者のレビューコメントを含むため、自分の観点の抽出では参考（別コンテキスト）として扱う。\n'
  # 失敗を握りつぶさない: 失敗時は警告を stderr に出し、該当セクションを失敗として記録する。
  if out=$(gh search prs --"$MODE"="$USER_NAME" --limit="$LIMIT" --json number,title,url,repository 2>&1); then
    printf '%s\n' "$out"
  else
    rc=$?
    had_error=1
    printf '（取得失敗: 終了コード %s。詳細は stderr の警告を参照）\n' "$rc"
    printf '警告: %s 検索に失敗しました（終了コード %s）。gh の認証失敗は 4、API エラーは 1 です。結果は不完全です。\n' "$MODE" "$rc" >&2
    printf '%s\n' "$out" >&2
  fi
done

printf '\n## 手動確認\n'
printf '%s\n' \
  '- 検索結果から代表的なPRを選び、実際のレビューコメントを人が確認する。' \
  '- 繰り返し現れる観点、重要度、具体的な根拠を記録する。' \
  '- このスクリプトはコメント本文を取得せず、Tier1 を自動編集しない。'

# 一部でも検索が失敗していたら、不完全であることを終了コードで示す。
if (( had_error != 0 )); then
  printf '\n# 注意: 一部の検索が失敗しました。上記は不完全な結果です（stderr の警告を参照）。\n' >&2
  exit 1
fi
