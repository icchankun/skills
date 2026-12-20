#!/bin/sh

# レビューのスレッドに返信し、スレッドの ID を渡されたら resolve する。
#
# 使い方:
#   reply.sh <owner/repo> <PR番号> <comment_id> <返信文のファイル> [<thread_id>]
#
# comment_id はスレッドの最初のコメントの database_id。thread_id（PRRT_...）は、
# 最初のコメントが Bot のスレッドにだけ渡す。人のスレッドはレビュアーが resolve する。

set -eu

[ $# -ge 4 ] || { echo "usage: reply.sh <owner/repo> <pr> <comment_id> <body-file> [<thread_id>]" >&2; exit 1; }

gh api "repos/$1/pulls/$2/comments/$3/replies" -F body=@"$4" --jq .html_url

if [ -n "${5:-}" ]; then
  gh api graphql -f query='mutation($id: ID!) { resolveReviewThread(input: {threadId: $id}) { thread { isResolved } } }' \
    -f id="$5" --jq .data.resolveReviewThread.thread.isResolved
fi
