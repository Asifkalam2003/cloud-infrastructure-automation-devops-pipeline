# Cloud Infrastructure Automation - DevOps & CI/CD Pipeline 2023

## 1. Project Overview

This repository is a production-style AWS infrastructure automation project built for a DevOps portfolio. It provisions cloud infrastructure with modular CloudFormation, packages and deploys a sample web application, configures CloudWatch monitoring, and automates delivery through GitHub Actions and Bash scripts.

The project demonstrates enterprise practices: Infrastructure as Code, repeatable environments, secure IAM roles, centralized logging, automated validation, deployment artifacts, rollback support, and operational documentation.

## 2. System Architecture

```mermaid
flowchart TD
  A["Developer commit"] --> B["GitHub Actions"]
  B --> C["CloudFormation validation"]
  B --> D["Package sample app"]
  D --> E["S3 artifact bucket"]
  C --> F["Deploy modular stacks"]
  F --> G["IAM role and instance profile"]
  F --> H["VPC, subnets, routes, security group"]
  F --> I["EC2 web host"]
  I --> J["Nginx sample app"]
  I --> K["CloudWatch Agent"]
  K --> L["CloudWatch Logs and Metrics"]
  L --> M["Alarms, SNS, Dashboard"]
```

See [docs/architecture.md](/Users/asifkalam/Documents/CD%20Pipeline/docs/architecture.md) for the detailed architecture explanation.

## 3. Folder Structure

```text
.
├── .github/workflows/deploy.yml
├── app/src/index.html
├── app/src/styles.css
├── docs/
│   ├── architecture.md
│   ├── ci-cd-flow.md
│   ├── security.md
│   ├── setup-guide.md
│   └── troubleshooting.md
├── infrastructure/
│   ├── outputs/
│   ├── parameters/
│   │   ├── dev.json
│   │   ├── prod.json
│   │   └── staging.json
│   └── templates/
│       ├── ec2.yaml
│       ├── iam.yaml
│       ├── monitoring.yaml
│       ├── network.yaml
│       └── s3.yaml
├── monitoring/
│   ├── alarms.json
│   └── cloudwatch-dashboard.json
├── scripts/
│   ├── deploy.sh
│   ├── lib.sh
│   ├── monitoring.sh
│   ├── package-app.sh
│   ├── rollback.sh
│   └── validate.sh
├── tests/README.md
├── LICENSE
└── README.md
```

## 4. Infrastructure Components Table

| Layer | File | AWS services | Responsibility |
| --- | --- | --- | --- |
| IAM | `infrastructure/templates/iam.yaml` | IAM, SSM, CloudWatch policy | Secure EC2 permissions through an instance profile. |
| Storage | `infrastructure/templates/s3.yaml` | S3 | Versioned artifacts, encrypted storage, access log archive. |
| Network | `infrastructure/templates/network.yaml` | VPC, Subnets, IGW, Routes, Security Groups | Isolated network foundation. |
| Compute | `infrastructure/templates/ec2.yaml` | EC2, CloudWatch Logs | App host bootstrap, Nginx, log shipping. |
| Monitoring | `infrastructure/templates/monitoring.yaml` | CloudWatch, SNS | Dashboard, alarms, alert topic. |
| CI/CD | `.github/workflows/deploy.yml` | GitHub Actions, AWS OIDC | Validate, package, and deploy. |
| Automation | `scripts/*.sh` | AWS CLI | Local deploy, validation, rollback, and monitoring helpers. |

## 5. Full Source Code

The full source code is generated in this workspace. Key entry points:

- [CloudFormation templates](/Users/asifkalam/Documents/CD%20Pipeline/infrastructure/templates)
- [Deployment scripts](/Users/asifkalam/Documents/CD%20Pipeline/scripts)
- [GitHub Actions workflow](/Users/asifkalam/Documents/CD%20Pipeline/.github/workflows/deploy.yml)
- [Sample app](/Users/asifkalam/Documents/CD%20Pipeline/app/src/index.html)
- [Monitoring assets](/Users/asifkalam/Documents/CD%20Pipeline/monitoring)

## 6. Deployment Steps

Prerequisites: AWS CLI v2, `jq`, `tar`, and an AWS identity with permissions for CloudFormation, EC2, S3, IAM, CloudWatch, Logs, and SNS.

