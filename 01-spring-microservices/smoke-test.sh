#!/usr/bin/env bash
set -euo pipefail

BASE="http://localhost:8080"
SKU="SKU-SMOKE-$(date +%s)"
FAIL=0

step() { printf "\n== %s\n" "$1"; }
check() {
  local desc="$1"; shift
  if "$@" > /dev/null 2>&1; then
    echo "  PASS: $desc"
  else
    echo "  FAIL: $desc"
    FAIL=1
  fi
}

step "Waiting for gateway health"
for i in $(seq 1 60); do
  if curl -sf "$BASE/actuator/health" | grep -q '"status":"UP"'; then
    echo "  gateway is UP"; break
  fi
  sleep 2
  if [ "$i" -eq 60 ]; then echo "  gateway did not start"; exit 1; fi
done

step "Creating product $SKU"
PRODUCT=$(curl -sf -X POST "$BASE/api/products" \
  -H "Content-Type: application/json" \
  -d "{\"sku\":\"$SKU\",\"name\":\"Smoke Widget\",\"description\":\"smoke\",\"price\":9.99}")
echo "  $PRODUCT"

step "Creating inventory for $SKU (quantity 10)"
INV=$(curl -sf -X POST "$BASE/api/inventory" \
  -H "Content-Type: application/json" \
  -d "{\"sku\":\"$SKU\",\"quantity\":10}")
echo "  $INV"

step "Creating order for 3 units of $SKU"
ORDER=$(curl -sf -X POST "$BASE/api/orders" \
  -H "Content-Type: application/json" \
  -d "{\"customerId\":\"smoke-customer\",\"items\":[{\"sku\":\"$SKU\",\"quantity\":3}]}")
echo "  $ORDER"

step "Verifying inventory decreased to 7"
QTY=$(curl -sf "$BASE/api/inventory/$SKU" | grep -o '"quantity":[0-9]*' | cut -d: -f2)
echo "  quantity=$QTY"
if [ "$QTY" != "7" ]; then echo "  FAIL: expected 7"; FAIL=1; else echo "  PASS"; fi

step "Verifying missing SKU returns 404"
CODE=$(curl -s -o /dev/null -w '%{http_code}' "$BASE/api/inventory/NOPE-SKU")
echo "  status=$CODE"
if [ "$CODE" != "404" ]; then echo "  FAIL: expected 404"; FAIL=1; else echo "  PASS"; fi

step "Verifying order rejection (insufficient stock)"
CODE=$(curl -s -o /dev/null -w '%{http_code}' -X POST "$BASE/api/orders" \
  -H "Content-Type: application/json" \
  -d "{\"customerId\":\"smoke-2\",\"items\":[{\"sku\":\"$SKU\",\"quantity\":999}]}")
echo "  status=$CODE"
if [ "$CODE" != "422" ]; then echo "  FAIL: expected 422"; FAIL=1; else echo "  PASS"; fi

step "Verifying correlation ID is echoed"
CID=$(curl -s -D - -o /dev/null -H "X-Correlation-ID: smoke-test-123" "$BASE/api/products" | grep -i '^x-correlation-id' | tr -d '\r' | awk '{print $2}')
echo "  X-Correlation-ID=$CID"
if [[ "$CID" != "smoke-test-123"* ]]; then echo "  FAIL: correlation id not propagated"; FAIL=1; else echo "  PASS"; fi

echo
if [ "$FAIL" -eq 0 ]; then
  echo "SMOKE TEST: PASS"
else
  echo "SMOKE TEST: FAIL"
  exit 1
fi