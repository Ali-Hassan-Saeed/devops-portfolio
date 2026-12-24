# AWS Capability Matrix — Emulator

Tested against `ghcr.io/xsavikx/aws-emulator:latest` at `https://127.0.0.1:9297`, region `us-east-1`.
All operations use the `emulator` profile and `ms-test-` prefixed resource names.

Legend: ✅ supported · ⚠️ partial · ❌ not supported · — not tested

## S3

| Operation | Emulator | Evidence | Notes |
|---|---|---|---|
| create-bucket | ✅ | s3-probe-20261224-233537 | returns Location + BucketArn |
| list-buckets | ✅ | s3-probe-20261224-233537 | |
| head-bucket | ✅ | s3-probe-20261224-233537 | returns BucketRegion, AccessPointAlias |
| put-object | ✅ | s3-probe-20261224-233537 | reports ETag, ChecksumCRC64NVME, SSE=AES256 |
| list-objects-v2 | ✅ | s3-probe-20261224-233537 | |
| get-object | ✅ | s3-probe-20261224-233537 | returns metadata + checksums |
| delete-object | ✅ | s3-probe-20261224-233537 | |
| delete-bucket | ✅ | s3-probe-20261224-233537 | |