1. Update the AMI ID in `infrastructure/parameters/dev.json`.
2. Restrict `AllowedSshCidr` to your VPN, office, or bastion CIDR.
3. Validate templates.

```bash
./scripts/validate.sh dev
```

4. Deploy all stacks.

```bash
./scripts/deploy.sh dev
```

5. Review generated stack outputs.

```bash
ls infrastructure/outputs
```

Rollback non-stateful stacks:

```bash
./scripts/rollback.sh dev
```

## 7. CI/CD Workflow

| Stage | Action | Output |
| --- | --- | --- |
| Validate | Runs `cfn-lint` and CloudFormation validation. | IaC quality gate. |
| Package | Archives `app/src` into `sample-app.tar.gz`. | Deployable artifact. |
| Deploy | Assumes AWS role through OIDC and runs `deploy.sh`. | Updated AWS stacks. |
| Publish | Uploads stack outputs. | Auditable deployment evidence. |

Pipeline secrets:

| Secret | Usage |
| --- | --- |
| `AWS_DEPLOY_ROLE_ARN` | GitHub Actions role for AWS deployment. |
| `AWS_REGION` | Default AWS region. |

Detailed flow: [docs/ci-cd-flow.md](/Users/asifkalam/Documents/CD%20Pipeline/docs/ci-cd-flow.md).

## 8. Monitoring & Logging

| Metric or log | Source | Alert or usage |
| --- | --- | --- |
| `CPUUtilization` | EC2 | Alarm when average CPU exceeds 80 percent for 10 minutes. |
| `StatusCheckFailed` | EC2 | Alarm when instance health checks fail. |
| `/var/log/cloud-init-output.log` | EC2 bootstrap | Troubleshoot provisioning and app artifact download. |
| `/var/log/nginx/access.log` | Nginx | Review application traffic. |
| `/var/log/nginx/error.log` | Nginx | Diagnose runtime errors. |
| CloudWatch dashboard | CloudWatch | Central operations view for logs and metrics. |

## 9. Security Configuration

| Control | Implementation |
| --- | --- |
| Least privilege | EC2 can only read `artifacts/*` from the artifact bucket. |
| No static app credentials | EC2 uses an IAM instance profile. |
| CI/CD identity | GitHub Actions uses OIDC role assumption. |
| Encrypted storage | S3 server-side encryption is enabled. |
| Public access prevention | S3 public access is blocked. |
| SSH reduction | SSM Session Manager policy included; SSH CIDR is parameterized. |
| Audit retention | Buckets use `Retain` policies and lifecycle rules. |

Full hardening checklist: [docs/security.md](/Users/asifkalam/Documents/CD%20Pipeline/docs/security.md).

## 10. Testing Strategy

| Test | Command or method | Purpose |
| --- | --- | --- |
| Static template lint | `cfn-lint infrastructure/templates/*.yaml` | Catch CloudFormation schema and style issues. |
| AWS template validation | `./scripts/validate.sh dev` | Validate templates against AWS. |
| Dev deployment | `./scripts/deploy.sh dev` | Prove end-to-end provisioning. |
| CloudFormation events | AWS Console or CLI | Confirm resources created and bootstrap completed. |
| Runtime smoke test | Open EC2 public DNS | Verify Nginx sample app is served. |
| Monitoring check | CloudWatch dashboard and logs | Confirm logs and metrics arrive. |
| Rollback test | `./scripts/rollback.sh dev` | Validate teardown order and retained storage behavior. |

## 11. Troubleshooting Guide

| Problem | Fix |
| --- | --- |
| Placeholder AMI error | Replace `ami-00000000000000000` in the selected parameter file. |
| EC2 stack timeout | Inspect CloudFormation events and `/var/log/cloud-init-output.log`. |
| No CloudWatch logs | Confirm CloudWatch Agent status and EC2 role attachment. |
| GitHub OIDC failure | Verify trust policy subject matches repository owner/name. |
| Alarm email missing | Confirm the SNS subscription email. |
| S3 delete blocked | Empty all object versions only after retention approval. |

More details: [docs/troubleshooting.md](/Users/asifkalam/Documents/CD%20Pipeline/docs/troubleshooting.md).

