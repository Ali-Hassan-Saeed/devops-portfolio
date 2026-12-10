# devops-portfolio

A hands-on DevOps engineering portfolio: building, deploying, operating, and
demonstrating a production-style microservices platform across local
infrastructure and AWS.

## Roadmap

| # | Project | Status |
|---|---------|--------|
| 01 | Containerized Spring Boot Microservices Foundation | in progress |
| 02 | AWS API Capability Lab | planned |
| 03 | Terraform Infrastructure as Code for AWS | planned |
| 04 | Kubernetes Engineering on a kubeadm Cluster | planned |
| 04b | Provision Amazon EKS with Terraform | planned |
| 05 | Continuous Integration Pipeline | planned |
| 06 | Continuous Delivery with Helm | planned |
| 07 | Event-Driven Microservices | planned |
| 08 | Observability and Reliability Engineering | planned |
| 09 | GitOps with Argo CD | planned |
| 10 | Capstone: Production-Style Multi-Cluster Platform | planned |

## Layout

One directory per project under this repository root. Each project directory
contains its own README with purpose, architecture, prerequisites, setup,
execution, validation, and cleanup instructions.

## Conventions

- Region: `us-east-2` (real AWS), `us-east-1` (emulator)
- Resource name prefix: `ms-test-`
- Local build environment: WSL 2 (Ubuntu) + Docker Desktop
