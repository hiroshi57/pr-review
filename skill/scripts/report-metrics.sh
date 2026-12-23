#!/usr/bin/env bash
# pr-review の下書きログ（メタ情報のみ）を集計表示する。読み取り専用。
set -euo pipefail

command -v jq >/dev/null 2>&1 || { echo "jq が必要です（未インストール）。" >&2; exit 1; }

log_file="${HOME}/.claude/state/pr-review/log.jsonl"

if [[ ! -f "$log_file" ]]; then
  echo "レビュー記録がありません: $log_file"
  exit 0
fi

jq -s '
  def sum_count($key): ([.[] | (.counts // {})[$key] // 0] | add // 0);
  {
    reviews: length,
    lanes: (group_by(.lane) | map({key: (.[0].lane // "unknown"), value: length}) | from_entries),
    findings: {
      must: sum_count("must"),
      ask: sum_count("ask"),
      imo: sum_count("imo"),
      nits: sum_count("nits")
    }
  }
' "$log_file"
