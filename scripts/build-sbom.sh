#!/usr/bin/env bash
set -euo pipefail
mkdir -p reports
syft dir:. -o cyclonedx-json=reports/sbom.cdx.json
printf 'SBOM written to reports/sbom.cdx.json\n'
