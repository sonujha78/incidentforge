.PHONY: up down logs infra deploy rollback
RUN = sops exec-env deploy/secrets.enc.env
DC = docker compose -f deploy/compose.yml
COLOR = deploy/nginx/color/active.conf

up: $(COLOR) ; $(RUN) "$(DC) build worker && $(DC) up -d --wait --remove-orphans"
down: ; $(RUN) "$(DC) down"
logs: ; $(RUN) "$(DC) logs -f --tail=50"
infra: ; terraform -chdir=infra/terraform init && terraform -chdir=infra/terraform apply && ansible-playbook infra/ansible/site.yml
deploy: ; $(RUN) "deploy/deploy.sh $(TAG)"
rollback: ; deploy/rollback.sh
$(COLOR): ; mkdir -p $(@D) && echo 'set $$upstream http://api-blue:8000;' > $@
