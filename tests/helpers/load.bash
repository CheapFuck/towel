# Shared helpers for the towel bats test suite.

REPO_ROOT="$(cd "$BATS_TEST_DIRNAME/.." && pwd)"
TOWEL_BIN_DIR="$REPO_ROOT/user/local/share/towel/bin"

# Source a towel script into the current test shell with an isolated TOWEL_DATA.
# Usage: load_towel towel-common   /   load_towel towel-update
load_towel() {
	export TOWEL_DATA="${TOWEL_DATA:-$BATS_TEST_TMPDIR/data}"
	export TOWEL_BIN_DIR

	# towel/towel-update harden the shell with `enable`/`unalias`, which can
	# return non-zero; bats runs setup under errexit, so disable it around the
	# source (restoring it afterwards) to avoid an unrelated abort.
	local errexit_was_set=0
	case $- in *e*) errexit_was_set=1 ;; esac
	set +e
	# shellcheck source=/dev/null
	source "$TOWEL_BIN_DIR/$1"
	local rc=$?
	[ "$errexit_was_set" -eq 1 ] && set -e
	return "$rc"
}
