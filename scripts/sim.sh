#!/bin/bash
# Runs the testbenches in TB/ with the Vivado simulator, up to 4 at once.
#   bash scripts/sim.sh             every TB/*_tb.v
#   bash scripts/sim.sh cache_tb    just that one
# Other files in TB/ (such as a fake memory) are compiled in as helpers.
# A testbench passes when it prints PASS lines, no FAIL lines, and reaches $finish.
# Settings: VIVADO_BIN = Vivado's bin folder, SIM_LIMIT = seconds per tool step.

root=$(cd "$(dirname "$0")/.." && pwd)
viv=${VIVADO_BIN:-/c/AMDDesignTools/2025.2/Vivado/bin}
limit=${SIM_LIMIT:-60}
shopt -s nullglob

[ -f "$viv/xvlog.bat" ] || { echo "Vivado simulator not found in $viv. Set VIVADO_BIN."; exit 1; }

tests=("$@")
if [ ${#tests[@]} -eq 0 ]; then
  for f in "$root"/TB/*_tb.v; do tests+=("$(basename "$f" .v)"); done
fi
[ ${#tests[@]} -gt 0 ] || { echo "No testbenches found in TB/."; exit 1; }

sources=()
for f in "$root"/RTL/*.v; do sources+=("$(cygpath -m "$f")"); done
for f in "$root"/TB/*.v; do
  case "$f" in *_tb.v) ;; *) sources+=("$(cygpath -m "$f")");; esac
done

out=$(mktemp -d)

# Runs one tool. If it hangs, stops that tool and everything it started.
step() {
  "$@" </dev/null >>log.txt 2>&1 &
  local pid=$! end=$((SECONDS + limit))
  while kill -0 $pid 2>/dev/null; do
    if [ $SECONDS -ge $end ]; then
      taskkill //T //F //PID "$(cat /proc/$pid/winpid)" >/dev/null 2>&1
      wait $pid 2>/dev/null
      return 124
    fi
    sleep 0.2
  done
  wait $pid
}

# Writes the verdict for one testbench to result.txt.
run_one() {
  local tb=$1
  mkdir "$out/$tb" && cd "$out/$tb" || return
  echo "FAILED: script error" >result.txt
  [ -f "$root/TB/$tb.v" ] || { echo "FAILED: TB/$tb.v does not exist" >result.txt; return; }
  # The time limit inside the simulation catches a missing $finish.
  printf 'run 10 ms\nexit\n' >run.tcl
  step "$viv/xvlog.bat" "${sources[@]}" "$(cygpath -m "$root/TB/$tb.v")" ||
    { echo "FAILED: does not compile" >result.txt; return; }
  step "$viv/xelab.bat" "$tb" -s sim -timescale 1ns/1ps ||
    { echo "FAILED: modules do not connect (xelab)" >result.txt; return; }
  step "$viv/xsim.bat" sim -tclbatch run.tcl
  local code=$?
  if [ $code -eq 124 ]; then echo "FAILED: stuck for ${limit}s, look for a loop that never ends"
  elif [ $code -ne 0 ] || grep -qE '^(ERROR|FATAL|Fatal|Error)' log.txt; then echo "FAILED: simulator error"
  elif grep -q '^FAIL' log.txt; then echo "FAILED: $(grep -c '^FAIL' log.txt) check(s)"
  elif ! grep -q '^\$finish called' log.txt; then echo "FAILED: never reached \$finish"
  elif ! grep -q '^PASS' log.txt; then echo "NO CHECKS: it ran, but prints no PASS or FAIL lines"
  else echo "PASSED: $(grep -c '^PASS' log.txt) checks"
  fi >result.txt
}

for tb in "${tests[@]}"; do
  while [ "$(jobs -rp | wc -l)" -ge 4 ]; do wait -n; done
  run_one "$tb" &
done
wait

bad=0
for tb in "${tests[@]}"; do
  result=$(cat "$out/$tb/result.txt")
  echo "== $tb: $result"
  # Show only what the testbench or the tools reported.
  sed -nE '/^#* ?run 10 ms/,/^#* ?exit/p' "$out/$tb/log.txt" 2>/dev/null | grep -vE '^(run 10 ms|exit|#)' | head -n 200
  grep -E '^(ERROR|WARNING|CRITICAL WARNING)' "$out/$tb/log.txt" 2>/dev/null
  case "$result" in PASSED*) ;; *) bad=1;; esac
done

if [ $bad -eq 0 ]; then rm -rf "$out"; else echo; echo "Full logs: $(cygpath -w "$out")"; fi
exit $bad
