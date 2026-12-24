#!/usr/bin/env bash
set -uo pipefail
cd "$(dirname "$0")/.."

TS=$(date +%Y%m%d-%H%M%S)
mkdir -p evidence
OUT="evidence/run-all-${TS}.txt"

{
  echo "=== Project 02 — all probes ($TS) ==="
  echo
  for probe in probe-s3.sh probe-dynamodb.sh probe-sqs.sh probe-sns.sh \
               probe-sns-policy.sh probe-iam.sh probe-sts.sh probe-ecr.sh; do
    echo "###########################################################"
    echo "## $probe"
    echo "###########################################################"
    ./scripts/"$probe" || echo "PROBE FAILED: $probe"
    echo
  done
  echo "=== done ==="
} | tee "$OUT"

echo
echo "Full run saved to: $OUT"
