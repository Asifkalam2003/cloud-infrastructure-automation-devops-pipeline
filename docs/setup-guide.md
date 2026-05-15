# Setup Guide

## Prerequisites

Install:

- AWS CLI v2
- `jq`
- `tar`
- Optional: `cfn-lint`

Configure an AWS identity with permissions to create CloudFormation stacks, EC2, S3, IAM, CloudWatch, Logs, and SNS resources.

## Environment Configuration

Edit one of:

- `infrastructure/parameters/dev.json`
- `infrastructure/parameters/staging.json`
- `infrastructure/parameters/prod.json`

Important values:

| Key | Description |
| --- | --- |
| `AmiId` | Amazon Linux 2023 AMI ID in the target region. Replace the placeholder before deploy. |
| `AwsRegion` | AWS region used by scripts. |
| `AllowedSshCidr` | Trusted CIDR for emergency SSH access. Prefer SSM Session Manager. |
| `AlertEmail` | Optional email address for CloudWatch alarms. Confirm the SNS subscription email. |
| `InstanceType` | EC2 size. Use `t3.micro` for low-cost dev. |

## Local Deployment

```bash
./scripts/validate.sh dev
./scripts/deploy.sh dev
```

Rollback non-S3 stacks:

```bash
./scripts/rollback.sh dev
```

The S3 stack is retained intentionally because it contains versioned artifacts and logs. Empty and delete the buckets manually only when retention requirements allow it.

## GitHub Actions Deployment

Create repository secrets:

| Secret | Purpose |
| --- | --- |
| `AWS_DEPLOY_ROLE_ARN` | IAM role assumed by GitHub Actions through OIDC. |
| `AWS_REGION` | Default deployment region. |

Recommended GitHub OIDC role trust policy:

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Principal": {
        "Federated": "arn:aws:iam::<account-id>:oidc-provider/token.actions.githubusercontent.com"
      },
      "Action": "sts:AssumeRoleWithWebIdentity",
      "Condition": {
        "StringEquals": {
          "token.actions.githubusercontent.com:aud": "sts.amazonaws.com"
        },
        "StringLike": {
          "token.actions.githubusercontent.com:sub": "repo:<owner>/<repo>:*"
        }
      }
    }
  ]
}
```

## Real-World Deployment Scenarios

| Scenario | Recommended approach |
| --- | --- |
| Development sandbox | Deploy `dev` with `t3.micro`, broad HTTP, restricted SSH, and low log retention. |
| Staging | Deploy `staging` from protected branches; mirror production CIDRs and alert routing. |
| Production | Require manual approval, review change sets, restrict SSH to private networks, and use an ALB plus ASG enhancement. |
| Incident rollback | Run `rollback.sh` for non-stateful stacks or redeploy the previous artifact version from S3. |
| Regional recovery | Use region-specific parameters and replicated artifacts. |
