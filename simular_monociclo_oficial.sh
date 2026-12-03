#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")" && pwd)"
OUT="$ROOT/simulaciones"
BUILD="$OUT/build/monociclo_oficial"
mkdir -p "$BUILD" "$OUT/logs" "$OUT/vcd"
cd "$ROOT/integracion/oficial"
{
  ghdl -a --std=08 --workdir="$BUILD" "$ROOT/tb_helpers_pkg.vhd"
  for m in PC MuxPC IM RU IU ALU BU DM CU; do
    ghdl -a --std=08 --workdir="$BUILD" "$ROOT/componentes/$m/$m.vhd"
  done
  ghdl -a --std=08 --workdir="$BUILD" ../monociclo.vhd monociclo_oficial_tb.vhd
  ghdl -e --std=08 --workdir="$BUILD" monociclo
  ghdl -e --std=08 --workdir="$BUILD" monociclo_oficial_tb
  ghdl -r --std=08 --workdir="$BUILD" monociclo_oficial_tb --assert-level=error --stop-time=800ns --vcd="$OUT/vcd/monociclo_oficial_tb.vcd"
} 2>&1 | tee "$OUT/logs/monociclo_oficial.log"
grep -q 'MONOCICLO: TODAS LAS PRUEBAS CORRECTAS' "$OUT/logs/monociclo_oficial.log"
