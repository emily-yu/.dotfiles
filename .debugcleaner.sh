function cleanfile() {
	if [ -z "$1" ]; then
		echo "Error: usage: cleanfile filename" >&2
		return 1
	fi

	local fullfile="$1"
	local filename="${fullfile##*/}"

	if [ ! -f "$fullfile" ]; then
		echo "Error: file '$fullfile' not found" >&2
		return 1
	fi

	local extension
	extension=$([[ "$filename" = *.* ]] && echo ".${filename##*.}" || echo '')

	if [ -z "$extension" ]; then
		echo "Error: file has no extension, cannot determine language" >&2
		return 1
	fi

	echo "Processing $filename ($extension)"

	case "$extension" in
	.txt|.pdf )
		echo "text or pdf file, no debugging lines to delete"
		return 0
		;;
	.swift|.py )
		echo "swift or python file"
		sed -i '' '/print(/d' "$fullfile" || { echo "Error: sed failed on '$fullfile'" >&2; return 1; }
		;;
	.js )
		echo "javascript file"
		sed -i '' '/console.log(/d' "$fullfile" || { echo "Error: sed failed on '$fullfile'" >&2; return 1; }
		;;
	.sh )
		echo "terminal script"
		sed -i '' '/echo/d' "$fullfile" || { echo "Error: sed failed on '$fullfile'" >&2; return 1; }
		;;
	.java )
		echo "java file"
		sed -i '' '/System.out.print/d' "$fullfile" || { echo "Error: sed failed on '$fullfile'" >&2; return 1; }
		;;
	.h|.m )
		echo "objective c file"
		sed -i '' '/NSLog(@/d' "$fullfile" || { echo "Error: sed failed on '$fullfile'" >&2; return 1; }
		sed -i '' '/NSString */d' "$fullfile" || { echo "Error: sed failed on '$fullfile'" >&2; return 1; }
		sed -i '' '/printf(/d' "$fullfile" || { echo "Error: sed failed on '$fullfile'" >&2; return 1; }
		;;
	* )
		echo "Error: unsupported file extension '$extension'" >&2
		return 1
		;;
	esac

	echo "Cleaned debug statements from $filename"
}