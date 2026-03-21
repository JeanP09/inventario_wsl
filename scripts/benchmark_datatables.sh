#!/usr/bin/env bash
set -euo pipefail

BASE_URL="${1:-http://localhost/inventario_wsl}"
ITERATIONS="${2:-20}"
COOKIE_FILE="${3:-}"
OUT_DIR="${4:-reports}"
TIMESTAMP="$(date +%Y%m%d_%H%M%S)"
OUT_TXT="$OUT_DIR/benchmark_${TIMESTAMP}.txt"
OUT_CSV="$OUT_DIR/benchmark_${TIMESTAMP}.csv"

ENDPOINTS=(
  "ajax/datatable-productos.ajax.php?perfilOculto=Administrador"
  "ajax/datatable-ventas.ajax.php"
  "vistas/modulos/productos.php"
  "vistas/modulos/ventas.php"
)

mkdir -p "$OUT_DIR"

echo "endpoint,avg_s,p95_s,min_s,max_s,iterations" > "$OUT_CSV"

run_endpoint() {
  local endpoint="$1"
  local tmp
  tmp=$(mktemp)

  for ((i=1; i<=ITERATIONS; i++)); do
    if [[ -n "$COOKIE_FILE" ]]; then
      curl -sS -o /dev/null -b "$COOKIE_FILE" -w "%{time_total}\n" "$BASE_URL/$endpoint" >> "$tmp"
    else
      curl -sS -o /dev/null -w "%{time_total}\n" "$BASE_URL/$endpoint" >> "$tmp"
    fi
  done

  local avg p95 min max
  avg=$(awk '{s+=$1} END {if (NR>0) printf "%.4f", s/NR; else print "0.0000"}' "$tmp")
  min=$(sort -n "$tmp" | head -n1)
  max=$(sort -n "$tmp" | tail -n1)
  p95=$(sort -n "$tmp" | awk 'BEGIN{p=0.95} {a[NR]=$1} END {if (NR==0) {print "0.0000"; exit} idx=int(NR*p); if (idx<1) idx=1; if (idx>NR) idx=NR; printf "%.4f", a[idx]}')

  printf "%-55s avg=%ss  p95=%ss  min=%ss  max=%ss\n" "$endpoint" "$avg" "$p95" "$min" "$max" | tee -a "$OUT_TXT"
  echo "\"$endpoint\",$avg,$p95,$min,$max,$ITERATIONS" >> "$OUT_CSV"

  rm -f "$tmp"
}

{
  echo "Benchmark URL base: $BASE_URL"
  echo "Iteraciones por endpoint: $ITERATIONS"
  if [[ -n "$COOKIE_FILE" ]]; then
    echo "Cookie file: $COOKIE_FILE"
  fi
  echo
} | tee "$OUT_TXT"

for endpoint in "${ENDPOINTS[@]}"; do
  run_endpoint "$endpoint"
done

echo | tee -a "$OUT_TXT"
echo "Reporte guardado en:" | tee -a "$OUT_TXT"
echo "- $OUT_TXT" | tee -a "$OUT_TXT"
echo "- $OUT_CSV" | tee -a "$OUT_TXT"
