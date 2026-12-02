#!/usr/bin/env bash
# Opens GitHub's own form, already filled in. Nothing is published until you
# confirm it there.
#   scripts/github.sh issue <bug|feature|rule> [title]
#   scripts/github.sh pr <base> [title]
set -euo pipefail
cd "$(dirname "$0")/.."

usage() {
  sed -n '4,5s/^# *//p' "$0" >&2
  exit 2
}

encode() { python3 -c 'import sys, urllib.parse; print(urllib.parse.quote(sys.argv[1], safe=""))' "$1"; }

remote="$(git config --get remote.origin.url)"
repo="$(sed -E 's#^(git@github.com:|https://github.com/)##; s#\.git$##' <<<"$remote")"
kind="${1:-}"
target="${2:-}"
title="${3:-}"
[ -n "$target" ] || usage

case "$kind" in
  issue)
    [ -f ".github/ISSUE_TEMPLATE/$target.yml" ] || usage
    url="https://github.com/$repo/issues/new?template=$target.yml"
    ;;
  pr)
    branch="$(git branch --show-current)"
    if [ "$branch" = "$target" ]; then
      echo "You are on $target: switch to the branch of your change" >&2
      exit 1
    fi
    if ! git rev-parse --verify --quiet "refs/remotes/origin/$branch" >/dev/null; then
      echo "Push $branch first" >&2
      exit 1
    fi
    title="${title:-$(git log -1 --format=%s)}"
    url="https://github.com/$repo/compare/$(encode "$target")...$(encode "$branch")?expand=1"
    ;;
  *) usage ;;
esac

[ -z "$title" ] || url="$url&title=$(encode "$title")"
"${BROWSER:-open}" "$url"
