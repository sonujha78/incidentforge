RUN = sops exec-env deploy/secrets.enc.env
DC = docker compose -f deploy/compose.yml

up:
	$(RUN) "$(DC) up -d --build --wait"
down:
	$(RUN) "$(DC) down"
logs:
	$(RUN) "$(DC) logs -f --tail=50"
