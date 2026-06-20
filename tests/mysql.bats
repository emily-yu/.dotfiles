#!/usr/bin/env bats

load test_helper

setup() {
    source "$REPO_DIR/.mysql-simple-output.sh"
}

@test "login function is defined after sourcing" {
    type -t login | grep -q 'function'
}

@test "login function accepts a password argument" {
    # Verify the function body references \$1 (the password parameter)
    local body
    body="$(type login)"
    echo "$body" | grep -q '\$1'
}
