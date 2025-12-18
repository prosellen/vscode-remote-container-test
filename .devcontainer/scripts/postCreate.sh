#!/usr/bin/env bash
set -euo pipefail

echo "Post-create: BMAD_STACK=${BMAD_STACK:-unset}"

# Example: install node deps if package.json exists
if [[ -f package.json ]]; then
  if command -v npm >/dev/null 2>&1; then
    npm install || true
  fi
fi

# Example: python
if [[ -f pyproject.toml ]]; then
  if command -v python >/dev/null 2>&1; then
    python -m venv .venv || true
  fi
fi

bash .devcontainer/scripts/doctor.sh || true