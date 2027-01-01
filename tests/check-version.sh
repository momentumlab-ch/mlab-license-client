#!/usr/bin/env bash
# Tests for bin/check-version.sh in a throwaway repository.
set -uo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT
FAILS=0

# expect <ok|fail> <text in the output> <name>
expect() {
	local out result=ok
	out="$(bash bin/check-version.sh 2>&1)" || result=fail
	if [ "$result" = "$1" ] && [[ "$out" == *"$2"* ]]; then echo "PASS  $3"; else echo "FAIL  $3 ($result: $out)"; FAILS=$((FAILS + 1)); fi
}
# version <x.y.z> [changelog version]
version() {
	echo "MLAB_License_Client_Registry::add( '$1', __DIR__ );" > load.php
	echo "	public const VERSION = '$1';" > src/class-client.php
	printf '# Changelog\n\n## %s — 2027-01-01\n\n- Text\n' "${2:-$1}" > CHANGELOG.md
}
commit() { git add -A && git -c user.name=t -c user.email=t@example.com commit -qm "$1"; }

cd "$WORK" || exit 1
git init -q .
mkdir bin src languages
cp "$ROOT/bin/check-version.sh" bin/
echo x > LICENSE
echo x > languages/a.po
version 1.2.0 && commit one
expect ok 1.2.0 "first version without any release"
git tag v1.2.0
expect ok 1.2.0 "released version, nothing changed"
echo y > README.md && commit docs
expect ok 1.2.0 "documentation needs no new version"
echo y > languages/a.po && commit code
expect fail "Version erhöhen" "changed library with an already released version"
version 1.2.1 && commit bump
expect ok 1.2.1 "changed library with a new version"
version 1.1.9 && commit lower
expect fail "nicht neuer" "version below the last release"
version 1.10.0 && commit ten
expect ok 1.10.0 "1.10.0 is newer than 1.2.0"
version 1.10.0 1.9.0 && commit changelog
expect fail "CHANGELOG.md" "changelog without this version"
version 1.10.0 && echo "VERSION = '1.9.0';" > src/class-client.php && commit constant
expect fail "class-client.php" "different version in the client"

[ "$FAILS" -eq 0 ] || exit 1
echo "All checks passed"
