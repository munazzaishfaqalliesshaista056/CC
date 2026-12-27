
#!/usr/bin/env bash

set -euo pipefail



IP="${1:?Usage: $0 <EC2_PUBLIC_IP>}"



echo "=== Verifying 3 Project 6 Subdomain Sites on $IP ==="

for pair in \

  "site1.project6.test:PROJECT6-SITE1" \

  "site2.project6.test:PROJECT6-SITE2" \

  "site3.project6.test:PROJECT6-SITE3"; do

  DOMAIN="${pair%%:*}"

  MARKER="${pair##*:}"



  CODE=$(curl -s -o /tmp/site_check.html -w "%{http_code}" --resolve "${DOMAIN}:80:${IP}" "http://${DOMAIN}/")

  if [[ "$CODE" == "200" ]] && grep -q "$MARKER" /tmp/site_check.html; then

    echo "[PASS] http://${DOMAIN} -> HTTP ${CODE} | Marker ${MARKER} found"

  else

    echo "[FAIL] http://${DOMAIN} -> HTTP ${CODE} | Marker ${MARKER} missing"

    exit 1

  fi

done

rm -f /tmp/site_check.html

echo "=== ALL 3 SITES VERIFIED SUCCESSFULLY ==="

