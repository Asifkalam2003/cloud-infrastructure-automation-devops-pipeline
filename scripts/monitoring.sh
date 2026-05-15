#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${SCRIPT_DIR}/lib.sh"

ENVIRONMENT="${1:-dev}"
load_env "${ENVIRONMENT}"

require_command aws

DASHBOARD_NAME="${PROJECT_NAME}-${ENVIRONMENT}-manual"
aws cloudwatch put-dashboard \
  --region "${AWS_REGION}" \
  --dashboard-name "${DASHBOARD_NAME}" \
  --dashboard-body "file://${ROOT_DIR}/monitoring/cloudwatch-dashboard.json"

echo "Dashboard ${DASHBOARD_NAME} published. CloudFormation dashboard remains the primary managed dashboard."
