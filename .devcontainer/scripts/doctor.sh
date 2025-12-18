#!/usr/bin/env bash
set -euo pipefail

echo "== Doctor =="
echo "- user: $(whoami)"
echo "- cwd:  $(pwd)"
echo "- git:  $(git --version 2>/dev/null || echo missing)"
echo "- node: $(node --version 2>/dev/null || echo n/a)"
echo "- py:   $(python --version 2>/dev/null || echo n/a)"
echo "- java: $(java -version 2>&1 | head -n 1 || echo n/a)"
echo "==========="