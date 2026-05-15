#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${SCRIPT_DIR}/lib.sh"

ENVIRONMENT="${1:-dev}"
load_env "${ENVIRONMENT}"

require_command aws
require_command jq

echo "Validating CloudFormation templates for ${PROJECT_NAME}/${ENVIRONMENT} in ${AWS_REGION}"
for template in "${TEMPLATE_DIR}"/*.yaml; do
  echo "Checking $(basename "${template}")"
  aws cloudformation validate-template \
    --region "${AWS_REGION}" \
    --template-body "file://${template}" >/dev/null
done

AMI_ID="$(json_value AmiId)"
if [[ "${AMI_ID}" == "ami-00000000000000000" ]]; then
  echo "WARNING: Update AmiId in infrastructure/parameters/${ENVIRONMENT}.json before deploying EC2."
fi

echo "Validation completed."
