#!/usr/bin/env bash
set -uo pipefail
source "$(dirname "$0")/_common.sh"
require_emulator

TOPIC="$(name sns)"
QUEUE="$(name sns-sub)"

echo "=== SNS capability probe ==="
echo "topic: $TOPIC"
echo "sub queue: $QUEUE"
echo

echo "CREATE topic"
TOPIC_ARN=$(aws_em sns create-topic --name "$TOPIC" --query 'TopicArn' --output text 2>&1)
if [ $? -eq 0 ]; then
  echo "  PASS  create-topic"
  echo "        $TOPIC_ARN"
else
  echo "  FAIL  create-topic"
  echo "        $TOPIC_ARN"
  exit 1
fi

echo
echo "LIST topics"
run_probe "list-topics" aws_em sns list-topics --query "Topics[?contains(TopicArn,'$TOPIC')].TopicArn" --output text

echo
echo "GET topic attributes"
run_probe "get-topic-attributes" aws_em sns get-topic-attributes --topic-arn "$TOPIC_ARN" \
  --query "Attributes.{DisplayName:DisplayName,TopicArn:TopicArn}"

echo
echo "CREATE SQS queue for subscription"
QUEUE_URL=$(aws_em sqs create-queue --queue-name "$QUEUE" --query 'QueueUrl' --output text 2>&1)
QUEUE_ARN=$(aws_em sqs get-queue-attributes --queue-url "$QUEUE_URL" --attribute-names QueueArn --query 'Attributes.QueueArn' --output text 2>&1)
echo "  queue URL: $QUEUE_URL"
echo "  queue ARN: $QUEUE_ARN"

echo
echo "SUBSCRIBE queue (sqs protocol) — no explicit queue policy"
SUB_ARN=$(aws_em sns subscribe \
  --topic-arn "$TOPIC_ARN" \
  --protocol sqs \
  --notification-endpoint "$QUEUE_ARN" \
  --query 'SubscriptionArn' --output text 2>&1)
if [ $? -eq 0 ]; then
  echo "  PASS  subscribe"
  echo "        SubscriptionArn: $SUB_ARN"
else
  echo "  FAIL  subscribe"
  echo "        $SUB_ARN"
fi

echo
echo "LIST subscriptions by topic"
run_probe "list-subscriptions-by-topic" aws_em sns list-subscriptions-by-topic \
  --topic-arn "$TOPIC_ARN" --query 'Subscriptions[].Protocol' --output text

echo
echo "PUBLISH message"
run_probe "publish" aws_em sns publish \
  --topic-arn "$TOPIC_ARN" \
  --message "hello from SNS at $(date +%s)"

sleep 2   # allow delivery
echo
echo "RECEIVE from subscribed SQS queue"
RECV=$(aws_em sqs receive-message --queue-url "$QUEUE_URL" --max-number-of-messages 1 --wait-time-seconds 0 2>&1)
echo "  $RECV"
if echo "$RECV" | grep -q '"Body"'; then
  echo "  PASS  SNS→SQS delivery"
else
  echo "  FAIL  SNS→SQS delivery (no message arrived in queue)"
fi

echo
echo "UNSUBSCRIBE"
if [ -n "$SUB_ARN" ] && [ "$SUB_ARN" != "PendingConfirmation" ]; then
  run_probe "unsubscribe" aws_em sns unsubscribe --subscription-arn "$SUB_ARN"
else
  echo "  SKIP  unsubscribe (subscription arn: $SUB_ARN)"
fi

echo
echo "DELETE queue"
run_probe "delete-queue" aws_em sqs delete-queue --queue-url "$QUEUE_URL"

echo
echo "DELETE topic"
run_probe "delete-topic" aws_em sns delete-topic --topic-arn "$TOPIC_ARN"

echo
echo "=== done ==="
