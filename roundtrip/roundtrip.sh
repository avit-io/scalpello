#!/bin/sh
# The loop on two real clusters: kind makes them, kubectl reads them, Emacs runs the steps.
# Needs docker, and kind, kubectl, emacs and git in the PATH, and bottega in $BOTTEGA (or beside
# this repository): nix develop .#roundtrip has them.
#   sh roundtrip/roundtrip.sh
set -eu

for cluster in roundtrip-eu roundtrip-us; do
  kind get clusters 2>/dev/null | grep -qx "$cluster" || kind create cluster --name "$cluster" --wait 180s
done

emacs --batch -Q -L lisp -L "${BOTTEGA:-../bottega}/lisp" -L roundtrip -l roundtrip -f roundtrip-run-and-exit < /dev/null
