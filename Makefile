SHELL := /bin/bash
EXAMPLE := examples/complete
FLOCI_IMAGE ?= floci/floci:2.6.0
export AWS_ENDPOINT_URL ?= http://localhost:4566
export AWS_ACCESS_KEY_ID ?= 333333333333
export AWS_SECRET_ACCESS_KEY ?= test
export AWS_DEFAULT_REGION ?= us-east-1

.PHONY: fmt validate lint docs floci-up floci-down ci-apply ci-verify ci-destroy release

fmt:
	terraform fmt -recursive

validate:
	@for m in modules/* $(EXAMPLE); do echo "== $$m"; (cd $$m && terraform init -backend=false -input=false >/dev/null && terraform validate) || exit 1; done

lint:
	@for m in modules/*; do echo "== $$m"; (cd $$m && tflint --config $(CURDIR)/.tflint.hcl) || exit 1; done
	docker run --rm -v "$(CURDIR)":/tf -w /tf bridgecrew/checkov:3.4.14 -d . --framework terraform --quiet --compact --config-file .checkov.yml

docs:
	@for m in modules/*; do terraform-docs markdown table --output-file README.md --output-mode inject $$m >/dev/null; done

floci-up:
	docker network inspect acme >/dev/null 2>&1 || docker network create acme
	docker run -d --name floci --network acme -u root -p 4566:4566 -p 7001-7010:7001-7010 \
	  -v /var/run/docker.sock:/var/run/docker.sock -e FLOCI_HOSTNAME=floci \
	  -e FLOCI_SERVICES_DOCKER_NETWORK=acme -e FLOCI_SERVICES_EKS_MOCK=true $(FLOCI_IMAGE)
	until curl -sf $(AWS_ENDPOINT_URL)/_floci/health >/dev/null; do sleep 2; done

floci-down:
	docker ps -aq --filter name=floci | xargs -r docker rm -f

# Integration gate used by CI (floci-integration workflow): apply, check, destroy.
ci-apply:
	cd $(EXAMPLE) && terraform init -input=false && terraform apply -auto-approve -input=false

ci-verify:
	aws ec2 describe-vpcs --filters Name=tag:Name,Values=acme-example --query 'length(Vpcs)' --output text | grep -qx 1
	aws rds describe-db-instances --db-instance-identifier acme-example --query 'DBInstances[0].DBInstanceStatus' --output text | grep -qx available
	aws kafka list-clusters-v2 --query "ClusterInfoList[?ClusterName=='acme-example'] | length(@)" --output text | grep -qx 1
	aws secretsmanager get-secret-value --secret-id acme/example/example-svc --query SecretString --output text | jq -e '.DATABASE_URL and .KAFKA_BROKERS' >/dev/null
	cd $(EXAMPLE) && terraform output -json topics | jq -e 'index("example.events") != null' >/dev/null
	cd $(EXAMPLE) && terraform plan -detailed-exitcode -input=false >/dev/null  # second plan must be empty
	@echo "integration checks passed"

ci-destroy:
	cd $(EXAMPLE) && terraform destroy -auto-approve -input=false

# Tag one module: make release MODULE=vpc VERSION=1.0.0
release:
	@test -n "$(MODULE)" -a -n "$(VERSION)" || (echo "MODULE and VERSION required" && exit 1)
	git tag $(MODULE)-v$(VERSION) && git push origin $(MODULE)-v$(VERSION)
