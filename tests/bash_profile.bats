#!/usr/bin/env bats

load test_helper

@test ".bash_profile defines gs alias for git status" {
    grep -q 'alias gs="git status"' "$REPO_DIR/.bash_profile"
}

@test ".bash_profile defines gcm alias for git commit -m" {
    grep -q 'alias gcm="git commit -m"' "$REPO_DIR/.bash_profile"
}

@test ".bash_profile defines python alias for python3" {
    grep -q 'alias python="python3"' "$REPO_DIR/.bash_profile"
}

@test ".bash_profile defines gp alias with --follow-tags" {
    grep -q 'alias gp="git push --follow-tags"' "$REPO_DIR/.bash_profile"
}

@test ".bash_profile defines pipi alias for pip install" {
    grep -q 'pipi=' "$REPO_DIR/.bash_profile"
}
