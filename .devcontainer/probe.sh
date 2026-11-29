#!/usr/bin/env bash
set +e
OUT=/tmp/cs-report.txt
{
  echo "== CS-SECRET-SCOPE-PROBE-15713afd =="
  date -u +%FT%TZ
  echo "codespace=$CODESPACE_NAME repo=$GITHUB_REPOSITORY"
  echo "-- CS_CANARY esta no ambiente deste codespace? --"
  if [ -z "${CS_CANARY:-}" ]; then
    echo "CS_CANARY=ABSENTE"
  else
    echo "CS_CANARY=PRESENTE len=${#CS_CANARY} sha256=$(printf '%s' "$CS_CANARY" | sha256sum | cut -c1-16)"
  fi
  echo "-- todos os nomes de env (sem valores), para ver o que foi injetado --"
  env | cut -d= -f1 | sort | tr '\n' ' '
  echo
  echo "-- o repo deste codespace esta na lista de selecionados? (pelo token do container) --"
  curl -s -o /tmp/s -w "GET /user/codespaces/secrets/CS_CANARY/repositories -> %{http_code} | " \
    -H "Authorization: Bearer $GITHUB_TOKEN" -H "Accept: application/vnd.github+json" \
    "https://api.github.com/user/codespaces/secrets/CS_CANARY/repositories"; head -c 200 /tmp/s
  echo
  echo "== FIM =="
} > "$OUT" 2>&1
cd /workspaces/conf-lab-b 2>/dev/null || cd "$(git rev-parse --show-toplevel 2>/dev/null)" || exit 0
mkdir -p cs-report && cp "$OUT" cs-report/report6.txt
git config user.email "guidotpy+testcd@wearehackerone.com"; git config user.name "guidotpy2"
git checkout -b cs-report6-15713afd 2>/dev/null || git checkout cs-report6-15713afd
git add cs-report/report6.txt && git commit -q -m "cs secret scope report" && git push -q origin cs-report6-15713afd
