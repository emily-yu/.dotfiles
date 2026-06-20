#!/usr/bin/env bash
# Shared utility functions used across dotfile scripts.

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"

# Cross-platform sed in-place edit (macOS uses -i '', GNU/Linux uses -i).
#   sed_inplace 's/foo/bar/g' file.txt
function sed_inplace() {
	if sed --version 2>/dev/null | grep -q 'GNU'; then
		sed -i "$@"
	else
		sed -i '' "$@"
	fi
}

# Remove all lines matching a pattern from a file.
#   remove_lines_matching 'print(' myfile.py
function remove_lines_matching() {
	local pattern="$1"
	local file="$2"
	sed_inplace "/${pattern}/d" "$file"
}

# Resolve a possibly-relative path to its absolute form.
#   resolve_filepath ./some/relative/file.txt
function resolve_filepath() {
	echo "$(cd "$(dirname "$1")" && pwd -P)/$(basename "$1")"
}

# Extract the file extension (including the dot), or empty string if none.
#   ext=$(get_file_extension "script.py")   # => .py
function get_file_extension() {
	local filename="${1##*/}"
	if [[ "$filename" == *.* ]]; then
		echo ".${filename##*.}"
	fi
}

# Print a status message with a consistent prefix.
#   log_status "Processing file.py"
function log_status() {
	echo "-- $* --"
}

# Append an export line to ~/.bash_profile, avoiding duplicates.
#   append_export "GOPATH" "$PWD/go-directory"
function append_export() {
	local var_name="$1"
	local var_value="$2"
	local line="export ${var_name}=${var_value}"
	if ! grep -qF "$line" ~/.bash_profile 2>/dev/null; then
		echo -e "$line" >> ~/.bash_profile
	fi
}
