#!/usr/bin/env bash
set -uo pipefail
source "$(dirname "$0")/_common.sh"
require_emulator

TABLE="$(name ddb)"
KEY="item-1"

echo "=== DynamoDB capability probe ==="
echo "table: $TABLE"
echo

echo "CREATE table"
run_probe "create-table" aws_em dynamodb create-table \
  --table-name "$TABLE" \
  --attribute-definitions AttributeName=id,AttributeType=S \
  --key-schema AttributeName=id,KeyType=HASH \
  --billing-mode PAY_PER_REQUEST

echo
echo "DESCRIBE table"
run_probe "describe-table" aws_em dynamodb describe-table --table-name "$TABLE" \
  --query "Table.{Name:TableName,Status:TableStatus,Keys:KeySchema}"

echo
echo "PUT item"
run_probe "put-item" aws_em dynamodb put-item --table-name "$TABLE" \
  --item '{"id":{"S":"item-1"},"name":{"S":"Widget"},"count":{"N":"1"}}'

echo
echo "GET item"
run_probe "get-item" aws_em dynamodb get-item --table-name "$TABLE" \
  --key '{"id":{"S":"item-1"}}'

echo
echo "UPDATE item (set count=5)"
run_probe "update-item" aws_em dynamodb update-item --table-name "$TABLE" \
  --key '{"id":{"S":"item-1"}}' \
  --update-expression 'SET #c = :v' \
  --expression-attribute-names '{"#c":"count"}' \
  --expression-attribute-values '{":v":{"N":"5"}}' \
  --return-values ALL_NEW

echo
echo "GET item after update"
run_probe "get-item after update" aws_em dynamodb get-item --table-name "$TABLE" \
  --key '{"id":{"S":"item-1"}}'

echo
echo "SCAN"
run_probe "scan" aws_em dynamodb scan --table-name "$TABLE" \
  --query "Items[].id.S" --output text

echo
echo "DELETE item"
run_probe "delete-item" aws_em dynamodb delete-item --table-name "$TABLE" \
  --key '{"id":{"S":"item-1"}}'

echo
echo "DELETE table"
run_probe "delete-table" aws_em dynamodb delete-table --table-name "$TABLE"

echo
echo "=== done ==="
