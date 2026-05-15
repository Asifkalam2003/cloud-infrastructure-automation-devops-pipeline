# CI/CD Flow

## Pipeline Steps

| Stage | Trigger | Action | Quality gate |
| --- | --- | --- | --- |
| Checkout | Push, PR, manual dispatch | Pull repository source. | Repository must be accessible. |
| Validate | All events | Install tooling, run `cfn-lint`, optionally AWS template validation. | Fails on invalid CloudFormation. |
| Package | After validation | Archive `app/src` as `sample-app.tar.gz`. | Artifact upload must succeed. |
| Deploy | Push/manual only | Assume AWS role with OIDC and run `scripts/deploy.sh`. | CloudFormation deployment must complete. |
| Publish outputs | Always after deploy | Upload generated stack outputs. | Enables audit and troubleshooting. |

## Step-by-Step Explanation

1. The workflow starts when code reaches `main`, a pull request targets `main`, or an operator runs `workflow_dispatch`.
2. The validation job runs static checks first so syntax errors and unsafe patterns are caught before touching AWS.
3. Pull requests stop after validation and packaging, which keeps preview checks safe.
4. Non-PR deployments use GitHub OIDC to assume an AWS role without long-lived AWS keys.
5. The deploy script creates or updates stacks in dependency order: S3, IAM, network, EC2, monitoring.
6. CloudFormation handles update rollback automatically if a stack update fails.
7. Stack outputs are saved as build artifacts to support audit and post-deployment checks.

## Rollback Strategy

| Failure type | Recovery action |
| --- | --- |
| Template validation failure | Fix the template locally and rerun validation. |
| Failed stack update | Let CloudFormation rollback complete, inspect events, then redeploy. |
| Bad application artifact | Upload the previous S3 object version or rerun pipeline from a known-good commit. |
| Broken monitoring stack | Redeploy only `monitoring.yaml` after correcting alarm or dashboard config. |
| Full teardown | Run `scripts/rollback.sh <env>`; retain S3 for logs/artifacts. |

## Jenkins Alternative

The same scripts work from Jenkins. A Jenkinsfile would use stages for checkout, lint, package, assume AWS credentials through a configured credential provider, run `./scripts/deploy.sh dev`, and archive `infrastructure/outputs`.
