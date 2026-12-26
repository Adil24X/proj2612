#!/usr/bin/env bash
set -euo pipefail
mkdir -p reports
printf '\n== Python dependency audit ==\n'
pip-audit -r requirements.txt --format json -o reports/pip-audit.json
printf '\n== Bandit static analysis ==\n'
bandit -r app -f json -o reports/bandit.json
printf '\n== Semgrep rules ==\n'
semgrep scan --config .semgrep.yml --error --json --output reports/semgrep.json app
printf '\n== Container image scan ==\n'
IMAGE="${1:-secure-demo-api:local}"
trivy image --exit-code 1 --severity HIGH,CRITICAL --format json --output reports/trivy-image.json "$IMAGE"
printf '\nAll configured security gates passed.\n'
