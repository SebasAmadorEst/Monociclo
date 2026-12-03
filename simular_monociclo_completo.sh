#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")" && pwd)"
OUT="$ROOT/simulaciones"
BUILD="$OUT/build/monociclo_completo"
mkdir -p "$BUILD" "$OUT/logs" "$OUT/vcd"
cd "$ROOT/integracion/validacion_completa"
{
  ghdl -a --std=08 --workdir="$BUILD" "$ROOT/tb_helpers_pkg.vhd"
  for m in PC MuxPC IM RU IU ALU BU DM CU; do
    ghdl -a --std=08 --workdir="$BUILD" "$ROOT/componentes/$m/$m.vhd"
  done
  ghdl -a --std=08 --workdir="$BUILD" ../monociclo.vhd monociclo_completo_tb.vhd
  ghdl -e --std=08 --workdir="$BUILD" monociclo
  ghdl -e --std=08 --workdir="$BUILD" monociclo_completo_tb
  ghdl -r --std=08 --workdir="$BUILD" monociclo_completo_tb --assert-level=error --stop-time=2850ns --vcd="$OUT/vcd/monociclo_completo_tb.vcd"
} 2>&1 | tee "$OUT/logs/monociclo_completo.log"
grep -q '=== Fin ===' "$OUT/logs/monociclo_completo.log"

python3 "$ROOT/verificar_instrucciones.py"
