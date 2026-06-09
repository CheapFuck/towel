#!/usr/bin/env bats
#
# Behavioural tests for the CLI entrypoints, run as real subprocesses. These
# lock in the documented exit-code contract (e.g. exit 64 on misuse) that the
# install smoke test partially relies on.

setup() {
	load helpers/load
	export TOWEL_DATA="$BATS_TEST_TMPDIR/data"
	export TOWEL_BIN_DIR
	# Keep the dispatcher's auto update check from doing any network I/O.
	export TOWEL_NO_UPDATE_CHECK=1
	mkdir -p "$TOWEL_DATA"
}

@test "towel update with no mode flag exits 64" {
	run "$TOWEL_BIN_DIR/towel-update"
	[ "$status" -eq 64 ]
	[[ "$output" == *"a mode flag is required"* ]]
}

@test "towel update with an unknown argument exits 64" {
	run "$TOWEL_BIN_DIR/towel-update" --definitely-not-a-flag
	[ "$status" -eq 64 ]
	[[ "$output" == *"Unknown argument"* ]]
}

@test "towel update --help exits 0 and prints usage" {
	run "$TOWEL_BIN_DIR/towel-update" --help
	[ "$status" -eq 0 ]
	[[ "$output" == *"Usage:"* ]]
}

@test "towel --version prints a semver-formatted line" {
	printf '9.9.9' >"$TOWEL_DATA/VERSION"
	run "$TOWEL_BIN_DIR/towel" --version
	[ "$status" -eq 0 ]
	[ "$output" = "towel 9.9.9" ]
}

@test "towel with an unknown command exits 1" {
	printf '9.9.9' >"$TOWEL_DATA/VERSION"
	run "$TOWEL_BIN_DIR/towel" not-a-command
	[ "$status" -eq 1 ]
	[[ "$output" == *"Unknown command"* ]]
}
