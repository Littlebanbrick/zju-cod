#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
for test in noHazard Hazard_NOP Hazard_Stall ISA; do
    ./sim/run_iverilog.sh "$test"
done
