#!/usr/bin/env bash
# Test de estres del motor de leads. Ejecuta los 8 escenarios contra el webhook.
# Uso:  WEBHOOK="https://TU-SUBDOMINIO.app.n8n.cloud/webhook/nexo-lead-entrante" ./correr-tests.sh
set -u
WEBHOOK="${WEBHOOK:-https://TU-SUBDOMINIO.app.n8n.cloud/webhook/nexo-lead-entrante}"
DIR="$(cd "$(dirname "$0")" && pwd)"

for f in "$DIR"/*.json; do
  nombre="$(basename "$f")"
  echo ""
  echo "=============================================================="
  echo "TEST: $nombre"
  echo "--------------------------------------------------------------"
  python3 -c "import json,sys; d=json.load(open(sys.argv[1])); print(d.get('_descripcion',''))" "$f"
  echo "--- respuesta ---"
  curl -s -o /tmp/resp.txt -w "HTTP %{http_code} en %{time_total}s\n" \
       -X POST "$WEBHOOK" \
       -H "Content-Type: application/json" \
       --data-binary @"$f"
  cat /tmp/resp.txt; echo ""
  sleep 3
done

echo ""
echo "=============================================================="
echo "Reejecutando el test 07 para verificar el filtro anti-bucle..."
curl -s -w "\nHTTP %{http_code}\n" -X POST "$WEBHOOK" \
     -H "Content-Type: application/json" \
     --data-binary @"$DIR/07-camino-infeliz-duplicado.json"
echo ""
echo "Listo. Revisa la tabla Log_Ejecuciones en Airtable."
