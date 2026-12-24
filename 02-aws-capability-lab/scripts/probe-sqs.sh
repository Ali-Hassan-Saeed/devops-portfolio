#!/usr/bin/env bash
set -uo pipefail
source "$(dirname "$0")/_common.sh"
require_emulator

QUEUE="$(name sqs)"

echo "=== SQS capability probe ==="
echo "queue: $QUEUE"
echo

echo "CREATE queue"
run_probe "create-queue" aws_em sqs create-queue --queue-name "$QUEUE"

echo
echo "GET queue URL"
URL=$(aws_em sqs get-queue-url --queue-name "$QUEUE" --query 'QueueUrl' --output text 2>/dev/null)
echo "  URL: $URL"

echo
echo "GET queue attributes"
run_probe "get-queue-attributes" aws_em sqs get-queue-attributes \
  --queue-url "$URL" \
  --attribute-names ApproximateNumberOfMessages

echo
echo "SEND message"
run_probe "send-message" aws_em sqs send-message \
  --queue-url "$URL" \
  --message-body "hello from emulator $(date +%s)"

echo
echo "RECEIVE message"
RECV=$(aws_em sqs receive-message --queue-url "$URL" --max-number-of-messages 1 --wait-time-seconds 0 2>&1)
echo "$RECV"

RECEIPT=$(echo "$RECV" | grep -o '"ReceiptHandle": "[^"]*"' | head -1 | sed 's/"ReceiptHandle": "//;s/"//')
echo "  ReceiptHandle: ${RECEIPT:-<none>}"

echo
echo "DELETE message"
if [ -n "$RECEIPT" ]; then
  run_probe "delete-message" aws_em sqs delete-message --queue-url "$URL" --receipt-handle "$RECEIPT"
else
  echo "  FAIL  delete-message (no receipt handle — receive returned no messages)"
fi

echo
echo "DELETE queue"
run_probe "delete-queue" aws_em sqs delete-queue --queue-url "$URL"

echo
echo "=== done ==="
