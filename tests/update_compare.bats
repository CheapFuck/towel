#!/usr/bin/env bats
#
# Unit tests for _towel_update_compare (semver comparison). This is the
# function that decides whether a newer release exists, so a regression here
# is exactly the kind of bug that ships a "broken release".

setup() {
	load helpers/load
	load_towel towel-update
}

@test "compare: equal versions return eq" {
	run _towel_update_compare 1.2.3 1.2.3
	[ "$status" -eq 0 ]
	[ "$output" = "eq" ]
}

@test "compare: lower patch returns lt" {
	run _towel_update_compare 1.2.3 1.2.4
	[ "$output" = "lt" ]
}

@test "compare: higher patch returns gt" {
	run _towel_update_compare 1.2.4 1.2.3
	[ "$output" = "gt" ]
}

@test "compare: lower minor returns lt" {
	run _towel_update_compare 1.2.0 1.3.0
	[ "$output" = "lt" ]
}

@test "compare: higher major returns gt" {
	run _towel_update_compare 2.0.0 1.9.9
	[ "$output" = "gt" ]
}

@test "compare: missing patch field defaults to zero (eq)" {
	run _towel_update_compare 1.2 1.2.0
	[ "$output" = "eq" ]
}

@test "compare: two-digit field compares numerically not lexically (1.10 > 1.9)" {
	run _towel_update_compare 1.10.0 1.9.0
	[ "$output" = "gt" ]
}

@test "compare: two-digit field, reversed (1.9 < 1.10)" {
	run _towel_update_compare 1.9.0 1.10.0
	[ "$output" = "lt" ]
}
