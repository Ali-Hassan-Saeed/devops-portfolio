#!/usr/bin/env bash
set -uo pipefail
source "$(dirname "$0")/_common.sh"
require_emulator

REPO="$(name ecr)"

echo "=== ECR capability probe ==="
echo "repo: $REPO"
echo

echo "CREATE repository"
REPO_URI=$(aws_em ecr create-repository --repository-name "$REPO" \
  --query 'repository.repositoryUri' --output text 2>&1)
if [ $? -eq 0 ]; then
  echo "  PASS  create-repository"
  echo "        $REPO_URI"
else
  echo "  FAIL  create-repository"
  echo "        $REPO_URI"
  exit 1
fi

echo
echo "DESCRIBE repositories"
run_probe "describe-repositories" aws_em ecr describe-repositories \
  --repository-names "$REPO" \
  --query 'repositories[].{Name:repositoryName,Uri:repositoryUri}'

echo
echo "GET login password"
PASS_OUT=$(aws_em ecr get-login-password 2>&1)
if [ $? -eq 0 ] && [ -n "$PASS_OUT" ]; then
  echo "  PASS  get-login-password (length: ${#PASS_OUT})"
else
  echo "  FAIL  get-login-password"
  echo "        $PASS_OUT"
fi

echo
echo "LIST images"
run_probe "list-images" aws_em ecr list-images --repository-name "$REPO"

echo
echo "DELETE repository (force)"
run_probe "delete-repository" aws_em ecr delete-repository \
  --repository-name "$REPO" --force

echo
echo "=== done ==="
