#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
bash scripts/prepare-assets.sh
echo "Assets ready. Build the ISO on GitHub Actions."
