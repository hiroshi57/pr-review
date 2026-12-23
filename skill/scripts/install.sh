#!/usr/bin/env bash
# pr-review スキルを Claude Code から使えるように設置する（冪等）。
# GitHub への書き込み・ネットワークアクセスは行わない。
set -euo pipefail

script_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
skill_dir="$(cd -- "$script_dir/.." && pwd -P)"
claude_home="${HOME}/.claude"
skill_link="${claude_home}/skills/pr-review"
command_src="${skill_dir}/commands/watch-reviews.md"
command_dst="${claude_home}/commands/watch-reviews.md"

mkdir -p "${claude_home}/skills" "${claude_home}/commands"

# ディレクトリの物理パス（symlink/junction を解決）。対象が無ければ空文字。
resolve_dir() { if [[ -d "$1" ]]; then (cd -- "$1" 2>/dev/null && pwd -P) || true; fi; }

current="$(resolve_dir "$skill_link")"
if [[ -n "$current" && "$current" == "$skill_dir" ]]; then
  echo "Skill already installed: $skill_link -> $skill_dir"
elif [[ -e "$skill_link" || -L "$skill_link" ]]; then
  # 既存だが skill_dir を指していない。誤って実体を消さないため、自動削除はしない。
  echo "Error: $skill_link は既に存在し、$skill_dir を指していません。" >&2
  echo "       既存のリンク/ディレクトリを手動で確認・削除してから再実行してください。" >&2
  exit 1
else
  # ネイティブ symlink を厳格モードで試す（コピーにならないよう nativestrict）。
  if MSYS=winsymlinks:nativestrict ln -s "$skill_dir" "$skill_link" 2>/dev/null && [[ -L "$skill_link" ]]; then
    echo "Linked skill (symlink): $skill_link -> $skill_dir"
  else
    # ln が中途半端に作ったもの（このパスは直前まで空）だけを除去して junction を試す。
    [[ -e "$skill_link" || -L "$skill_link" ]] && rm -rf -- "$skill_link"
    win_link="$(cygpath -w "$skill_link" 2>/dev/null || printf '%s' "$skill_link")"
    win_target="$(cygpath -w "$skill_dir" 2>/dev/null || printf '%s' "$skill_dir")"
    if cmd //c mklink /J "$win_link" "$win_target" >/dev/null 2>&1; then
      echo "Linked skill (junction): $skill_link -> $skill_dir"
    else
      echo "Error: symlink も junction も作成できませんでした: $skill_link" >&2
      exit 1
    fi
  fi
fi

if [[ ! -f "$command_src" ]]; then
  echo "Error: command source not found: $command_src" >&2
  exit 1
fi
# コマンドはコピーで設置する（再実行で最新に更新される）。
# 既存が中身違いなら、ユーザーのカスタムコマンドを壊さないよう退避してからコピーする。
if [[ -e "$command_dst" ]] && ! cmp -s "$command_src" "$command_dst"; then
  backup="${command_dst}.bak.$(date +%Y%m%d%H%M%S)"
  cp -- "$command_dst" "$backup"
  echo "Note: 既存の watch-reviews.md を退避しました: $backup"
fi
cp -- "$command_src" "$command_dst"

echo "Installed command: $command_dst"
echo "Done. Skill entry:"
ls -ld "$skill_link"
