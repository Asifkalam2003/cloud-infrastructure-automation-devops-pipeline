# Troubleshooting Guide

| Symptom | Likely cause | Resolution |
| --- | --- | --- |
| `AmiId is still the placeholder value` | Parameter file was not updated. | Find an Amazon Linux 2023 AMI for your region and update `AmiId`. |
| `NoSuchBucket` during artifact upload | S3 stack failed or bucket name mismatch. | Check `cloud-infra-automation-<env>-s3` events and account/region values. |
| EC2 stack times out | Bootstrap failed before `cfn-signal`. | Inspect `/var/log/cloud-init-output.log` through EC2 console or SSM. |
| SNS alerts not received | Email subscription not confirmed. | Open the SNS confirmation email and confirm subscription. |
| SSH blocked | `AllowedSshCidr` excludes client IP. | Prefer SSM Session Manager, or update the CIDR and redeploy network stack. |
| GitHub Actions cannot assume role | OIDC trust policy mismatch. | Check repo owner/name, branch constraints, and `AWS_DEPLOY_ROLE_ARN`. |
| CloudWatch logs missing | Agent not installed or role lacks policy. | Verify `CloudWatchAgentServerPolicy` and agent status on EC2. |
| Stack delete fails for S3 | Bucket contains objects/versions. | Archive evidence, then empty object versions before deletion. |

## Stack Validation Process

1. Run local linting with `cfn-lint`.
2. Run `./scripts/validate.sh dev`.
3. Review parameters for placeholder values.
4. Deploy to dev.
5. Inspect CloudFormation stack events and outputs.
6. Verify EC2 public DNS, CloudWatch logs, and alarms.
7. Promote the same commit to staging and production.
