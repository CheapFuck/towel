#!/usr/bin/env bats
#
# Unit tests for the pure/near-pure helpers in towel-common.

setup() {
	load helpers/load
	load_towel towel-common
}

@test "inside_towel: true when CONTAINER_ID=towel" {
	export CONTAINER_ID=towel
	run inside_towel
	[ "$status" -eq 0 ]
}

@test "inside_towel: false when CONTAINER_ID is unset" {
	unset CONTAINER_ID
	run inside_towel
	[ "$status" -ne 0 ]
}

@test "inside_towel: false for a different container" {
	export CONTAINER_ID=somethingelse
	run inside_towel
	[ "$status" -ne 0 ]
}

@test "towel_exports_bin_dir is exports/bin under TOWEL_DATA" {
	run towel_exports_bin_dir
	[ "$status" -eq 0 ]
	[ "$output" = "$TOWEL_DATA/exports/bin" ]
}

@test "towel_exports_apps_dir is exports/applications under TOWEL_DATA" {
	run towel_exports_apps_dir
	[ "$output" = "$TOWEL_DATA/exports/applications" ]
}

@test "towel_host_bin_dir is ~/.local/bin" {
	local saved="$HOME"
	HOME=/tmp/fakehome
	run towel_host_bin_dir
	HOME="$saved"
	[ "$output" = "/tmp/fakehome/.local/bin" ]
}

@test "towel_host_apps_dir is ~/.local/share/applications" {
	local saved="$HOME"
	HOME=/tmp/fakehome
	run towel_host_apps_dir
	HOME="$saved"
	[ "$output" = "/tmp/fakehome/.local/share/applications" ]
}

@test "towel_repoquery_exportables keeps bins and desktops, drops everything else" {
	mkdir -p "$BATS_TEST_TMPDIR/bin"
	cat >"$BATS_TEST_TMPDIR/bin/dnf" <<'EOF'
#!/usr/bin/env bash
# Emulate: dnf repoquery -l <pkg>
cat <<'LIST'
/usr/bin/foo
/usr/bin/bar
/usr/share/applications/foo.desktop
/usr/lib/foo/libfoo.so
/etc/foo/foo.conf
/usr/share/doc/foo/README
LIST
EOF
	chmod +x "$BATS_TEST_TMPDIR/bin/dnf"

	local saved="$PATH"
	PATH="$BATS_TEST_TMPDIR/bin:$PATH"
	run towel_repoquery_exportables foo
	PATH="$saved"

	[ "$status" -eq 0 ]
	[[ "$output" == *"/usr/bin/foo"* ]]
	[[ "$output" == *"/usr/bin/bar"* ]]
	[[ "$output" == *"/usr/share/applications/foo.desktop"* ]]
	[[ "$output" != *"/usr/lib/foo/libfoo.so"* ]]
	[[ "$output" != *"/etc/foo/foo.conf"* ]]
	[[ "$output" != *"/usr/share/doc/foo/README"* ]]
}

@test "towel_export_bin_wrapper creates an executable wrapper and host symlink" {
	HOME="$BATS_TEST_TMPDIR/home"
	mkdir -p "$HOME"

	run towel_export_bin_wrapper /usr/bin/somecmd
	[ "$status" -eq 0 ]

	local wrapper="$TOWEL_DATA/exports/bin/somecmd"
	[ -f "$wrapper" ]
	[ -x "$wrapper" ]
	grep -q "command: somecmd" "$wrapper"
	grep -q 'towel" exec "somecmd"' "$wrapper"
	[ -L "$HOME/.local/bin/somecmd" ]
}
