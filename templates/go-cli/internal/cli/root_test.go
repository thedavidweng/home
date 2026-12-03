package cli

import (
	"bytes"
	"encoding/json"
	"testing"
)

func TestRootJSON(t *testing.T) {
	var out, errOut bytes.Buffer
	cmd := NewRootCmd("0.1.0", &out, &errOut)
	cmd.SetArgs([]string{"--json"})

	if err := cmd.Execute(); err != nil {
		t.Fatalf("execute failed: %v", err)
	}
	if errOut.Len() != 0 {
		t.Fatalf("unexpected stderr: %s", errOut.String())
	}

	var got map[string]string
	if err := json.Unmarshal(out.Bytes(), &got); err != nil {
		t.Fatalf("invalid json output: %v", err)
	}
	if got["version"] != "0.1.0" {
		t.Fatalf("expected version 0.1.0, got %q", got["version"])
	}
}
