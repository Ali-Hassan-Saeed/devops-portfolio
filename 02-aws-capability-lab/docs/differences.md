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
