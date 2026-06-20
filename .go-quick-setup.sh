function gosetup() {
	if ! command -v go &>/dev/null; then
		echo "Error: go is not installed. Please install Go first." >&2
		return 1
	fi

	if [ -d "go-directory" ]; then
		echo "Error: go-directory already exists in $PWD" >&2
		return 1
	fi

	echo -e "\n" >> ~/.bash_profile
	echo -e "export GOPATH=$PWD/go-directory" >> ~/.bash_profile
	echo -e "export GOROOT=/usr/local/opt/go/libexec" >> ~/.bash_profile
	echo -e "export PATH=\$PATH:\$GOPATH/bin" >> ~/.bash_profile
	echo -e "export PATH=\$PATH:\$GOROOT/bin" >> ~/.bash_profile

	mkdir -p go-directory/bin go-directory/src go-directory/pkg || {
		echo "Error: failed to create go directory structure" >&2
		return 1
	}

	# hello world file
	cat > go-directory/src/hello.go <<'EOF'
package main

import "fmt"

func main() {
	fmt.Println("hello world")
}
EOF

	if [ $? -ne 0 ]; then
		echo "Error: failed to create hello.go" >&2
		return 1
	fi

	echo "Finished setting Go up!"
	echo "Try it out by running:"
	echo "----------------------"
	echo "cd go-directory/src"
	echo "go run hello.go"

	if command -v open &>/dev/null; then
		open ~/.bash_profile
	else
		echo "Reload your shell or run: source ~/.bash_profile"
	fi
}
