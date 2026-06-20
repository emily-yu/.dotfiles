#invoke: apiremoveall "commit message"
#changes all variables named apiKey in repository to <YOUR-API-KEY> and commits them all
function apiremoveall() {
	if [ -z "$1" ]; then
		echo "Usage: apiremoveall \"commit message\""
		return 1
	fi

	valuetbh="$(grep -rlF 'apiKey' .)"
	if [ -z "$valuetbh" ]; then
		echo "No files containing apiKey found."
		return 0
	fi
	echo "$valuetbh"

	while IFS= read -r file; do
		echo "Processing: $file"
		apiremovefile "$file" "$1"
	done <<< "$valuetbh"
}

#invoke: apiremovefile filename "commit message"
#use for single commits
#commits a version to local git with <YOUR-API-KEY>
function apiremovefile() { #$1 takes first parameter, $2 takes second parameter, etc.
	if [ -z "$1" ] || [ -z "$2" ]; then
		echo "Usage: apiremovefile filename \"commit message\""
		return 1
	fi

	if [ ! -f "$1" ]; then
		echo "Error: File '$1' not found."
		return 1
	fi

	key="$(getvariable "$1")" #sets temp to original api key variable

	if [ -z "$key" ]; then
		echo "Error: No apiKey found in '$1'."
		return 1
	fi

	#replace api, commit it, and replace it with original api variable again
	sed -i '' "s/${key//\//\\/}/<YOUR-API-KEY>/g" "$1" #replace key w/ <YOUR-API-KEY>
	git add "$1" #git add w/ replaced key
	git commit -m "$2" #git add with message
	sed -i '' "s/<YOUR-API-KEY>/${key//\//\\/}/g" "$1" #replace <YOUR-API-KEY> w/ original key
}

#gets the api key as long as it is between double quotes
#var apiKey = "asdfasdfasdfasfasdfdas"
function getvariable() {
	if [ ! -f "$1" ]; then
		echo ""
		return 1
	fi
	teststring=$(grep -E 'var apiKey' "$1")
	echo "$teststring" | cut -d '"' -f2 | cut -d '"' -f1
}
