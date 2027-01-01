#!/usr/bin/env bash
# Prints the version of the library. Fails when the version is not the same everywhere, or when the shipped files
# changed but the version did not: then no release would be created. Needs the git tags (fetch-depth: 0 in Actions).
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."

fail() { echo "::error::$1" >&2; exit 1; }

VERSION="$(sed -nE "s/.*::add\( '([0-9]+\.[0-9]+\.[0-9]+)'.*/\1/p" load.php)"
CLIENT="$(sed -nE "s/.*VERSION = '([^']*)'.*/\1/p" src/class-client.php | head -n 1)"
CHANGELOG="$(sed -nE 's/^## ([^ ]+).*/\1/p' CHANGELOG.md | head -n 1)"

[ -n "$VERSION" ] || fail "In load.php steht keine Version x.y.z."
[ "$CLIENT" = "$VERSION" ] || fail "src/class-client.php hat Version $CLIENT, load.php hat $VERSION."
[ "$CHANGELOG" = "$VERSION" ] || fail "CHANGELOG.md beginnt mit $CHANGELOG, load.php hat $VERSION."

LATEST="$(git tag -l 'v[0-9]*.[0-9]*.[0-9]*' | sed 's/^v//' | sort -V | tail -n 1)"
if [ "$LATEST" = "$VERSION" ]; then
	# The same files that bin/sync-to.sh copies into the plugins.
	git diff --quiet "v$VERSION" HEAD -- load.php src languages LICENSE ||
		fail "Die Bibliothek wurde geändert, Version $VERSION ist aber schon veröffentlicht. Bitte Version erhöhen (load.php, src/class-client.php, CHANGELOG.md)."
elif [ "$(printf '%s\n%s\n' "$LATEST" "$VERSION" | sort -V | tail -n 1)" != "$VERSION" ]; then
	fail "Version $VERSION ist nicht neuer als das letzte Release $LATEST."
fi
echo "$VERSION"
