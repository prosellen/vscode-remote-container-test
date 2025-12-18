#!/usr/bin/env bash
set -euo pipefail

STACK="${1:-node}"
echo "${STACK}" > .bmad-stack
rm -f .bmad-initialized
echo "Workspace prepared for stack '${STACK}'."