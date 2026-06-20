function gosetup() {
	gopath="$PWD/go-directory"

	{
		echo ""
		echo "export GOPATH=\"$gopath\""
		echo "export GOROOT=/usr/local/opt/go/libexec"
		echo "export PATH=\"\$PATH:\$GOPATH/bin\""
		echo "export PATH=\"\$PATH:\$GOROOT/bin\""
	} >> ~/.bash_profile

	mkdir -p "$gopath"/{bin,src,pkg}

	# hello world file
	cat > "$gopath/src/hello.go" <<'EOF'
package main

import "fmt"

func main() {
	fmt.Println("hello world")
}
EOF

	echo "Finished setting Go up!"
	echo "Try it out by running:"
	echo "----------------------"
	echo "cd $gopath/src"
	echo "go run hello.go"

	open ~/.bash_profile
}
