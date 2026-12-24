#!/usr/bin/env bash
set -uo pipefail
source "$(dirname "$0")/_common.sh"
require_emulator

BUCKET="$(name s3)"
KEY="hello.txt"
FILE="/tmp/${BUCKET}-${KEY}"

echo "=== S3 capability probe ==="
echo "bucket: $BUCKET"
echo

echo "CREATE bucket"
run_probe "create-bucket" aws_em s3api create-bucket --bucket "$BUCKET"

echo
echo "LIST buckets"
run_probe "list-buckets" aws_em s3api list-buckets --query "Buckets[?Name=='$BUCKET'].Name" --output text

echo
echo "HEAD bucket"
run_probe "head-bucket" aws_em s3api head-bucket --bucket "$BUCKET"

echo
echo "PUT object"
echo "hello from emulator" > "$FILE"
run_probe "put-object" aws_em s3api put-object --bucket "$BUCKET" --key "$KEY" --body "$FILE"

echo
echo "LIST objects"
run_probe "list-objects-v2" aws_em s3api list-objects-v2 --bucket "$BUCKET" --query "Contents[].Key" --output text

echo
echo "GET object"
run_probe "get-object" aws_em s3api get-object --bucket "$BUCKET" --key "$KEY" "/tmp/${BUCKET}-out.txt"

echo
echo "DELETE object"
run_probe "delete-object" aws_em s3api delete-object --bucket "$BUCKET" --key "$KEY"

echo
echo "DELETE bucket"
run_probe "delete-bucket" aws_em s3api delete-bucket --bucket "$BUCKET"

rm -f "$FILE" "/tmp/${BUCKET}-out.txt"

echo
echo "=== done ==="
