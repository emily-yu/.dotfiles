#!/usr/bin/env bats

load test_helper

setup() {
    # Create a temporary working directory for each test
    TEST_TMPDIR="$(mktemp -d)"
    source "$REPO_DIR/.debugcleaner.sh"
}

teardown() {
    rm -rf "$TEST_TMPDIR"
}

# ---------- Extension detection ----------

@test "cleanfile detects .py extension" {
    local f="$TEST_TMPDIR/hello.py"
    printf 'x = 1\nprint("debug")\ny = 2\n' > "$f"
    run cleanfile "$f"
    [[ "$output" == *".py"* ]]
}

@test "cleanfile detects .js extension" {
    local f="$TEST_TMPDIR/app.js"
    printf 'let x = 1;\nconsole.log("hi");\n' > "$f"
    run cleanfile "$f"
    [[ "$output" == *".js"* ]]
}

@test "cleanfile detects .java extension" {
    local f="$TEST_TMPDIR/Main.java"
    printf 'int x = 1;\nSystem.out.println("hi");\n' > "$f"
    run cleanfile "$f"
    [[ "$output" == *".java"* ]]
}

@test "cleanfile detects .sh extension" {
    local f="$TEST_TMPDIR/run.sh"
    printf 'echo "debug"\nx=1\n' > "$f"
    run cleanfile "$f"
    [[ "$output" == *".sh"* ]]
}

@test "cleanfile detects .swift extension" {
    local f="$TEST_TMPDIR/app.swift"
    printf 'let x = 1\nprint("debug")\n' > "$f"
    run cleanfile "$f"
    [[ "$output" == *".swift"* ]]
}

# ---------- Python ----------

@test "cleanfile removes print() lines from .py files" {
    local f="$TEST_TMPDIR/hello.py"
    printf 'x = 1\nprint("debug")\ny = 2\n' > "$f"
    cd "$TEST_TMPDIR"
    cleanfile "$f"
    # print line should be gone
    ! grep -q 'print(' "$f"
    # non-print lines should remain
    grep -q 'x = 1' "$f"
    grep -q 'y = 2' "$f"
}

@test "cleanfile preserves .py file with no print statements" {
    local f="$TEST_TMPDIR/clean.py"
    printf 'x = 1\ny = 2\n' > "$f"
    cp "$f" "$f.orig"
    cd "$TEST_TMPDIR"
    cleanfile "$f"
    diff "$f" "$f.orig"
}

# ---------- JavaScript ----------

@test "cleanfile removes console.log() lines from .js files" {
    local f="$TEST_TMPDIR/app.js"
    printf 'let x = 1;\nconsole.log("debug");\nlet y = 2;\n' > "$f"
    cd "$TEST_TMPDIR"
    cleanfile "$f"
    ! grep -q 'console.log(' "$f"
    grep -q 'let x = 1;' "$f"
    grep -q 'let y = 2;' "$f"
}

# ---------- Shell ----------

@test "cleanfile removes echo lines from .sh files" {
    local f="$TEST_TMPDIR/run.sh"
    printf 'x=1\necho "debug"\ny=2\n' > "$f"
    cd "$TEST_TMPDIR"
    cleanfile "$f"
    ! grep -q 'echo' "$f"
    grep -q 'x=1' "$f"
    grep -q 'y=2' "$f"
}

# ---------- Java ----------

@test "cleanfile removes System.out.print lines from .java files" {
    local f="$TEST_TMPDIR/Main.java"
    printf 'int x = 1;\nSystem.out.println("hi");\nint y = 2;\n' > "$f"
    cd "$TEST_TMPDIR"
    cleanfile "$f"
    ! grep -q 'System.out.print' "$f"
    grep -q 'int x = 1;' "$f"
    grep -q 'int y = 2;' "$f"
}

# ---------- Swift ----------

@test "cleanfile removes print() lines from .swift files" {
    local f="$TEST_TMPDIR/app.swift"
    printf 'let x = 1\nprint("debug")\nlet y = 2\n' > "$f"
    cd "$TEST_TMPDIR"
    cleanfile "$f"
    ! grep -q 'print(' "$f"
    grep -q 'let x = 1' "$f"
    grep -q 'let y = 2' "$f"
}

# ---------- Objective-C ----------

@test "cleanfile removes NSLog lines from .m files" {
    local f="$TEST_TMPDIR/ViewController.m"
    printf 'int x = 1;\nNSLog(@"debug");\nint y = 2;\n' > "$f"
    cd "$TEST_TMPDIR"
    cleanfile "$f"
    ! grep -q 'NSLog(@' "$f"
    grep -q 'int x = 1;' "$f"
    grep -q 'int y = 2;' "$f"
}

@test "cleanfile removes printf lines from .h files" {
    local f="$TEST_TMPDIR/header.h"
    printf 'int x = 1;\nprintf("debug");\nint y = 2;\n' > "$f"
    cd "$TEST_TMPDIR"
    cleanfile "$f"
    ! grep -q 'printf(' "$f"
    grep -q 'int x = 1;' "$f"
    grep -q 'int y = 2;' "$f"
}

# ---------- No-op file types ----------

@test "cleanfile does not modify .txt files" {
    local f="$TEST_TMPDIR/notes.txt"
    printf 'print("hello")\nconsole.log("hi")\necho "hey"\n' > "$f"
    cp "$f" "$f.orig"
    cd "$TEST_TMPDIR"
    cleanfile "$f"
    diff "$f" "$f.orig"
}

@test "cleanfile does not modify .pdf files" {
    local f="$TEST_TMPDIR/doc.pdf"
    printf 'some content\n' > "$f"
    cp "$f" "$f.orig"
    cd "$TEST_TMPDIR"
    cleanfile "$f"
    diff "$f" "$f.orig"
}

# ---------- Multiple debug lines ----------

@test "cleanfile removes multiple print lines from .py file" {
    local f="$TEST_TMPDIR/multi.py"
    printf 'x = 1\nprint("a")\ny = 2\nprint("b")\nz = 3\n' > "$f"
    cd "$TEST_TMPDIR"
    cleanfile "$f"
    ! grep -q 'print(' "$f"
    grep -q 'x = 1' "$f"
    grep -q 'y = 2' "$f"
    grep -q 'z = 3' "$f"
}
