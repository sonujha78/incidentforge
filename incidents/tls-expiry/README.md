# Expiring TLS certificate
## Runbook
1. `openssl x509 -checkend` against the served certificate.
2. Renew, reload Nginx, check the new end date.
## Postmortem (simulated, separate Nginx with a self-signed certificate)
- Detection: script check warned about a certificate with 1 day left.
- Resolution: 90-day certificate loaded with a reload.
- Action items (open): scheduled expiry check with an alert, automatic renewal.
