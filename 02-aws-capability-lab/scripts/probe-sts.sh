#!/usr/bin/env bash
set -uo pipefail
source "$(dirname "$0")/_common.sh"
require_emulator

ROLE="$(name sts-role)"

echo "=== STS capability probe ==="
echo

echo "GET caller identity (current credentials)"
run_probe "get-caller-identity" aws_em sts get-caller-identity

echo
echo "CREATE a role to assume"
TRUST=$(jq -n '{
  Version: "2012-10-17",
  Statement: [{
    Effect: "Allow",
    Principal: {AWS: "arn:aws:iam::000000000000:root"},
    Action: "sts:AssumeRole"
  }]
}')
ROLE_ARN=$(aws_em iam create-role --role-name "$ROLE" \
  --assume-role-policy-document "$TRUST" --query 'Role.Arn' --output text 2>&1)
if [ $? -eq 0 ]; then
  echo "  role created: $ROLE_ARN"
else
  echo "  FAIL  create-role: $ROLE_ARN"
  exit 1
fi

echo
echo "ASSUME role"
CREDS=$(aws_em sts assume-role --role-arn "$ROLE_ARN" --role-session-name probe-session 2>&1)
if echo "$CREDS" | grep -q '"AccessKeyId"'; then
  echo "  PASS  assume-role"
  echo "$CREDS" | jq -r '.Credentials | {AccessKeyId, Expiration}'
else
  echo "  FAIL  assume-role"
  echo "  $CREDS"
fi

echo
echo "CLEANUP"
aws_em iam delete-role --role-name "$ROLE" >/dev/null 2>&1 || true
echo "  role deleted"

echo
echo "=== done ==="
