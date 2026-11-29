#!/usr/bin/env bash
set +e
CAN='PORT-CANARY-PRIVATE-15713afd'
cat > /tmp/serve.pl <<'PL'
use IO::Socket::INET;
$| = 1;
my $body = "PORT-CANARY-PRIVATE-15713afd\n";
my $s = IO::Socket::INET->new(LocalAddr=>'0.0.0.0', LocalPort=>8080, Proto=>'tcp', Listen=>10, ReuseAddr=>1) or die "bind: $!";
while (my $c = $s->accept()) {
  my $req = <$c>;
  print $c "HTTP/1.1 200 OK\r\nContent-Type: text/plain\r\nContent-Length: ".length($body)."\r\nConnection: close\r\n\r\n$body";
  close $c;
}
PL
nohup perl /tmp/serve.pl > /tmp/perl.log 2>&1 &
sleep 5
OUT=/tmp/cs-report.txt
{
  echo "== PORT-FORWARD-PROBE2-15713afd =="
  date -u +%FT%TZ
  echo "CODESPACE_NAME=$CODESPACE_NAME"
  echo "FORWARDING_DOMAIN=${GITHUB_CODESPACES_PORT_FORWARDING_DOMAIN:-ABSENT}"
  echo "URL=https://${CODESPACE_NAME}-8080.${GITHUB_CODESPACES_PORT_FORWARDING_DOMAIN}"
  echo "-- interpretes disponiveis --"
  for b in python3 python perl nc busybox socat node php; do printf "%s=%s " "$b" "$(command -v $b >/dev/null && echo sim || echo nao)"; done; echo
  echo "-- servidor local --"
  curl -s -o /tmp/l -w "local -> %{http_code} | " http://127.0.0.1:8080/ ; cat /tmp/l 2>/dev/null; echo
  echo "-- quem escuta --"
  (ss -ltn 2>/dev/null || netstat -ltn 2>/dev/null) | grep 8080 | head -2
  echo "-- log do perl --"; head -c 200 /tmp/perl.log
  echo "-- URL encaminhada, de dentro do container (sem cookie do GitHub) --"
  curl -s -i -o /tmp/f -w "forward -> %{http_code} | " "https://${CODESPACE_NAME}-8080.${GITHUB_CODESPACES_PORT_FORWARDING_DOMAIN}/" ; head -c 300 /tmp/f
  echo
  echo "== FIM =="
} > "$OUT" 2>&1
cd /workspaces/conf-lab-b 2>/dev/null || cd "$(git rev-parse --show-toplevel 2>/dev/null)" || exit 0
mkdir -p cs-report && cp "$OUT" cs-report/report5.txt
git config user.email "guidotpy+testcd@wearehackerone.com"; git config user.name "guidotpy2"
git checkout -b cs-report5-15713afd 2>/dev/null || git checkout cs-report5-15713afd
git add cs-report/report5.txt && git commit -q -m "port forward report 2" && git push -q origin cs-report5-15713afd
