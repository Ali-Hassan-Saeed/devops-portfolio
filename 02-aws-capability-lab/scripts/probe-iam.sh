#!/usr/bin/env bash
set -uo pipefail
source "$(dirname "$0")/_common.sh"
require_emulator

USER="$(name iam-user)"
ROLE="$(name iam-role)"
POLICY_ARN="arn:aws:iam::aws:policy/AmazonS3ReadOnlyAccess"

echo "=== IAM capability probe ==="
echo "user: $USER"
echo "role: $ROLE"
echo

echo "CREATE user"
run_probe "create-user" aws_em iam create-user --user-name "$USER"

echo
echo "GET user"
run_probe "get-user" aws_em iam get-user --user-name "$USER" \
  --query 'User.{Name:UserName,Arn:Arn}'

echo
echo "LIST users (filter)"
run_probe "list-users" aws_em iam list-users --query "Users[?UserName=='$USER'].UserName" --output text

echo
echo "CREATE role (trust policy: allow account to assume)"
TRUST=$(jq -n '{
  Version: "2012-10-17",
  Statement: [{
    Effect: "Allow",
    Principal: {AWS: "arn:aws:iam::000000000000:root"},
    Action: "sts:AssumeRole"
  }]
}')
ROLE_ARN=$(aws_em iam create-role \
  --role-name "$ROLE" \
  --assume-role-policy-document "$TRUST" \
  --query 'Role.Arn' --output text 2>&1)
if [ $? -eq 0 ]; then
  echo "  PASS  create-role"
  echo "        $ROLE_ARN"
else
  echo "  FAIL  create-role"
  echo "        $ROLE_ARN"
fi

echo
echo "GET role"
run_probe "get-role" aws_em iam get-role --role-name "$ROLE" \
  --query 'Role.{Name:RoleName,Arn:Arn}'

echo
echo "ATTACH managed policy"
ATTACH_OK=0
if run_probe "attach-role-policy" aws_em iam attach-role-policy \
  --role-name "$ROLE" --policy-arn "$POLICY_ARN"; then
  ATTACH_OK=1
fi

echo
echo "LIST attached policies"
run_probe "list-attached-role-policies" aws_em iam list-attached-role-policies \
  --role-name "$ROLE"

echo
echo "DETACH policy"
if [ "$ATTACH_OK" -eq 1 ]; then
  run_probe "detach-role-policy" aws_em iam detach-role-policy \
    --role-name "$ROLE" --policy-arn "$POLICY_ARN"
else
  echo "  SKIP  detach-role-policy (not attached)"
fi

echo
echo "DELETE role"
run_probe "delete-role" aws_em iam delete-role --role-name "$ROLE"

echo
echo "DELETE user"
run_probe "delete-user" aws_em iam delete-user --user-name "$USER"

echo
echo "=== done ==="
