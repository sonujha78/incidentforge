#!/usr/bin/env bash
set -euo pipefail
DIR=$(mktemp -d)
trap 'docker rm -f if-tls >/dev/null; rm -rf "$DIR"' EXIT
cert() { openssl req -x509 -newkey rsa:2048 -nodes -days "$1" -subj /CN=localhost -keyout "$DIR/key.pem" -out "$DIR/cert.pem" 2>/dev/null; }
check() { echo | openssl s_client -connect localhost:8443 2>/dev/null | openssl x509 -noout -enddate -checkend $((7*86400)) || echo "ALERT: expires within 7 days"; }
printf 'server { listen 443 ssl; ssl_certificate /tls/cert.pem; ssl_certificate_key /tls/key.pem; return 200 "ok"; }\n' > "$DIR/default.conf"
cert 1
docker run -d --name if-tls -p 127.0.0.1:8443:443 -v "$DIR:/tls:ro" -v "$DIR/default.conf:/etc/nginx/conf.d/default.conf:ro" nginx:1.29-alpine >/dev/null
sleep 2
echo "== Detect"; check
echo "== Fix: renew and reload"; cert 90; docker exec if-tls nginx -s reload; sleep 2; check
