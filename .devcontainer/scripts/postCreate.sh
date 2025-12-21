#!/usr/bin/env bash
set -euo pipefail

# TODO: install the BMAD-Method in the user directory
npx bmad-method@alpha install -Y

# bash .devcontainer/scripts/doctor.sh || true