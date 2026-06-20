#!/usr/bin/env bash
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)/.shared-utils.sh"

# Replaces apiKey values with <YOUR-API-KEY> in all matching files, commits,
# then restores the original keys locally.
#   apiremoveall "commit message"
function apiremoveall() {
	local valuetbh
	valuetbh="$(grep apiKey * -lR)"
	echo "$valuetbh"
	local -a vars=( $valuetbh )
	echo "First  word of var: '${vars[0]}'"
	echo "Second word of var: '${vars[1]}'"
	echo "Number of words in var: '${#vars[@]}'"
	for (( c=0; c<${#vars[@]}; c++ )); do
		echo "Welcome $c times"
		local filepath
		filepath="$(resolve_filepath "${vars[c]}")"
		echo "$filepath"
		apiremovefile "$filepath" "$1"
	done
}

# Replaces apiKey in a single file, commits, then restores.
#   apiremovefile filename "commit message"
function apiremovefile() {
	local key
	key="$(getvariable "$1")"

	echo "$key"
	sed_inplace "s/$key/<YOUR-API-KEY>/g" "$1"
	git add "$1"
	git commit -m "$2"
	sed_inplace "s/<YOUR-API-KEY>/$key/g" "$1"
}

# Extracts the API key value (between double quotes) from a var apiKey line.
function getvariable() {
	local teststring
	teststring=$(grep -E 'var apiKey' "$1")
	echo "$teststring" | cut -d '"' -f2 | cut -d '"' -f1
}
