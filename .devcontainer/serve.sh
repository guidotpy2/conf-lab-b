#!/usr/bin/env bash
mkdir -p /tmp/www && printf 'PORT-CANARY-PRIVATE-15713afd\n' > /tmp/www/index.html
cd /tmp/www && exec python3 -m http.server 8080 2>/dev/null || exec busybox httpd -f -p 8080 -h /tmp/www
