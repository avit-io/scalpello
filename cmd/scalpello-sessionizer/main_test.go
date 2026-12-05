package main

import (
	"os"
	"path/filepath"
	"reflect"
	"testing"
)

func TestNomeSessione(t *testing.T) {
	casi := map[string]string{
		"/home/a/progetti/scalpello": "scalpello",
		"/home/a/progetti/avit.io/":  "avit_io",
		"/home/a/strano:nome":        "strano_nome",
		"/home/a/.config":            "_config",
	}
	for in, atteso := range casi {
		if got := nomeSessione(in); got != atteso {
			t.Errorf("nomeSessione(%q) = %q, atteso %q", in, got, atteso)
		}
	}
}

func TestPianoSessioneNuovaDaFuori(t *testing.T) {
	got := Piano(Stato{}, "scalpello", "/p/scalpello", "emacsclient -s {sessione} -t -a '' .")
	atteso := [][]string{
		{"new-session", "-d", "-s", "scalpello", "-c", "/p/scalpello", "-n", "editor",
			`emacsclient -s scalpello -t -a '' .; exec "${SHELL:-sh}"`},
		{"new-window", "-d", "-t", "scalpello:", "-n", "shell", "-c", "/p/scalpello"},
		{"attach-session", "-t", "scalpello"},
	}
	if !reflect.DeepEqual(got, atteso) {
		t.Fatalf("piano:\n%q\natteso:\n%q", got, atteso)
	}
}

func TestPianoSessioneEsistenteDaDentro(t *testing.T) {
	got := Piano(Stato{DentroTmux: true, Esiste: true}, "x", "/p/x", "ed")
	atteso := [][]string{{"switch-client", "-t", "x"}}
	if !reflect.DeepEqual(got, atteso) {
		t.Fatalf("piano %q, atteso %q", got, atteso)
	}
}

func TestRadici(t *testing.T) {
	got := radici(" ~/a : /b ::", "/home/u")
	if atteso := []string{"/home/u/a", "/b"}; !reflect.DeepEqual(got, atteso) {
		t.Fatalf("radici = %q, atteso %q", got, atteso)
	}
	got = radici("", "/home/u")
	if atteso := []string{"/home/u/progetti", "/home/u/lavoro"}; !reflect.DeepEqual(got, atteso) {
		t.Fatalf("radici predefinite = %q, atteso %q", got, atteso)
	}
}

func TestProgetti(t *testing.T) {
	r := t.TempDir()
	for _, d := range []string{"b", "a", ".nascosta"} {
		if err := os.Mkdir(filepath.Join(r, d), 0o755); err != nil {
			t.Fatal(err)
		}
	}
	if err := os.WriteFile(filepath.Join(r, "file"), nil, 0o644); err != nil {
		t.Fatal(err)
	}
	got := progetti([]string{r, filepath.Join(r, "non-esiste")})
	atteso := []string{filepath.Join(r, "a"), filepath.Join(r, "b")}
	if !reflect.DeepEqual(got, atteso) {
		t.Fatalf("progetti = %q, atteso %q", got, atteso)
	}
}
