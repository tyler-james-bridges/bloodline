#!/bin/sh
set -eu
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
export BLOODLINE_HOME="$tmp/memory"
export GIT_AUTHOR_NAME=Bloodline GIT_AUTHOR_EMAIL=bloodline@localhost
export GIT_COMMITTER_NAME="$GIT_AUTHOR_NAME" GIT_COMMITTER_EMAIL="$GIT_AUTHOR_EMAIL"
git init -q -b main "$tmp/source"
repo() { git -C "$tmp/source" "$@"; }
cp -R prompts "$tmp/source/"
sed -n '1,6p' prompts/weekly-audit.md > "$tmp/source/INDEX.md"
echo '[Index](INDEX.md)' >> "$tmp/source/INDEX.md"
echo '[Pulse Check](prompts/weekly-audit.md)' >> "$tmp/source/INDEX.md"
repo add .
repo commit -qm 'Index Pulse Check'
git clone -q "$tmp/source" "$BLOODLINE_HOME"
reject() {
    if ./bloodline "$@" >/dev/null 2>&1; then
        echo "Expected failure: $*" >&2
        exit 1
    fi
}
./bloodline check
git -C "$BLOODLINE_HOME" config --local bloodline.daily "$(date +%s)"
./bloodline doctor > "$tmp/health"
grep -F '[ok] HEAD matches origin/main' "$tmp/health"
grep -F '[ok] daily review receipt' "$tmp/health"
grep -F '[unknown] No valid weekly' "$tmp/health"
id=$(./bloodline propose 'INDEX.md: document the review prompt' | awk '{print $2}')
test -n "$id"
./bloodline propose | grep -F "$id=INDEX.md: document the review prompt"
./bloodline audit | grep -F "$id=INDEX.md: document the review prompt"
test -z "$(git -C "$BLOODLINE_HOME" status --porcelain)"
reject propose --resolve '../INDEX'
reject propose '  '
reject propose 'two
lines'
./bloodline propose --resolve "$id"
reject propose --resolve "$id"
if ./bloodline propose | grep -F "$id="; then exit 1; fi
./bloodline read INDEX | cmp - "$tmp/source/INDEX.md"
./bloodline search 'pulse check' | grep -q '^INDEX.md:'
./bloodline history INDEX | grep -q 'Index Pulse Check'
./bloodline audit | grep -q '^# Pulse Check'
reject read ../INDEX
reject read missing
echo '[Removed](removed.md)' >> "$tmp/source/INDEX.md"
repo commit -qam 'Exercise broken link detection'
reject doctor
touch "$BLOODLINE_HOME/untracked"
reject sync
rm "$BLOODLINE_HOME/untracked"
./bloodline sync
reject check
