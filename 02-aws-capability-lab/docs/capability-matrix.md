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


## DynamoDB

| Operation | Emulator | Evidence | Notes |
|---|---|---|---|
| create-table | ✅ | dynamodb-probe-20261224-234752 | TableStatus=CREATING immediately; becomes ACTIVE; WarmThroughput defaults (12000/4000) |
| describe-table | ✅ | dynamodb-probe-20261224-234752 | |
| put-item | ✅ | dynamodb-probe-20261224-234752 | |
| get-item | ✅ | dynamodb-probe-20261224-234752 | |
| update-item | ✅ | dynamodb-probe-20261224-234752 | expression placeholders (#c, :v) work; ALL_NEW returns updated item |
| scan | ✅ | dynamodb-probe-20261224-234752 | |
| delete-item | ✅ | dynamodb-probe-20261224-234752 | |
| delete-table | ✅ | dynamodb-probe-20261224-234752 | TableStatus=DELETING |


## SQS

| Operation | Emulator | Evidence | Notes |
|---|---|---|---|
| create-queue | ✅ | sqs-probe-20261224-235555 | returns QueueUrl on emulator host |
| get-queue-url | ✅ | sqs-probe-20261224-235555 | |
| get-queue-attributes | ✅ | sqs-probe-20261224-235555 | ApproximateNumberOfMessages reported |
| send-message | ✅ | sqs-probe-20261224-235555 | MD5OfMessageBody returned |
| receive-message | ✅ | sqs-probe-20261224-235555 | immediate delivery, no long-poll wait |
| delete-message | ✅ | sqs-probe-20261224-235555 | receipt handle from receive works |
| delete-queue | ✅ | sqs-probe-20261224-235555 | |



## SNS

| Operation | Emulator | Evidence | Notes |
|---|---|---|---|
| create-topic | ✅ | sns-probe-20261224-235713 | returns TopicArn |
| list-topics | ✅ | sns-probe-20261224-235713 | |
| get-topic-attributes | ✅ | sns-probe-20261224-235713 | |
| subscribe (sqs) | ✅ | sns-probe-20261224-235713 | returns real SubscriptionArn (not PendingConfirmation) |
| list-subscriptions-by-topic | ✅ | sns-probe-20261224-235713 | |
| publish | ✅ | sns-probe-20261224-235713 | |
| unsubscribe | ✅ | sns-probe-20261224-235713 | |
| delete-topic | ✅ | sns-probe-20261224-235713 | |
| subscribe + publish → SQS delivery (no policy) | ❌ | sns-probe-20261224-235713 | message not delivered — policy required |
| subscribe + publish → SQS delivery (with queue policy) | ✅ | sns-policy-probe-20261224-235945 | message arrives as SNS JSON envelope |


## IAM

| Operation | Emulator | Evidence | Notes |
|---|---|---|---|
| create-user | ✅ | iam-probe-20261225-001245 | returns UserId/Arn |
| get-user | ✅ | iam-probe-20261225-001245 | |
| list-users | ✅ | iam-probe-20261225-001245 | |
| create-role | ✅ | iam-probe-20261225-001245 | trust policy document accepted |
| get-role | ✅ | iam-probe-20261225-001245 | |
| attach-role-policy | ✅ | iam-probe-20261225-001245 | AWS-managed ARNs available in the emulator catalog |
| list-attached-role-policies | ✅ | iam-probe-20261225-001245 | |
| detach-role-policy | ✅ | iam-probe-20261225-001245 | |
| delete-role | ✅ | iam-probe-20261225-001245 | succeeded after detach |
| delete-user | ✅ | iam-probe-20261225-001245 | |

## STS

| Operation | Emulator | Evidence | Notes |
|---|---|---|---|
| get-caller-identity | ✅ | sts-probe-20261225-001645 | Account=000000000000, Arn=.../user/emulator |
| assume-role | ✅ | sts-probe-20261225-001645 | returns temporary credentials with expiry |

## ECR

| Operation | Emulator | Evidence | Notes |
|---|---|---|---|
| create-repository | ✅ | ecr-probe-20261225-002408 | repositoryUri on emulator host:port |
| describe-repositories | ✅ | ecr-probe-20261225-002408 | |
| get-login-password | ✅ | ecr-probe-20261225-002408 | token returned (712 chars) |
| list-images | ✅ | ecr-probe-20261225-002408 | empty list for new repo |
| delete-repository | ✅ | ecr-probe-20261225-002408 | `--force` accepted |
