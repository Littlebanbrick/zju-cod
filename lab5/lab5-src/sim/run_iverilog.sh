#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."
mkdir -p build

case "${1:-noHazard}" in
    noHazard)     DEFINE="-DTEST_NOHazard";   ROM="program/noHazard.mem" ;;
    Hazard_NOP)   DEFINE="-DTEST_HAZARD_NOP"; ROM="program/Hazard_NOP.mem" ;;
    Hazard_Stall) DEFINE="-DTEST_HAZARD_STALL"; ROM="program/Hazard_Stall.mem" ;;
    ISA)          DEFINE="-DTEST_ISA";          ROM="program/ISA.mem" ;;
    *) echo "usage: $0 [noHazard|Hazard_NOP|Hazard_Stall|ISA]" >&2; exit 2 ;;
esac

iverilog -g2012 $DEFINE \
    -DROM_FILE="\"$ROM\"" -DRAM_FILE="\"program/D_mem.mem\"" \
    -I src -s socTest_tb \
    -o "build/lab5_${1:-noHazard}.out" \
    src/*.v sim/socTest_tb.v
vvp "build/lab5_${1:-noHazard}.out"
