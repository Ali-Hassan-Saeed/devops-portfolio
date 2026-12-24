# Project 02 — AWS API Capability Lab

A capability survey of the local AWS emulator (`ghcr.io/xsavikx/aws-emulator`)
for the services this roadmap relies on: S3, DynamoDB, SQS, SNS, IAM, STS, ECR.

Each probe creates an `ms-test-` prefixed resource, exercises a set of AWS API
operations, deletes the resource, and records which operations worked and any
behaviour that differs from real AWS.

## Scope decision

This project runs **only against the local emulator** — no real AWS calls are
made. Real AWS accounts are never touched from here.

The services probed are those the roadmap uses in later projects:
- S3 — Project 03 (Terraform remote state)
- DynamoDB — Project 03 (state lock)
- SQS / SNS — Project 07 (event-driven services)
- IAM / STS — Projects 03, 04b, 05 (scoped identities, IRSA)
- ECR — Project 05 (image registry)

Not probed (by design): EC2, EBS, EFS, RDS, EKS. EC2/EBS/EKS capability will be
discovered when Terraform applies in Projects 03/04b; EKS in Project 04b uses real
AWS anyway. EFS and RDS are not used by the roadmap.

The roadmap originally called for PowerShell. This project uses **bash + AWS CLI**
because bash is the shell in WSL and the AWS CLI is the same tool used in later
projects. Capability results are language-independent — they describe the emulator.

## Prerequisites

- WSL 2 (Ubuntu), AWS CLI v2 (`aws --version`), `jq`
- Emulator container running (`docker ps | grep ms-test-aws-emulator`)
- `~/.aws/config` with a `[profile emulator]` section:
  ```ini
  [profile emulator]
  region = us-east-1
  endpoint_url = https://127.0.0.1:9297
  ca_bundle = /home/ali/.aws/emulator/9297/ca.pem


~/.aws/credentials with [emulator] containing the emulator-generated access key
(from the container's /home/emulator/.aws/emulator/9297/emulator_credentials)

~/.aws/emulator/9297/ca.pem — exported from the container
(docker cp ms-test-aws-emulator:/home/emulator/.aws/emulator/9297/ca.pem ~/.aws/emulator/9297/ca.pem)

Layout
02-aws-capability-lab/
├── README.md
├── scripts/
│   ├── _common.sh        # shared helpers: emulator guard, ms-test- naming, run_probe, aws_em
│   ├── probe-s3.sh
│   ├── probe-dynamodb.sh
│   ├── probe-sqs.sh
│   ├── probe-sns.sh          # SNS without queue policy — expected to fail delivery
│   ├── probe-sns-policy.sh   # SNS→SQS with queue policy — expected to pass
│   ├── probe-iam.sh
│   ├── probe-sts.sh
│   ├── probe-ecr.sh
│   └── run-all.sh        # runs every probe, writes evidence/run-all-<ts>.txt
├── docs/
│   ├── capability-matrix.md   # per-service table: operation × emulator result
│   └── differences.md         # emulator vs real-AWS differences
└── evidence/                  # raw probe output, dated

Running
Ensure the emulator is running:
docker ps | grep ms-test-aws-emulator
# if not started:
docker run -d --name ms-test-aws-emulator -p 9297:9297 ghcr.io/xsavikx/aws-emulator:latest

Run a single probe:

cd 02-aws-capability-lab
./scripts/probe-s3.sh


Run all probes:

./scripts/run-all.sh

Every probe writes raw output to evidence/<service>-probe-<timestamp>.txt. The
capability matrix and differences register are written from those outputs.

Safety
Every AWS CLI call goes through aws_em, which forces --profile emulator.
require_emulator aborts the script if PROFILE is not emulator.

Every resource name is ms-test-<service>-<timestamp> (from the name helper).

Every probe deletes what it creates — including on failure (cleanup at the end
of each script, || true so cleanup doesn't abort the script).

No real AWS account is touched from this project.


Cleanup
docker rm -f ms-test-aws-emulator

To verify no leftover ms-test- resources remain in the emulator, run:

aws --profile emulator s3api list-buckets --query "Buckets[].Name" --output text
aws --profile emulator dynamodb list-tables --query "TableNames" --output text
aws --profile emulator sqs list-queues --query "QueueUrls" --output text
aws --profile emulator sns list-topics --query "Topics[].TopicArn" --output text

Expected: no ms-test- entries in any of them. If there are leftovers (a probe
was killed before cleanup), delete them manually or restart the emulator container.

Results
See docs/capability-matrix.md and docs/differences.md.


