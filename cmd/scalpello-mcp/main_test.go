package main

import (
	"bufio"
	"bytes"
	"net"
	"path/filepath"
	"strings"
	"testing"
)

func TestSocket(t *testing.T) {
	env := map[string]string{"XDG_STATE_HOME": "/state"}
	get := func(k string) string { return env[k] }
	if s, _ := socket("shop", get); s != "/state/scalpello/mcp/shop.sock" {
		t.Errorf("socket = %s", s)
	}
	env["SCALPELLO_MCP_SOCKET"] = "/tmp/x.sock"
	if s, _ := socket("shop", get); s != "/tmp/x.sock" {
		t.Errorf("socket with SCALPELLO_MCP_SOCKET = %s", s)
	}
}

// An Emacs that answers every line with the same line, upper-cased: the bridge
// copies both ways, and adds nothing.
func TestPipe(t *testing.T) {
	path := filepath.Join(t.TempDir(), "e.sock")
	l, err := net.Listen("unix", path)
	if err != nil {
		t.Fatal(err)
	}
	go func() {
		c, err := l.Accept()
		if err != nil {
			return
		}
		defer c.Close()
		r := bufio.NewScanner(c)
		for r.Scan() {
			c.Write([]byte(strings.ToUpper(r.Text()) + "\n"))
		}
	}()
	conn, err := net.Dial("unix", path)
	if err != nil {
		t.Fatal(err)
	}
	var out bytes.Buffer
	if err := pipe(conn, strings.NewReader("{\"a\":1}\n{\"b\":2}\n"), &out); err != nil {
		t.Fatal(err)
	}
	if got := out.String(); got != "{\"A\":1}\n{\"B\":2}\n" {
		t.Errorf("out = %q", got)
	}
}
