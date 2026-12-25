.PHONY: up down logs infra

RUN = sops exec-env deploy/secrets.enc.env
DC = docker compose -f deploy/compose.yml

up:
	$(RUN) "$(DC) up -d --build --wait"
down:
	$(RUN) "$(DC) down"
logs:
	$(RUN) "$(DC) logs -f --tail=50"

infra:
	terraform -chdir=infra/terraform init
	terraform -chdir=infra/terraform apply
	ansible-playbook infra/ansible/site.yml
