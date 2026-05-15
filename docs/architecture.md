# System Architecture

## Overview

This project provisions an AWS-hosted web workload through modular CloudFormation stacks and deploys it through GitHub Actions or local Bash automation. The architecture separates infrastructure concerns into IAM, storage, networking, compute, and observability modules so teams can review and evolve each layer independently.

## Architecture Diagram

```mermaid
flowchart LR
  Dev["Developer"] --> GitHub["GitHub Repository"]
  GitHub --> Actions["GitHub Actions CI/CD"]
  Actions --> Validate["cfn-lint and CloudFormation validation"]
  Actions --> S3["S3 Artifact Bucket"]
  Actions --> CFN["CloudFormation Deployments"]
  CFN --> IAM["IAM Role and Instance Profile"]
  CFN --> VPC["VPC, Subnets, Routes, Security Group"]
  CFN --> EC2["EC2 Web Instance"]
  EC2 --> CWAgent["CloudWatch Agent"]
  CWAgent --> Logs["CloudWatch Logs"]
  EC2 --> Metrics["CloudWatch Metrics"]
  Metrics --> Alarms["CloudWatch Alarms"]
  Logs --> Dashboard["CloudWatch Dashboard"]
  Alarms --> SNS["SNS Alert Topic"]
```

## AWS Service Usage

| Service | Usage | Enterprise value |
| --- | --- | --- |
| CloudFormation | Defines repeatable infrastructure stacks. | Enables version-controlled provisioning, change review, rollback, and drift detection. |
| EC2 | Hosts the sample web application with bootstrap automation. | Demonstrates compute provisioning, user data, instance profiles, and operational monitoring. |
| S3 | Stores versioned deployment artifacts and centralized access logs. | Provides durable artifact delivery, encryption, retention, and auditability. |
| IAM | Grants EC2 the minimum access needed for artifacts, SSM, and CloudWatch. | Reduces credential exposure and supports least-privilege access. |
| CloudWatch | Captures logs, metrics, dashboards, and alarms. | Provides health visibility, alerting, and deployment troubleshooting. |
| SNS | Sends alarm notifications. | Decouples monitoring signals from email, Slack, PagerDuty, or other responders. |
| GitHub Actions | Automates validation, packaging, and deployment. | Creates a repeatable delivery workflow with OIDC-based AWS access. |

## Infrastructure Components

| Component | Template | Purpose | Key design decision |
| --- | --- | --- | --- |
| Artifact bucket | `s3.yaml` | Stores packaged app releases. | Versioning and encryption enabled; public access blocked. |
| Log bucket | `s3.yaml` | Archives S3 access logs. | Retained on stack deletion for audit preservation. |
| IAM role | `iam.yaml` | Lets EC2 read artifacts and publish telemetry. | Uses managed SSM and CloudWatch policies plus scoped S3 read policy. |
| VPC | `network.yaml` | Isolates application networking. | DNS support enabled; subnet CIDRs parameterized. |
| Public subnets | `network.yaml` | Hosts sample EC2 instance. | Two AZs included to support future ALB or Auto Scaling expansion. |
| Security group | `network.yaml` | Controls ingress and egress. | SSH is parameterized and should be restricted to VPN/bastion CIDRs. |
| EC2 instance | `ec2.yaml` | Runs Nginx-hosted sample application. | Uses `cfn-init` and `cfn-signal` for reliable bootstrapping. |
| Log group | `ec2.yaml` | Captures application and bootstrap logs. | Retention configured to control cost. |
| Alarms | `monitoring.yaml` | Detect high CPU and failed health checks. | Uses SNS actions and conservative missing-data handling. |
| Dashboard | `monitoring.yaml` | Centralizes runtime visibility. | Includes metrics and recent logs query widget. |

## Architecture Workflow Table

| Step | Actor | Action | Output |
| --- | --- | --- | --- |
| 1 | Developer | Pushes code or manually dispatches workflow. | GitHub Actions run starts. |
| 2 | CI pipeline | Lints and validates templates. | Invalid IaC fails before deployment. |
| 3 | CI pipeline | Packages `app/src` as a tarball. | Versioned app artifact. |
| 4 | CloudFormation | Deploys S3, IAM, network, EC2, and monitoring stacks. | AWS infrastructure resources. |
| 5 | EC2 bootstrap | Installs Nginx and CloudWatch Agent, pulls artifact. | Running web application. |
| 6 | CloudWatch | Collects metrics and logs. | Dashboard, alarms, and searchable logs. |
| 7 | Operator | Reviews outputs and alarms. | Production readiness evidence. |

## Scalability Strategy

The current project uses one EC2 instance to keep cost low and implementation deployable for a portfolio account. In production, evolve the compute layer into an Auto Scaling Group behind an Application Load Balancer, split private app subnets from public ingress subnets, and use launch templates with rolling updates. S3 artifact versioning already supports release pinning. CloudFormation exports make it straightforward to add RDS, ElastiCache, ALB, or private VPC endpoints later.

## Disaster Recovery

Use S3 versioning and lifecycle policies for artifact recovery, retain log buckets for audit evidence, deploy stacks to a secondary region with separate parameter files, and keep AMI IDs region-specific. For critical workloads, publish artifacts to replicated buckets, use Route 53 failover, and keep CloudFormation templates tested in both primary and recovery regions.
