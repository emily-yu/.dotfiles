#!/usr/bin/env bash
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)/.shared-utils.sh"

function gosetup() {
	echo -e "\n" >> ~/.bash_profile
	append_export "GOPATH" "$PWD/go-directory"
	append_export "GOROOT" "/usr/local/opt/go/libexec"
	append_export "PATH" "\$PATH:\$GOPATH/bin"
	append_export "PATH" "\$PATH:\$GOROOT/bin"

	mkdir -p go-directory/{bin,src,pkg}

	# hello world file
	cat > go-directory/src/hello.go <<'EOF'
package main

import "fmt"

func main() {
	fmt.Println("hello world")
}
EOF

	log_status "Finished setting Go up!"
	echo "Try it out by running:"
	echo "----------------------"
	echo "cd go-directory/src"
	echo "go run hello.go"

	open ~/.bash_profile
}
