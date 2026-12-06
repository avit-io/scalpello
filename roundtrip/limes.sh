#!/bin/sh
# Limes at a real edge: a kind cluster with Traefik, a service that answers, one that does not,
# and Prometheus; traffic from here; Emacs reads the page (roundtrip/limes-roundtrip.el).
# Needs docker, and kind, kubectl, curl and emacs in the PATH (nix develop .#roundtrip has them).
#   sh roundtrip/limes.sh
set -eu

cluster=limes
kind get clusters 2>/dev/null | grep -qx "$cluster" || kind create cluster --name "$cluster" --wait 180s
k="kubectl --context kind-$cluster"

$k apply -f roundtrip/limes-edge.yaml
for deployment in good traefik prometheus; do
  $k -n limes rollout status "deployment/$deployment" --timeout=300s
done

background=""
trap 'kill $background 2>/dev/null || true' EXIT
$k -n limes port-forward service/traefik 18000:8000 >/dev/null 2>&1 &
background="$background $!"
$k -n limes port-forward service/prometheus 19090:9090 >/dev/null 2>&1 &
background="$background $!"

# Traffic at the edge, for as long as Limes looks: to the one that answers and to the one that
# does not.
( while :; do
    curl -s -m 2 -o /dev/null -H 'Host: good.test' http://127.0.0.1:18000/hostname || true
    curl -s -m 2 -o /dev/null -H 'Host: bad.test' http://127.0.0.1:18000/ || true
    sleep 0.1
  done ) &
background="$background $!"

emacs --batch -Q -L lisp -L "${BOTTEGA:-../bottega}/lisp" -L roundtrip -l limes-roundtrip -f limes-roundtrip-run-and-exit < /dev/null
