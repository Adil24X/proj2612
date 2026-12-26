pipeline {
  agent any
  environment {
    IMAGE = "secure-demo-api:${BUILD_NUMBER}"
  }
  stages {
    stage('Checkout & Test') {
      steps {
        sh 'python3 -m venv .venv'
        sh '. .venv/bin/activate && pip install -r requirements-dev.txt'
        sh '. .venv/bin/activate && pytest -q'
      }
    }
    stage('Static Security') {
      steps {
        sh '. .venv/bin/activate && bandit -r app -ll'
        sh '. .venv/bin/activate && pip-audit -r requirements.txt'
        sh 'semgrep scan --config .semgrep.yml --error app'
      }
    }
    stage('Build Image') {
      steps { sh 'docker build --pull -t $IMAGE .' }
    }
    stage('Container Scan Gate') {
      steps { sh 'trivy image --exit-code 1 --severity HIGH,CRITICAL $IMAGE' }
    }
    stage('Generate SBOM') {
      steps { sh 'syft $IMAGE -o cyclonedx-json=reports/sbom.cdx.json' }
    }
  }
  post {
    always {
      archiveArtifacts artifacts: 'reports/**', allowEmptyArchive: true
      sh 'docker image rm -f $IMAGE || true'
    }
  }
}
