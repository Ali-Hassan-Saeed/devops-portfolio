#!/usr/bin/env bash
set -e
source "$(dirname "$0")/_common.sh"
require_emulator
echo "name(s3)     = $(name s3)"
echo "name(sqs,42) = $(name sqs 42)"
run_probe "s3 ls" aws_em s3 ls
