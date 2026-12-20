#!/bin/sh
# Reproduction runner for the Max-Flow silent-parser-failure demo.
# STATUS: written 2026-12-20, NOT YET EXECUTED in the audit session
# (execution was blocked by an execution-risk notice on the source tree;
# run this to convert the hand-traced predictions into measured logs).
#
# Usage: sh run_repro.sh /path/to/repo/main.py
# Expected results (hand-traced from source, to be confirmed by running):
#   valid.in          -> stdout "5", exit 0
#   truncated.in      -> stdout "0", exit 0   (SILENT WRONG ANSWER; intended graph flow is 5)
#   negative-id.in    -> no output, does not terminate (kill after timeout)
#   out-of-range.in   -> IndexError traceback, exit != 0 (loud crash)
#   trailing-token.in -> IndexError traceback, exit != 0 (loud crash; first network's answer is lost too)
set -u
SOLVER="${1:?usage: run_repro.sh /path/to/main.py}"
cd "$(dirname "$0")"
for f in valid truncated negative-id out-of-range trailing-token; do
  echo "=== $f.in ==="
  timeout 5 python3 "$SOLVER" < "$f.in" > "$f.stdout" 2> "$f.stderr"
  echo "exit_code=$?"
  echo "stdout:"; cat "$f.stdout"
  echo "stderr:"; cat "$f.stderr"
done