## 12. Resume Explanation

Resume bullet examples:

- Built a modular AWS Infrastructure as Code platform using CloudFormation to provision VPC, EC2, IAM, S3, CloudWatch, and SNS resources across multiple environments.
- Automated CI/CD with GitHub Actions, AWS OIDC authentication, CloudFormation validation, app artifact packaging, stack deployment, and output publishing.
- Implemented production-focused monitoring with CloudWatch dashboards, log groups, CPU alarms, instance status alarms, SNS notifications, and bootstrap log collection.
- Designed secure IAM access with least-privilege EC2 artifact retrieval, SSM Session Manager support, S3 encryption, public access blocking, and retained audit logs.
- Added Bash automation for validation, deployment, rollback, and dashboard publishing to support repeatable DevOps operations.

Interview-ready summary:

> I created a modular AWS infrastructure automation platform where CloudFormation manages separate IAM, S3, network, EC2, and monitoring stacks. GitHub Actions validates templates, packages the application, assumes an AWS role through OIDC, uploads artifacts to S3, and deploys the stacks in dependency order. EC2 bootstraps Nginx, pulls the artifact, runs the app, and sends logs and metrics to CloudWatch. The design includes rollback handling, centralized logs, secure IAM, and environment-specific parameters for dev, staging, and production.

## 13. Interview Questions & Answers

| Question | Strong answer |
| --- | --- |
| Why split CloudFormation into modules? | It reduces blast radius, improves reviewability, enables reuse, and lets teams update IAM, networking, compute, and monitoring independently. |
| How is rollback handled? | CloudFormation automatically rolls back failed stack updates. The repo also includes `rollback.sh` to delete dependent stacks in reverse order while retaining S3 logs and artifacts. |
| Why use GitHub OIDC? | It avoids long-lived AWS keys in CI/CD and allows AWS IAM trust policies to constrain which repositories and branches can deploy. |
| How did you secure EC2 access? | EC2 uses an instance profile, SSM managed policy, restricted SSH CIDR, and scoped S3 artifact read permissions. |
| How are logs centralized? | CloudWatch Agent ships cloud-init and Nginx logs to a project log group with retention configured. |
| What would you improve for production? | Add ALB, Auto Scaling Group, private subnets, TLS, KMS keys, VPC endpoints, AWS Config, CloudTrail, GuardDuty, and change-set approvals. |
| How do you control costs? | Use small instances for dev, S3 lifecycle transitions, CloudWatch retention, environment-specific sizing, and deletion of unused non-stateful stacks. |
| How do you validate templates? | Use `cfn-lint`, AWS `validate-template`, dev deployment, CloudFormation event review, and runtime smoke checks. |

## 14. Future Improvements

| Improvement | Value |
| --- | --- |
| Application Load Balancer | Enables TLS, health checks, and blue-green style traffic shifting. |
| Auto Scaling Group | Adds self-healing and horizontal scaling. |
| Private subnets | Reduces public exposure of compute resources. |
| Launch templates | Improves versioned compute configuration. |
| Change sets | Adds human review before production changes. |
| AWS Config and Security Hub | Adds compliance and security posture management. |
| CloudTrail organization trail | Strengthens auditability. |
| KMS customer-managed keys | Improves encryption governance. |
| Multi-region artifact replication | Improves disaster recovery. |
| Terraform comparison module | Demonstrates multi-IaC familiarity for interviews. |

## Deployment Stages Table

| Stage | Environment | Approval | Notes |
| --- | --- | --- | --- |
| Dev | `dev` | No manual approval | Fast validation and low cost. |
| Staging | `staging` | Optional approval | Mirrors production settings. |
| Production | `prod` | Required approval | Use protected GitHub Environment and reviewed change sets. |

## Cost Optimization Techniques

- Use `t3.micro` or `t4g.micro` in development when AMIs and architecture support it.
- Keep CloudWatch log retention bounded.
- Transition older S3 versions to cheaper storage classes.
- Tear down non-stateful dev stacks after demonstrations.
- Add Auto Scaling schedules for predictable business-hour workloads.
- Use VPC endpoints in production when NAT Gateway data processing cost becomes material.
