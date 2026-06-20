# test_helper.bash
# Shared setup for bats tests in this repo.

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

# ---------- sed compatibility shim ----------
# The dotfiles scripts use `sed -i '' …` (BSD/macOS syntax).
# On Linux (GNU sed), we need a wrapper that strips the empty '' argument.
# We create a wrapper script on PATH instead of a shell function so it works
# reliably in all subshell contexts (bats runs tests in subshells).

unset -f sed 2>/dev/null
_SHIM_DIR="$(mktemp -d)"
cat > "$_SHIM_DIR/sed" << 'SHIMEOF'
#!/usr/bin/env bash
args=("$@")
if [[ "${args[0]}" == "-i" && "${args[1]}" == "" ]]; then
    /usr/bin/sed -i "${args[@]:2}"
else
    /usr/bin/sed "$@"
fi
SHIMEOF
chmod +x "$_SHIM_DIR/sed"
export PATH="$_SHIM_DIR:$PATH"
