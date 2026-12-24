# Emulator vs Real AWS — Differences Register

Only differences actually observed during probes are recorded here.

## S3

- No differences observed in the eight probed operations (create/list/head bucket,
  put/list/get/delete object, delete bucket). All returned the same response shape
  as real AWS.
- Not yet probed: versioning, lifecycle, bucket policies, multipart upload,
  presigned URLs, tagging. These may differ — probe before relying on them.

## DynamoDB

- **Table activation timing.** Real DynamoDB takes seconds to minutes to move a newly
  created table from `CREATING` to `ACTIVE`; scripts must use `aws dynamodb wait table-exists`
  before calling `put-item`. The emulator transitioned to `ACTIVE` almost immediately.
  Probes that do create-table then put-item without a waiter will succeed on the emulator
  but may fail on real AWS.
- **Account id in ARNs.** `TableArn` shows the emulator's synthetic account
  `000000000000`. Real AWS shows your actual 12-digit account id.
- **WarmThroughput.** The emulator fills `WarmThroughput` with defaults
  (`ReadUnitsPerSecond: 12000`, `WriteUnitsPerSecond: 4000`). This field is
  returned by real AWS too, but the values depend on the table's mode and history.
- Not yet probed: GSIs, LSIs, transactions, streams, TTL, conditional writes. Probe before relying on them.



## SQS

- **QueueUrl host.** Emulator returns `https://127.0.0.1:9297/<account>/<queue-name>`;
  real AWS returns `https://sqs.<region>.amazonaws.com/<account>/<queue-name>`.
  Code that hardcodes the real AWS host or extracts the region from the URL will not work
  unchanged against the emulator.
- **Long-poll timing.** `receive-message --wait-time-seconds 0` returned the message
  immediately. On real SQS, message visibility after `send-message` can lag by ms–seconds
  (eventual consistency); scripts should not assume immediate delivery.
- **Account id.** ARNs / URLs contain the synthetic account `000000000000`.
- Not yet probed: FIFO queues, visibility timeout, dead-letter queues, message attributes,
  batch operations (send-message-batch / receive-message with >1), purge-queue, tags.
  Probe before relying on them.



## SNS

- **Queue policy is required for SNS→SQS delivery.** The emulator enforces the same
  requirement as real AWS: without a queue policy granting `sqs:SendMessage` to
  `sns.amazonaws.com` with `aws:SourceArn` matching the topic, publish succeeds
  but no message is delivered to the queue. This is not a difference — it matches
  real AWS behaviour. It does mean Project 07 will need a queue policy defined.
- **Delivery message format.** Subscribers receive the SNS JSON envelope
  (`Type: Notification`, `Message`, `TopicArn`, `Signature`, ...), not the raw message
  body — matching real AWS default (without raw message delivery enabled).
- **`SigningCertURL` and `UnsubscribeURL` point at the emulator host**
  (`https://127.0.0.1:9297/...`) rather than `sns.<region>.amazonaws.com`.
  Subscribers that validate those URLs against real AWS domains will reject
  the emulator's messages.
- Not yet probed: FIFO topics, message filtering, raw message delivery,
  HTTP/HTTPS/email/lambda subscribers, message attributes.
