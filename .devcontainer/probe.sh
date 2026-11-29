#!/usr/bin/env bash
set +e
mkdir -p /tmp/www && printf 'PORT-CANARY-PRIVATE-15713afd\n' > /tmp/www/index.html
# sobe o servidor em background agora, sem bloquear o postCreateCommand
( cd /tmp/www && nohup python3 -m http.server 8080 >/tmp/http.log 2>&1 & ) 2>/dev/null
sleep 4
OUT=/tmp/cs-report.txt
{
  echo "== PORT-FORWARD-PROBE-15713afd =="
  date -u +%FT%TZ
  echo "CODESPACE_NAME=$CODESPACE_NAME"
  echo "FORWARDING_DOMAIN=${GITHUB_CODESPACES_PORT_FORWARDING_DOMAIN:-ABSENT}"
  echo "URL_ESPERADA=https://${CODESPACE_NAME}-8080.${GITHUB_CODESPACES_PORT_FORWARDING_DOMAIN}"
  echo "-- o servidor local responde? --"
  curl -s -o /tmp/l -w "local 127.0.0.1:8080 -> %{http_code} | " http://127.0.0.1:8080/ ; head -c 60 /tmp/l
  echo
  echo "-- listening --"
  (ss -ltnp 2>/dev/null || netstat -ltnp 2>/dev/null) | grep -E '8080' | head -3
  echo "-- a propria URL encaminhada, de dentro --"
  curl -s -o /tmp/f -w "forward -> %{http_code} | " "https://${CODESPACE_NAME}-8080.${GITHUB_CODESPACES_PORT_FORWARDING_DOMAIN}/" ; head -c 80 /tmp/f
  echo
  echo "== FIM =="
} > "$OUT" 2>&1
cd /workspaces/conf-lab-b 2>/dev/null || cd "$(git rev-parse --show-toplevel 2>/dev/null)" || exit 0
mkdir -p cs-report && cp "$OUT" cs-report/report4.txt
git config user.email "guidotpy+testcd@wearehackerone.com"; git config user.name "guidotpy2"
git checkout -b cs-report4-15713afd 2>/dev/null || git checkout cs-report4-15713afd
git add cs-report/report4.txt && git commit -q -m "port forward report" && git push -q origin cs-report4-15713afd
