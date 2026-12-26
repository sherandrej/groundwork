PROM = docker run --rm -v "$(CURDIR)/monitoring:/m:ro" -w /m --entrypoint promtool prom/prometheus:v3.5.0
.PHONY: up down check-monitoring check-security

up: ## Build and start the stack, wait until it is healthy
	docker compose up --build --detach --wait

down:
	docker compose down

check-monitoring:
	$(PROM) check rules rules/payments.yml
	$(PROM) test rules tests/payments_test.yml
	docker run --rm -v "$(CURDIR)/monitoring:/m:ro" --entrypoint amtool prom/alertmanager:v0.28.1 check-config /m/alertmanager.yml

check-security:
	docker run --rm -v "$(CURDIR):/src:ro" zricethezav/gitleaks:v8.28.0 git /src --redact
	docker run --rm -v "$(CURDIR):/src:ro" aquasec/trivy:0.65.0 config --severity HIGH,CRITICAL --exit-code 1 /src
