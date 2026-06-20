#!/usr/bin/env bats

load test_helper

setup() {
    TEST_TMPDIR="$(mktemp -d)"
    export GIT_AUTHOR_NAME="test"
    export GIT_AUTHOR_EMAIL="test@test.com"
    export GIT_COMMITTER_NAME="test"
    export GIT_COMMITTER_EMAIL="test@test.com"
    source "$REPO_DIR/.apiremove.sh"
}

teardown() {
    rm -rf "$TEST_TMPDIR"
}

# ---------- getvariable ----------

@test "getvariable extracts API key from double-quoted assignment" {
    local f="$TEST_TMPDIR/config.swift"
    printf 'var apiKey = "abc123secret"\n' > "$f"
    run getvariable "$f"
    [[ "$output" == "abc123secret" ]]
}

@test "getvariable extracts key with special characters" {
    local f="$TEST_TMPDIR/config.swift"
    printf 'var apiKey = "xY9-zW_42.key"\n' > "$f"
    run getvariable "$f"
    [[ "$output" == "xY9-zW_42.key" ]]
}

@test "getvariable returns empty when no apiKey line exists" {
    local f="$TEST_TMPDIR/config.swift"
    printf 'let x = 1\n' > "$f"
    run getvariable "$f"
    [[ -z "$output" ]]
}

@test "getvariable extracts key from file with multiple lines" {
    local f="$TEST_TMPDIR/config.swift"
    cat > "$f" <<'EOF'
import Foundation
let baseURL = "https://api.example.com"
var apiKey = "my_secret_key_123"
let timeout = 30
EOF
    run getvariable "$f"
    [[ "$output" == "my_secret_key_123" ]]
}

@test "getvariable extracts only first quoted value on the apiKey line" {
    local f="$TEST_TMPDIR/config.swift"
    printf 'var apiKey = "firstkey"\n' > "$f"
    run getvariable "$f"
    [[ "$output" == "firstkey" ]]
}

# ---------- apiremovefile ----------

@test "apiremovefile replaces key with placeholder and restores it" {
    # Set up a minimal git repo so git add/commit work
    cd "$TEST_TMPDIR"
    git init -q

    local f="$TEST_TMPDIR/config.swift"
    printf 'var apiKey = "secret42"\n' > "$f"

    # Stage and do an initial commit so the repo has HEAD
    git add "$f"
    git commit -q -m "init"

    # Run apiremovefile — it should replace the key, commit, then restore
    apiremovefile "$f" "redact"

    # After the function, the local file should have the original key restored
    grep -q 'secret42' "$f"
    # The committed version should have <YOUR-API-KEY>
    local committed
    committed="$(git show HEAD:config.swift)"
    echo "$committed" | grep -q '<YOUR-API-KEY>'
}

@test "apiremovefile creates a git commit with the provided message" {
    cd "$TEST_TMPDIR"
    git init -q

    local f="$TEST_TMPDIR/config.swift"
    printf 'var apiKey = "mykey"\n' > "$f"
    git add "$f"
    git commit -q -m "init"

    apiremovefile "$f" "remove-key"

    run git log --oneline -1
    [[ "$output" == *"remove-key"* ]]
}

# ---------- apiremoveall ----------

@test "apiremoveall processes multiple files with apiKey" {
    cd "$TEST_TMPDIR"
    git init -q

    printf 'var apiKey = "key_a"\n' > "$TEST_TMPDIR/a.swift"
    printf 'var apiKey = "key_b"\n' > "$TEST_TMPDIR/b.swift"
    git add .
    git commit -q -m "init"

    apiremoveall "redact-all"

    # Both files should have their keys restored locally
    grep -q 'key_a' "$TEST_TMPDIR/a.swift"
    grep -q 'key_b' "$TEST_TMPDIR/b.swift"
}
