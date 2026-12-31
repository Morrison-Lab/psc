#!/usr/bin/env bash
# Open an issue when Google's Python style guide differs from the copy that the
# lab's Python style page pins (psc#90), and refresh that issue when Google
# changes the guide again.
#
# The pinned commit is read from the page. docs/adr-python-style.md records it too.
# Needs gh with `issues: write`, and REPO as owner/name.
# DRY_RUN=true prints the issue instead of filing it.
set -euo pipefail

page=chapters/python-style.qmd
title="Google changed its Python style guide since the copy we pin"
marker="<!-- watch-pyguide -->"
raw=https://raw.githubusercontent.com

# grep exits 1 when the page holds no such link; the check after it reports that.
links=$(grep -oE 'Morrison-Lab/styleguide/blob/[0-9a-f]{40}/pyguide\.md' "$page") || [ $? -eq 1 ]
pinned=$(cut -d/ -f4 <<< "$links" | sort -u)
if [ "$(wc -w <<< "$pinned")" -ne 1 ]; then
  echo "::error file=$page::Expected one pinned commit of the lab's styleguide fork, found: ${pinned:-none}"
  exit 1
fi

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
fetch() { curl --fail --silent --show-error --location --retry 3 --output "$2" "$1"; }
fetch "$raw/Morrison-Lab/styleguide/$pinned/pyguide.md" "$work/pinned.md"
fetch "$raw/google/styleguide/gh-pages/pyguide.md" "$work/google.md"

if cmp --silent "$work/pinned.md" "$work/google.md"; then
  echo "Google's guide still matches the pinned commit $pinned."
  exit 0
fi

# diff exits 1 when the files differ, which is the case here.
diff --unified --label pinned --label google "$work/pinned.md" "$work/google.md" \
  > "$work/changes.diff" || [ $? -eq 1 ]

# GitHub allows 65,536 characters in an issue, so a long diff is cut at the last
# whole line within the limit. The fence is ~~~~ because the
# guide holds ``` fences of its own.
limit=50000
if [ "$(wc -c < "$work/changes.diff")" -gt "$limit" ]; then
  head --bytes="$limit" "$work/changes.diff" | sed '$d' > "$work/shown.diff"
  note="The diff is cut at $limit bytes."
else
  cp "$work/changes.diff" "$work/shown.diff"
  note=""
fi
{
  echo "$marker"
  echo "Google's [\`pyguide.md\`](https://github.com/google/styleguide/blob/gh-pages/pyguide.md)"
  echo "differs from [the copy that our Python style page pins](https://github.com/Morrison-Lab/styleguide/blob/$pinned/pyguide.md)."
  echo
  echo "To take the changes:"
  echo
  echo "1. Read the diff, and decide whether an amendment in \`$page\` must change."
  echo "2. Sync the fork from upstream in a pull request, and merge it."
  echo "3. Change the pinned commit in \`$page\` and in \`docs/adr-python-style.md\`."
  echo
  echo "The weekly check opens this issue again until the pinned commit moves."
  echo
  echo "~~~~diff"
  cat "$work/shown.diff"
  echo "~~~~"
  echo
  echo "$note"
} > "$work/body.md"

if [ "${DRY_RUN:-false}" = "true" ]; then
  cat "$work/body.md"
  exit 0
fi

number=$(gh api --paginate "repos/$REPO/issues?state=open&per_page=100" \
  --jq ".[] | select((.body // \"\") | startswith(\"$marker\")) | .number" | awk 'NR == 1')
if [ -n "$number" ]; then
  gh api --method PATCH "repos/$REPO/issues/$number" --field body=@"$work/body.md" --silent
  echo "Refreshed issue #$number."
else
  gh api --method POST "repos/$REPO/issues" --raw-field title="$title" \
    --field body=@"$work/body.md" --raw-field 'labels[]=P3' --jq '"Opened issue #\(.number)."'
fi
