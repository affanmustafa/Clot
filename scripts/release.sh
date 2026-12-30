#!/bin/sh
# Checks and builds the version in package.blood, then uploads it to GitHub as a draft release.
# Nobody else sees a draft until you press Publish.
set -eu
cd "$(dirname "$0")/.."
PATH="$HOME/.blood/bin:$PATH"
VERSION=$(sed -n 's/^ *version: "\(.*\)"/\1/p' package.blood)
if [ -n "$(git status --porcelain)" ]; then echo "Commit your changes first." >&2; exit 1; fi
git fetch -q origin
if [ "$(git rev-parse HEAD)" != "$(git rev-parse '@{u}')" ]; then echo "Push your commits first." >&2; exit 1; fi
if gh release view "v$VERSION" >/dev/null 2>&1; then echo "v$VERSION is already released. Raise the version in package.blood." >&2; exit 1; fi
blood check </dev/null
blood lint </dev/null
blood test </dev/null
scripts/package.sh
gh release create "v$VERSION" "build/Clot-$VERSION.dmg" --draft --target "$(git rev-parse HEAD)" --title "Clot $VERSION" --notes-file app/release-notes.md
