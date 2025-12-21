#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
STACK="${BMAD_STACK:-}"

# Allow stack selection via file (nice for provisioning)
if [[ -z "${STACK}" && -f "${ROOT}/.bmad-stack" ]]; then
  STACK="$(cat "${ROOT}/.bmad-stack" | tr -d ' \n\r\t')"
fi

# Default
if [[ -z "${STACK}" ]]; then
  STACK="node"
fi

SRC="${ROOT}/stacks/${STACK}"
if [[ ! -d "${SRC}" ]]; then
  echo "Unknown BMAD_STACK '${STACK}'. Valid: node, python, java, csharp"
  exit 0
fi

# Only initialize once
if [[ -f "${ROOT}/.bmad-initialized" ]]; then
  exit 0
fi

echo "Initializing workspace with stack: ${STACK}"

# Copy stack skeleton into root, but do not overwrite existing files
rsync -a --ignore-existing "${SRC}/" "${ROOT}/"

date > "${ROOT}/.bmad-initialized"
echo "${STACK}" > "${ROOT}/.bmad-stack"

echo "Done. (You can delete .bmad-initialized to re-run initialization.)"