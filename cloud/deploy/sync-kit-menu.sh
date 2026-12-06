#!/bin/sh
# Usage: deploy/sync-kit-menu.sh
# Copies menu.js and menu.html of the beetlebug site kit into web/assets/kit/,
# and writes their SHA-256 in web/assets/kit/MENU-PIN. The cloud pages load
# the copy from their own origin: the policy script-src 'self' and
# connect-src 'self' allow it, with no change. Commit the three files.
set -eu
here=$(cd "$(dirname "$0")" && pwd)
kit="$here/web/assets/kit"
for f in menu.js menu.html; do
    curl -fsS "https://beetlebug.org/kit/$f" -o "$kit/$f.new"
    mv "$kit/$f.new" "$kit/$f"
done
{
    sed -n '/^#/p' "$kit/MENU-PIN"
    for f in menu.js menu.html; do
        echo "$f $(sha256sum "$kit/$f" | cut -d' ' -f1)"
    done
} > "$kit/MENU-PIN.new"
mv "$kit/MENU-PIN.new" "$kit/MENU-PIN"
cat "$kit/MENU-PIN"
