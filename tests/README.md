# Testing Strategy

This folder documents the recommended validation stages for the infrastructure code.

1. Run `cfn-lint infrastructure/templates/*.yaml` for static template validation.
2. Run `./scripts/validate.sh dev` to call AWS CloudFormation `ValidateTemplate`.
3. Deploy to `dev` before staging or production.
4. Review CloudFormation change sets for production.
5. Use CloudWatch alarms and stack events as deployment health gates.
