#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
mkdir -p "${ROOT_DIR}/build"
tar -czf "${ROOT_DIR}/build/sample-app.tar.gz" -C "${ROOT_DIR}/app/src" .
echo "${ROOT_DIR}/build/sample-app.tar.gz"
