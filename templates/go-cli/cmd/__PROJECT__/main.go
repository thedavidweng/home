package main

import (
	"os"

	"github.com/thedavidweng/{{PROJECT_NAME}}/internal/cli"
)

var version = "dev"

func main() {
	os.Exit(cli.Execute(version))
}
