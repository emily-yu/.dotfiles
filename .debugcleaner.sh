source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)/.shared-utils.sh"

# Map of file extension to the debug/print patterns to remove.
declare -A DEBUG_PATTERNS
DEBUG_PATTERNS=(
	[.swift]='print('
	[.py]='print('
	[.js]='console.log('
	[.sh]='echo'
	[.java]='System.out.print'
	[.h]='NSLog(@|NSString \*|printf('
	[.m]='NSLog(@|NSString \*|printf('
)

function cleanfile() {
	log_status "Function Executed"

	local fullfile="$1"
	local filename="${fullfile##*/}"
	local extension
	extension="$(get_file_extension "$filename")"
	echo "$extension"
	echo "$filename"

	if [[ "$extension" == ".txt" || "$extension" == ".pdf" ]]; then
		echo "text or pdf file, no debugging lines to delete"
		echo "exiting case statement"
		return
	fi

	local patterns="${DEBUG_PATTERNS[$extension]}"
	if [[ -z "$patterns" ]]; then
		echo "unsupported file type"
		echo "exiting case statement"
		return
	fi

	echo "$extension file"
	# Split on | to support multiple patterns per extension (e.g. Obj-C)
	IFS='|' read -ra pattern_list <<< "$patterns"
	for pat in "${pattern_list[@]}"; do
		remove_lines_matching "$pat" "./$filename"
	done
	echo "deleted"
	echo "exiting case statement"
}
