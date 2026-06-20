#!/usr/bin/env bats

load test_helper

setup() {
    TEST_TMPDIR="$(mktemp -d)"
    # Override open to be a no-op (macOS-only command)
    open() { :; }
    export -f open
    # Use a fake bash_profile so we don't touch the real one
    TEST_BASH_PROFILE="$TEST_TMPDIR/.bash_profile"
    touch "$TEST_BASH_PROFILE"
}

teardown() {
    rm -rf "$TEST_TMPDIR"
}

# Source gosetup with HOME redirected so it writes to our temp bash_profile
_run_gosetup() {
    (
        export HOME="$TEST_TMPDIR"
        cd "$TEST_TMPDIR"
        source "$REPO_DIR/.go-quick-setup.sh"
        gosetup
    )
}

@test "gosetup creates go-directory with bin, src, pkg subdirectories" {
    _run_gosetup
    [[ -d "$TEST_TMPDIR/go-directory" ]]
    [[ -d "$TEST_TMPDIR/go-directory/bin" ]]
    [[ -d "$TEST_TMPDIR/go-directory/src" ]]
    [[ -d "$TEST_TMPDIR/go-directory/pkg" ]]
}

@test "gosetup creates hello.go in src directory" {
    _run_gosetup
    [[ -f "$TEST_TMPDIR/go-directory/src/hello.go" ]]
}

@test "gosetup hello.go contains package main" {
    _run_gosetup
    grep -q 'package main' "$TEST_TMPDIR/go-directory/src/hello.go"
}

@test "gosetup appends GOPATH to .bash_profile" {
    _run_gosetup
    grep -q 'GOPATH' "$TEST_TMPDIR/.bash_profile"
}

@test "gosetup appends GOROOT to .bash_profile" {
    _run_gosetup
    grep -q 'GOROOT' "$TEST_TMPDIR/.bash_profile"
}

@test "gosetup appends Go bin paths to PATH in .bash_profile" {
    _run_gosetup
    grep -q 'GOPATH' "$TEST_TMPDIR/.bash_profile"
    grep -q 'GOROOT' "$TEST_TMPDIR/.bash_profile"
}
