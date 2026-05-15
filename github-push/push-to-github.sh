#!/usr/bin/env bash
set -euo pipefail

REMOTE_URL="${1:-}"
COMMIT_MESSAGE="${2:-Add cloud infrastructure automation DevOps project}"

if [[ -z "${REMOTE_URL}" ]]; then
  echo "Usage: ./github-push/push-to-github.sh <github-repo-url> [commit-message]" >&2
  echo "Example: ./github-push/push-to-github.sh https://github.com/your-user/cloud-infra-automation.git" >&2
  exit 1
fi

if [[ ! -d ".git" ]]; then
  git init
fi

echo "Current repository status:"
git status --short

git add .

if git diff --cached --quiet; then
  echo "No staged changes to commit."
else
  git commit -m "${COMMIT_MESSAGE}"
fi

git branch -M main

if git remote get-url origin >/dev/null 2>&1; then
  git remote set-url origin "${REMOTE_URL}"
else
  git remote add origin "${REMOTE_URL}"
fi

echo "Pushing to ${REMOTE_URL}"
git push -u origin main

echo "Push completed."
