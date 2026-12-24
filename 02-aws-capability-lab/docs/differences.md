# Emulator vs Real AWS — Differences Register

Only differences actually observed during probes are recorded here.

## S3

- No differences observed in the eight probed operations (create/list/head bucket,
  put/list/get/delete object, delete bucket). All returned the same response shape
  as real AWS.
- Not yet probed: versioning, lifecycle, bucket policies, multipart upload,
  presigned URLs, tagging. These may differ — probe before relying on them.
