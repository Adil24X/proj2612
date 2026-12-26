# DevSecOps Security Gates Pipeline

A portfolio-ready learning lab that shifts security checks left and blocks a container build when configured high/critical risks are detected. It uses a small Flask API so the focus stays on the delivery pipeline rather than application complexity.

## What you build

- Jenkins pipeline with test, static-analysis, dependency-audit, image-scan and SBOM stages.
- Python checks: Bandit, pip-audit and Semgrep.
- Container checks: Trivy vulnerability scan with a HIGH/CRITICAL fail gate.
- Software Bill of Materials (SBOM): Syft CycloneDX JSON output.
- Hardened demo container: non-root user, read-only root filesystem in Compose, health check and no-new-privileges.
- Archived machine-readable scan reports for audit evidence.

## Architecture

```text
Git push
   |
   v
Jenkins pipeline
   |-- pytest --------------------------> test gate
   |-- Bandit + Semgrep ----------------> code security gate
   |-- pip-audit -----------------------> dependency gate
   |-- Docker build
   |-- Trivy image scan ----------------> HIGH/CRITICAL gate
   `-- Syft ----------------------------> CycloneDX SBOM + archived reports
```

## Prerequisites

- Linux, macOS, or WSL2
- Python 3.12+, Docker Engine, Git
- Jenkins with Pipeline and Git plugins, plus Docker CLI access for the Jenkins agent
- CLI tools: `bandit`, `pip-audit`, `semgrep`, `trivy`, and `syft` (install using their official documentation)

## Run locally

```bash
python3 -m venv .venv
. .venv/bin/activate
pip install -r requirements-dev.txt
pytest -q
python -m app.main
```

Open `http://localhost:5000/health`. Try the API:

```bash
curl http://localhost:5000/api/v1/profile
curl -X POST http://localhost:5000/api/v1/echo \
  -H 'Content-Type: application/json' -d '{"message":"hello DevSecOps"}'
```

## Run with Docker

```bash
docker compose up --build -d
curl http://localhost:5000/health
docker compose down
```

## Run security gates

Install the tools listed in Prerequisites, then:

```bash
. .venv/bin/activate
./scripts/security-scan.sh secure-demo-api:local
./scripts/build-sbom.sh
```

The scan script expects an image to exist. Build it first with `docker build -t secure-demo-api:local .`. A failing scan is an expected security-gate outcome, not a reason to disable the gate. Review the report, update dependencies/base images, rebuild and scan again. Tool output and vulnerability databases change over time, so results may differ between runs.

## Jenkins setup

1. Create a Jenkins Pipeline job pointing at this repository.
2. Ensure the Jenkins agent has Python 3.12, Docker, Trivy, Syft, Semgrep and network access to package indexes.
3. Ensure the agent user can access Docker; avoid granting broad Docker access on shared or production hosts.
4. Run the job. The pipeline archives `reports/**` when reports exist.
5. Optional: add SonarQube as a separate quality stage by configuring a SonarQube server and scanner in Jenkins. `sonar/sonar-project.properties` is provided as a starter configuration; the default pipeline does not require a SonarQube server.

## Safe failure / recovery exercise

1. Run the pipeline and capture the baseline duration and scan outputs.
2. In a disposable branch, pin an intentionally outdated package version in `requirements.txt` (choose one known to be vulnerable from a current advisory), then run the dependency audit. Do not deploy this branch.
3. Observe the gate fail and retain the report as evidence.
4. Restore a patched version, rerun tests and scans, and confirm the gate passes.
5. Repeat with an outdated base-image tag in a disposable branch to observe the image scanner gate. Never push or deploy the deliberately vulnerable image.

## Metrics to collect for your resume

Do not copy sample numbers or claim results before measuring. Record:

| Metric | How to measure |
|---|---|
| Pipeline duration | Jenkins build start-to-finish time, before and after caching |
| Security gate coverage | Number of enabled gates / planned gates |
| Findings by severity | Trivy and pip-audit JSON reports |
| Mean time to remediate | Time from confirmed finding to patched passing build |
| SBOM generation time | Duration of the Syft stage |
| Build reproducibility | Repeated clean builds with same commit and dependency pins |

Possible resume bullet after you have run it: “Implemented a Jenkins-based DevSecOps pipeline integrating SAST, dependency auditing, container vulnerability scanning and CycloneDX SBOM generation, enforcing configurable HIGH/CRITICAL security gates before release.” Add only metrics you personally measured.

## Repository map

```text
app/                  Flask API
Jenkinsfile            CI security pipeline
Dockerfile             Non-root container image
Docker-compose.yml     Hardened local runtime
scripts/               Scan and SBOM helper scripts
sonar/                 Optional SonarQube starter config
reports/               Generated reports (not committed)
```

## Important safety notes

- This is a learning lab, not a certified or production-ready security platform.
- Run deliberately vulnerable dependency/image exercises only in disposable branches and isolated local environments. Never deploy or publish vulnerable builds.
- Scan results depend on current advisories and tool databases; review findings instead of treating a clean scan as proof of security.
- Do not put secrets in source control. Add a secrets scanner and secret manager integration before adapting this pipeline for a real service.
- Keep Docker/Jenkins agents isolated; Docker socket access can effectively grant host-level privileges.
