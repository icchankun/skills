#!/bin/sh

# 作業用のブランチを worktree として作り、PR のマージ先を記録する。
#
# 使い方:
#   create-worktree.sh <ブランチ名> <作成元> <PR のマージ先>

set -eu

usage() { echo "usage: create-worktree.sh <branch> <from> <merge-base>" >&2; exit 1; }

[ $# -eq 3 ] || usage
# - で始まる名前は git wt がオプションとして読む。
case "$1" in -*) usage ;; esac

git wt "$1" "$2"
# origin/<ベース> から切ると追跡先がベースになり、git pull でベースを取り込んでしまう。
# 作業ブランチの上に積んだときは追跡先が付かない。
if git rev-parse --verify --quiet "$1@{upstream}" >/dev/null; then
  git branch --unset-upstream "$1"
fi
git config "branch.$1.gh-merge-base" "$3"
