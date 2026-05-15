# Security Configuration

## IAM Permission Matrix

| Principal | Permissions | Scope | Rationale |
| --- | --- | --- | --- |
| EC2 instance role | `s3:GetObject`, `s3:GetObjectVersion` | `artifacts/*` in artifact bucket | Fetch app releases only. |
| EC2 instance role | `s3:ListBucket` | Artifact bucket with prefix condition | Locate artifact prefix without broad bucket access. |
| EC2 instance role | `CloudWatchAgentServerPolicy` | AWS managed | Publish metrics and logs. |
| EC2 instance role | `AmazonSSMManagedInstanceCore` | AWS managed | Enable Session Manager access without SSH keys. |
| GitHub OIDC role | CloudFormation, S3 artifact upload, IAM pass role | Deployment account | CI/CD provisioning with no static keys. |
| Operator | CloudFormation read, CloudWatch read | Environment stacks | Troubleshoot deployments and runtime issues. |

## Security Best Practices Table

| Area | Practice | Implemented |
| --- | --- | --- |
| S3 access | Block all public access. | Yes |
| S3 encryption | Enable server-side encryption. | Yes |
| Artifact integrity | Keep versioned artifacts. | Yes |
| IAM | Use instance profiles, not static keys. | Yes |
| EC2 access | Prefer SSM Session Manager. | Yes |
| Network | Restrict SSH to trusted CIDR. | Parameterized |
| Monitoring | Alert on high CPU and instance failures. | Yes |
| Logs | Retain CloudWatch logs with defined retention. | Yes |
| CI/CD secrets | Use GitHub OIDC instead of AWS keys. | Documented |
| Deletion safety | Retain buckets with audit data. | Yes |

## Hardening Checklist

- Replace public HTTP ingress with an Application Load Balancer and TLS.
- Move EC2 into private subnets and use NAT or VPC endpoints for egress.
- Remove SSH entirely after validating Session Manager access.
- Add AWS Config rules for S3 public access, encrypted volumes, and restricted security groups.
- Enable GuardDuty, Security Hub, and CloudTrail organization trails.
- Use customer-managed KMS keys for regulated environments.
- Add change-set review before production deploys.
- Enable CloudFormation drift detection after emergency fixes.
