#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TEMPLATE_DIR="${ROOT_DIR}/infrastructure/templates"
PARAMETER_DIR="${ROOT_DIR}/infrastructure/parameters"
OUTPUT_DIR="${ROOT_DIR}/infrastructure/outputs"

require_command() {
  if ! command -v "$1" >/dev/null 2>&1; then
    echo "Missing required command: $1" >&2
    exit 1
  fi
}

load_env() {
  local environment="${1:-dev}"
  local param_file="${PARAMETER_DIR}/${environment}.json"
  if [[ ! -f "${param_file}" ]]; then
    echo "Parameter file not found: ${param_file}" >&2
    exit 1
  fi

  require_command aws
  require_command jq
  PROJECT_NAME="$(jq -r '.ProjectName' "${param_file}")"
  ENVIRONMENT="$(jq -r '.Environment' "${param_file}")"
  AWS_REGION="$(jq -r '.AwsRegion' "${param_file}")"
  AWS_ACCOUNT_ID="$(aws sts get-caller-identity --query Account --output text)"
  ARTIFACT_BUCKET="${PROJECT_NAME}-${ENVIRONMENT}-artifacts-${AWS_ACCOUNT_ID}-${AWS_REGION}"
  LOG_BUCKET="${PROJECT_NAME}-${ENVIRONMENT}-logs-${AWS_ACCOUNT_ID}-${AWS_REGION}"
  export PROJECT_NAME ENVIRONMENT AWS_REGION AWS_ACCOUNT_ID ARTIFACT_BUCKET LOG_BUCKET
}

stack_name() {
  echo "${PROJECT_NAME}-${ENVIRONMENT}-$1"
}

json_value() {
  jq -r ".$1" "${PARAMETER_DIR}/${ENVIRONMENT}.json"
}

save_stack_outputs() {
  local stack="$1"
  mkdir -p "${OUTPUT_DIR}"
  aws cloudformation describe-stacks \
    --region "${AWS_REGION}" \
    --stack-name "${stack}" \
    --query "Stacks[0].Outputs" \
    --output json > "${OUTPUT_DIR}/${stack}.json"
}

deploy_stack() {
  local stack="$1"
  local template="$2"
  shift 2
  echo "Deploying ${stack}"
  aws cloudformation deploy \
    --region "${AWS_REGION}" \
    --stack-name "${stack}" \
    --template-file "${template}" \
    --capabilities CAPABILITY_NAMED_IAM \
    --no-fail-on-empty-changeset \
    --parameter-overrides "$@"
  save_stack_outputs "${stack}"
}
