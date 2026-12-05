// Command scalpello-mcp: joins an agent to the applications of an Emacs.
//
// The Model Context Protocol is spoken by Emacs itself (lisp/scalpello-mcp.el),
// on a local socket; an agent starts a program and talks to its standard input
// and output. This is that program, and it does nothing else: it copies lines
// both ways. It knows no tool and reads no message, so it cannot add to what
// Emacs offers, nor take from it.
//
// Which Emacs: the one named like the argument (the sessionizer gives every
// project a daemon named like its tmux session), or "default". In that Emacs,
// M-x scalpello-mcp-start opens the socket.
//
//	scalpello-mcp [NAME]
//
// The socket is $XDG_STATE_HOME/scalpello/mcp/NAME.sock (default
// ~/.local/state/scalpello/mcp/NAME.sock), or SCALPELLO_MCP_SOCKET if set.
package main

import (
	"fmt"
	"io"
	"net"
	"os"
	"path/filepath"
)

func main() {
	if err := run(os.Args[1:], os.Stdin, os.Stdout); err != nil {
		fmt.Fprintln(os.Stderr, "scalpello-mcp:", err)
		os.Exit(1)
	}
}

// socket is where the Emacs called name listens, as scalpello-mcp-socket says.
func socket(name string, getenv func(string) string) (string, error) {
	if s := getenv("SCALPELLO_MCP_SOCKET"); s != "" {
		return s, nil
	}
	state := getenv("XDG_STATE_HOME")
	if state == "" {
		home, err := os.UserHomeDir()
		if err != nil {
			return "", err
		}
		state = filepath.Join(home, ".local", "state")
	}
	return filepath.Join(state, "scalpello", "mcp", name+".sock"), nil
}

func run(args []string, in io.Reader, out io.Writer) error {
	name := "default"
	switch len(args) {
	case 0:
	case 1:
		name = args[0]
	default:
		return fmt.Errorf("usage: scalpello-mcp [NAME]")
	}
	path, err := socket(name, os.Getenv)
	if err != nil {
		return err
	}
	conn, err := net.Dial("unix", path)
	if err != nil {
		return fmt.Errorf("no Emacs listens at %s (M-x scalpello-mcp-start there): %w", path, err)
	}
	defer conn.Close()
	return pipe(conn, in, out)
}

// pipe copies in to conn and conn to out, until either side ends. When the agent
// closes its input, Emacs is told no more is coming; what it still has to say
// (a wait that ends later) is copied until it closes too.
func pipe(conn net.Conn, in io.Reader, out io.Writer) error {
	back := make(chan error, 1)
	go func() {
		_, err := io.Copy(out, conn)
		back <- err
	}()
	if _, err := io.Copy(conn, in); err != nil {
		return err
	}
	if c, ok := conn.(interface{ CloseWrite() error }); ok {
		c.CloseWrite()
	}
	return <-back
}
