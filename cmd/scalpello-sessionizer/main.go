// Comando scalpello-sessionizer: il tmux-sessionizer di Primeagen, con Emacs.
//
// Sceglie un progetto con fzf (o lo riceve come argomento) e porta il
// terminale nella sua sessione tmux, creandola se serve. Una sessione nuova
// ha due finestre:
//
//	editor  emacsclient collegato al daemon con lo stesso nome della sessione
//	shell   una shell nella radice del progetto
//
// Il daemon si chiama come la sessione: chiudere la finestra non perde i
// buffer, e ogni progetto ha il suo Emacs, come ogni progetto ha il suo nvim.
//
// Configurazione da ambiente:
//
//	SCALPELLO_PROGETTI  radici separate da ":" (predefinito ~/progetti:~/lavoro)
//	SCALPELLO_EDITOR    comando della finestra editor; {sessione} viene
//	                    sostituito (predefinito: emacsclient -s {sessione} -t -a '' .)
package main

import (
	"errors"
	"fmt"
	"os"
	"os/exec"
	"path/filepath"
	"sort"
	"strings"
)

const (
	radiciPredefinite = "~/progetti:~/lavoro"
	editorPredefinito = "emacsclient -s {sessione} -t -a '' ."
)

func main() {
	if err := esegui(os.Args[1:]); err != nil {
		fmt.Fprintln(os.Stderr, "scalpello-sessionizer:", err)
		os.Exit(1)
	}
}

func esegui(argomenti []string) error {
	home, err := os.UserHomeDir()
	if err != nil {
		return err
	}

	var cartella string
	if len(argomenti) > 0 {
		cartella, err = filepath.Abs(espandi(argomenti[0], home))
		if err != nil {
			return err
		}
	} else {
		candidati := progetti(radici(os.Getenv("SCALPELLO_PROGETTI"), home))
		if len(candidati) == 0 {
			return errors.New("nessun progetto trovato: imposta SCALPELLO_PROGETTI")
		}
		cartella, err = scegli(candidati)
		if err != nil || cartella == "" {
			return err // annullato in fzf: si esce in silenzio
		}
	}

	nome := nomeSessione(cartella)
	stato := Stato{
		DentroTmux: os.Getenv("TMUX") != "",
		Esiste:     exec.Command("tmux", "has-session", "-t="+nome).Run() == nil,
	}
	editor := os.Getenv("SCALPELLO_EDITOR")
	if editor == "" {
		editor = editorPredefinito
	}

	for _, passo := range Piano(stato, nome, cartella, editor) {
		cmd := exec.Command("tmux", passo...)
		cmd.Stdin, cmd.Stdout, cmd.Stderr = os.Stdin, os.Stdout, os.Stderr
		if err := cmd.Run(); err != nil {
			return fmt.Errorf("tmux %s: %w", strings.Join(passo, " "), err)
		}
	}
	return nil
}

// Stato è ciò che serve sapere di tmux per decidere cosa fare.
type Stato struct {
	DentroTmux bool // il comando gira dentro un client tmux
	Esiste     bool // la sessione del progetto c'è già
}

// Piano restituisce le invocazioni di tmux, in ordine. È una funzione pura:
// tutta la logica sta qui ed è testata senza tmux.
func Piano(s Stato, nome, cartella, editor string) [][]string {
	var passi [][]string
	if !s.Esiste {
		comandoEditor := strings.ReplaceAll(editor, "{sessione}", nome) +
			`; exec "${SHELL:-sh}"` // chiuso Emacs, resta una shell
		passi = append(passi,
			[]string{"new-session", "-d", "-s", nome, "-c", cartella, "-n", "editor", comandoEditor},
			[]string{"new-window", "-d", "-t", nome + ":", "-n", "shell", "-c", cartella},
		)
	}
	if s.DentroTmux {
		passi = append(passi, []string{"switch-client", "-t", nome})
	} else {
		passi = append(passi, []string{"attach-session", "-t", nome})
	}
	return passi
}

// nomeSessione ricava il nome della sessione (e del daemon) dalla cartella.
// tmux non accetta "." e ":" nei nomi; li usiamo come separatori.
func nomeSessione(cartella string) string {
	base := filepath.Base(filepath.Clean(cartella))
	return strings.NewReplacer(".", "_", ":", "_").Replace(base)
}

// radici divide la variabile d'ambiente ed espande "~".
func radici(valore, home string) []string {
	if strings.TrimSpace(valore) == "" {
		valore = radiciPredefinite
	}
	var out []string
	for _, r := range strings.Split(valore, ":") {
		if r = strings.TrimSpace(r); r != "" {
			out = append(out, espandi(r, home))
		}
	}
	return out
}

func espandi(percorso, home string) string {
	if percorso == "~" {
		return home
	}
	if strings.HasPrefix(percorso, "~/") {
		return filepath.Join(home, percorso[2:])
	}
	return percorso
}

// progetti elenca le sottocartelle dirette (non nascoste) di ogni radice.
// Le radici che non esistono vengono saltate.
func progetti(radici []string) []string {
	var out []string
	for _, r := range radici {
		voci, err := os.ReadDir(r)
		if err != nil {
			continue
		}
		for _, v := range voci {
			if v.IsDir() && !strings.HasPrefix(v.Name(), ".") {
				out = append(out, filepath.Join(r, v.Name()))
			}
		}
	}
	sort.Strings(out)
	return out
}

// scegli passa i candidati a fzf e restituisce la riga scelta.
func scegli(candidati []string) (string, error) {
	if _, err := exec.LookPath("fzf"); err != nil {
		return "", errors.New("serve fzf nel PATH (oppure passa la cartella come argomento)")
	}
	cmd := exec.Command("fzf", "--prompt", "progetto> ", "--height", "100%", "--reverse")
	cmd.Stdin = strings.NewReader(strings.Join(candidati, "\n"))
	cmd.Stderr = os.Stderr
	out, err := cmd.Output()
	var uscita *exec.ExitError
	if errors.As(err, &uscita) && (uscita.ExitCode() == 1 || uscita.ExitCode() == 130) {
		return "", nil // nessuna scelta o Esc
	}
	return strings.TrimSpace(string(out)), err
}
