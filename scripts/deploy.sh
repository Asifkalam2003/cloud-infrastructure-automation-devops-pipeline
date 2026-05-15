#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${SCRIPT_DIR}/lib.sh"

ENVIRONMENT="${1:-dev}"
load_env "${ENVIRONMENT}"

require_command aws
require_command jq
require_command tar

AMI_ID="$(json_value AmiId)"
if [[ "${AMI_ID}" == "ami-00000000000000000" ]]; then
  echo "AmiId is still the placeholder value in infrastructure/parameters/${ENVIRONMENT}.json" >&2
  echo "Find an Amazon Linux 2023 AMI for ${AWS_REGION}, update the file, then rerun." >&2
  exit 1
fi

echo "Packaging sample app artifact"
mkdir -p "${ROOT_DIR}/build"
tar -czf "${ROOT_DIR}/build/sample-app.tar.gz" -C "${ROOT_DIR}/app/src" .

deploy_stack "$(stack_name s3)" "${TEMPLATE_DIR}/s3.yaml" \
  ProjectName="${PROJECT_NAME}" \
  Environment="${ENVIRONMENT}" \
  ArtifactBucketName="${ARTIFACT_BUCKET}" \
  LogBucketName="${LOG_BUCKET}"

aws s3 cp "${ROOT_DIR}/build/sample-app.tar.gz" "s3://${ARTIFACT_BUCKET}/artifacts/sample-app.tar.gz" \
  --region "${AWS_REGION}" \
  --sse AES256

deploy_stack "$(stack_name iam)" "${TEMPLATE_DIR}/iam.yaml" \
  ProjectName="${PROJECT_NAME}" \
  Environment="${ENVIRONMENT}" \
  ArtifactBucketName="${ARTIFACT_BUCKET}"

deploy_stack "$(stack_name network)" "${TEMPLATE_DIR}/network.yaml" \
  ProjectName="${PROJECT_NAME}" \
  Environment="${ENVIRONMENT}" \
  VpcCidr="$(json_value VpcCidr)" \
  PublicSubnet1Cidr="$(json_value PublicSubnet1Cidr)" \
  PublicSubnet2Cidr="$(json_value PublicSubnet2Cidr)" \
  AllowedHttpCidr="$(json_value AllowedHttpCidr)" \
  AllowedSshCidr="$(json_value AllowedSshCidr)"

deploy_stack "$(stack_name ec2)" "${TEMPLATE_DIR}/ec2.yaml" \
  ProjectName="${PROJECT_NAME}" \
  Environment="${ENVIRONMENT}" \
  AmiId="${AMI_ID}" \
  InstanceType="$(json_value InstanceType)" \
  KeyName="$(json_value KeyName)" \
  ArtifactBucketName="${ARTIFACT_BUCKET}" \
  ArtifactObjectKey="$(json_value ArtifactObjectKey)"

deploy_stack "$(stack_name monitoring)" "${TEMPLATE_DIR}/monitoring.yaml" \
  ProjectName="${PROJECT_NAME}" \
  Environment="${ENVIRONMENT}" \
  AlertEmail="$(json_value AlertEmail)"

echo "Deployment complete. Stack outputs saved under infrastructure/outputs/."
