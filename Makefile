.PHONY: install test run scan image up down sbom
install:
	python3 -m venv .venv && . .venv/bin/activate && pip install -r requirements-dev.txt

test:
	. .venv/bin/activate && pytest -q

run:
	. .venv/bin/activate && python -m app.main

image:
	docker build -t secure-demo-api:local .

scan: image
	./scripts/security-scan.sh secure-demo-api:local

sbom:
	./scripts/build-sbom.sh

up:
	docker compose up --build -d

down:
	docker compose down
