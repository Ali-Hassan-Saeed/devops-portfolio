#!/usr/bin/env bash
set -uo pipefail
source "$(dirname "$0")/_common.sh"
require_emulator

TOPIC="$(name sns)"
QUEUE="$(name sns-sub)"

echo "=== SNS→SQS with explicit queue policy ==="
echo "topic: $TOPIC"
echo "queue: $QUEUE"
echo

TOPIC_ARN=$(aws_em sns create-topic --name "$TOPIC" --query 'TopicArn' --output text)
QUEUE_URL=$(aws_em sqs create-queue --queue-name "$QUEUE" --query 'QueueUrl' --output text)
QUEUE_ARN=$(aws_em sqs get-queue-attributes --queue-url "$QUEUE_URL" \
  --attribute-names QueueArn --query 'Attributes.QueueArn' --output text)

echo "SET queue policy (allow SNS from this topic to send)"
POLICY=$(cat <<EOF
{
  "Version": "2012-10-17",
  "Statement": [{
    "Effect": "Allow",
    "Principal": {"Service": "sns.amazonaws.com"},
    "Action": "sqs:SendMessage",
    "Resource": "$QUEUE_ARN",
    "Condition": {"ArnEquals": {"aws:SourceArn": "$TOPIC_ARN"}}
  }]
}
EOF
)
POLICY_JSON=$(printf '%s' "$POLICY" | jq -Rs '{Policy: .}' | jq -c .)
run_probe "set-queue-attributes(Policy)" aws_em sqs set-queue-attributes \
  --queue-url "$QUEUE_URL" \
  --attributes "$POLICY_JSON"

echo
echo "SUBSCRIBE"
SUB_ARN=$(aws_em sns subscribe --topic-arn "$TOPIC_ARN" --protocol sqs \
  --notification-endpoint "$QUEUE_ARN" --query 'SubscriptionArn' --output text)
echo "  SubscriptionArn: $SUB_ARN"

echo
echo "PUBLISH"
run_probe "publish" aws_em sns publish --topic-arn "$TOPIC_ARN" \
  --message "with policy at $(date +%s)"

sleep 3
echo
echo "RECEIVE from queue"
RECV=$(aws_em sqs receive-message --queue-url "$QUEUE_URL" \
  --max-number-of-messages 1 --wait-time-seconds 0 2>&1)
echo "  $RECV"
if echo "$RECV" | grep -q '"Body"'; then
  echo "  PASS  SNS→SQS delivery WITH queue policy"
else
  echo "  FAIL  still no delivery even with queue policy"
fi

echo
echo "CLEANUP"
aws_em sns unsubscribe --subscription-arn "$SUB_ARN" >/dev/null 2>&1 || true
aws_em sqs delete-queue --queue-url "$QUEUE_URL" >/dev/null 2>&1 || true
aws_em sns delete-topic --topic-arn "$TOPIC_ARN" >/dev/null 2>&1 || true
echo "  cleaned up"
echo
echo "=== done ==="
