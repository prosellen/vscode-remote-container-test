#!/usr/bin/env bash
set -euo pipefail

cd /workspaces/project

echo ""
echo "=== BMAD workspace start ==="
date

# Quick health check (doesn't fail the start)
if [[ -x .devcontainer/scripts/doctor.sh ]]; then
  bash .devcontainer/scripts/doctor.sh || true
fi

# # Friendly hints (only if relevant)
# if [[ -f package.json ]]; then
#   echo "- Detected Node project (package.json)."
#   echo "  Try: npm test  /  npm run dev"
# fi

# if [[ -f pyproject.toml || -f requirements.txt ]]; then
#   echo "- Detected Python project."
#   echo "  Try: python -m venv .venv && source .venv/bin/activate"
# fi

# if [[ -f pom.xml || -f build.gradle || -f build.gradle.kts ]]; then
#   echo "- Detected Java project."
#   echo "  Try: mvn test  /  ./gradlew test"
# fi

# Example: start a lightweight background service if you have one
# (only if not already running)
# if [[ -f bmad/scripts/run.sh ]]; then
#   pgrep -f "bmad/scripts/run.sh" >/dev/null 2>&1 || (nohup bash bmad/scripts/run.sh >/tmp/bmad.log 2>&1 &)
# fi

echo "============================"
echo ""