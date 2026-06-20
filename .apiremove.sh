#invoke: apiremoveall "commit message"
#changes all variables named apiKey in repository to <YOUR-API-KEY> and commits them all
function apiremoveall() {
	if [ -z "$1" ]; then
		echo "Error: commit message required. Usage: apiremoveall \"commit message\"" >&2
		return 1
	fi

	valuetbh="$(grep apiKey * -lR 2>/dev/null)"
	if [ -z "$valuetbh" ]; then
		echo "No files containing apiKey found." >&2
		return 1
	fi

	echo "$valuetbh"
	vars=( $valuetbh )
	echo "Number of files: '${#vars[@]}'"
	for (( c=0; c<${#vars[@]}; c++ ))
	do  
	   local dir
	   dir="$(cd "$(dirname "${vars[c]}")" && pwd -P)" || {
	       echo "Error: could not resolve directory for '${vars[c]}'" >&2
	       return 1
	   }
	   local filepath="$dir/$(basename "${vars[c]}")"
	   echo "Processing file $((c+1))/${#vars[@]}: $filepath"
	   apiremovefile "$filepath" "$1" || {
	       echo "Error: apiremovefile failed for '$filepath'" >&2
	       return 1
	   }
	done
}

#invoke: apiremovefile filename "commit message"
#use for single commits
#commits a version to local git with <YOUR-API-KEY>
function apiremovefile() {
	if [ -z "$1" ] || [ -z "$2" ]; then
		echo "Error: usage: apiremovefile filename \"commit message\"" >&2
		return 1
	fi

	if [ ! -f "$1" ]; then
		echo "Error: file '$1' not found" >&2
		return 1
	fi

	local key
	key="$(getvariable "$1")"

	if [ -z "$key" ]; then
		echo "Error: no apiKey found in '$1'" >&2
		return 1
	fi

	echo "Replacing key in $1"
	sed -i '' "s/$key/<YOUR-API-KEY>/g" "$1" || {
		echo "Error: sed replacement failed for '$1'" >&2
		return 1
	}

	if ! git add "$1"; then
		echo "Error: git add failed for '$1', restoring original key" >&2
		sed -i '' "s/<YOUR-API-KEY>/$key/g" "$1"
		return 1
	fi

	if ! git commit -m "$2"; then
		echo "Error: git commit failed, restoring original key" >&2
		sed -i '' "s/<YOUR-API-KEY>/$key/g" "$1"
		return 1
	fi

	sed -i '' "s/<YOUR-API-KEY>/$key/g" "$1"
}

#gets the api key as long as it is between double quotes
#var apiKey = "asdfasdfasdfasfasdfdas"
function getvariable() {
	if [ -z "$1" ] || [ ! -f "$1" ]; then
		echo "" 
		return 1
	fi

	local teststring
	teststring=$(grep -E 'var apiKey' "$1" 2>/dev/null)
	if [ -z "$teststring" ]; then
		echo ""
		return 1
	fi

	echo "$teststring" | cut -d '"' -f2 | cut -d '"' -f1
}