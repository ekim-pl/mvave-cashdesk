#!/usr/bin/env bash
set -euo pipefail

python3 "${PAGES_TEMPLATE:-.ekim-pages}/scripts/build_site.py" --out build/pages
cat website/assets/header.css >> build/pages/theme/style.css
