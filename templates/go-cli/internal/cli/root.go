package cli

import (
	"encoding/json"
	"fmt"
	"io"
	"os"

	"github.com/spf13/cobra"
)

type Options struct {
	JSON     bool
	ReadOnly bool
	DryRun   bool
	Confirm  bool
}

func NewRootCmd(version string, out, errOut io.Writer) *cobra.Command {
	opts := &Options{}
	cmd := &cobra.Command{
		Use:           "{{PROJECT_NAME}}",
		Version:       version,
		SilenceUsage:  true,
		SilenceErrors: true,
		RunE: func(cmd *cobra.Command, _ []string) error {
			if opts.JSON {
				return json.NewEncoder(out).Encode(map[string]string{
					"name":    cmd.Name(),
					"version": version,
				})
			}
			return cmd.Help()
		},
	}
	cmd.SetOut(out)
	cmd.SetErr(errOut)

	flags := cmd.PersistentFlags()
	flags.BoolVar(&opts.JSON, "json", false, "output structured JSON")
	flags.BoolVar(&opts.ReadOnly, "read-only", false, "disallow mutating operations")
	flags.BoolVar(&opts.DryRun, "dry-run", false, "preview changes without writing")
	flags.BoolVar(&opts.Confirm, "confirm", false, "confirm destructive operations")
	return cmd
}

func Execute(version string) int {
	cmd := NewRootCmd(version, os.Stdout, os.Stderr)
	if err := cmd.Execute(); err != nil {
		_, _ = fmt.Fprintln(os.Stderr, err)
		return 1
	}
	return 0
}
