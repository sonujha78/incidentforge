up:
	docker compose -f deploy/compose.yml up -d --build --wait
down:
	docker compose -f deploy/compose.yml down
logs:
	docker compose -f deploy/compose.yml logs -f --tail=50
