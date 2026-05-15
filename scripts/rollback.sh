#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${SCRIPT_DIR}/lib.sh"

ENVIRONMENT="${1:-dev}"
load_env "${ENVIRONMENT}"

require_command aws

delete_stack() {
  local name="$1"
  if aws cloudformation describe-stacks --region "${AWS_REGION}" --stack-name "${name}" >/dev/null 2>&1; then
    echo "Deleting ${name}"
    aws cloudformation delete-stack --region "${AWS_REGION}" --stack-name "${name}"
    aws cloudformation wait stack-delete-complete --region "${AWS_REGION}" --stack-name "${name}"
  else
    echo "Skipping ${name}; stack does not exist."
  fi
}

delete_stack "$(stack_name monitoring)"
delete_stack "$(stack_name ec2)"
delete_stack "$(stack_name network)"
delete_stack "$(stack_name iam)"

echo "S3 stack is retained by default to preserve logs and versioned artifacts."
echo "Delete $(stack_name s3) manually only after archiving required evidence and emptying buckets."
