#!/bin/sh
# The loop on two real clusters: kind makes them, kubectl reads them, Emacs runs the steps.
# Needs docker, and kind, kubectl, emacs and git in the PATH (nix develop .#giro has them).
#   sh giro/giro.sh
set -eu

for cluster in giro-eu giro-us; do
  kind get clusters 2>/dev/null | grep -qx "$cluster" || kind create cluster --name "$cluster" --wait 180s
done

emacs --batch -Q -L lisp -L giro -l giro -f giro-run-and-exit
