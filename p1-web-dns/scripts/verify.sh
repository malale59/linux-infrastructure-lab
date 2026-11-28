#!/usr/bin/env bash
# Run on client1. Checks the network-visible requirements of P1.
# Usage: bash verify.sh  (set SERVER if your IP differs)
set -u

SERVER=${SERVER:-192.168.56.10}
DOMAIN=${DOMAIN:-angaspace.lan}
EXPECTED_IP=${EXPECTED_IP:-192.168.56.10}
PASS=0
FAIL=0

check() {
  local name="$1"
  shift
  if "$@" >/dev/null 2>&1; then
    echo "PASS  $name"
    PASS=$((PASS+1))
  else
    echo "FAIL  $name"
    FAIL=$((FAIL+1))
  fi
}

dns_resolves_to_expected() {
  local name="$1"
  local out
  out=$(dig +short "$name.$DOMAIN" @"$SERVER" 2>/dev/null | tr -d '\r')
  printf '%s\n' "$out" | grep -qx "$EXPECTED_IP"
}

http_ok() {
  local url="$1"
  curl -ksS --max-time 10 -o /dev/null -w '%{http_code}' "$url" | grep -Eq '^(200|301|302)$'
}

http_body_md5() {
  local url="$1"
  local body
  body=$(curl -ksS --max-time 10 "$url") || return 1
  [ -n "$body" ] || return 1
  printf '%s' "$body" | md5sum | awk '{print $1}'
}

redirects_to_https() {
  local url="$1"
  curl -ksSI --max-time 10 "$url" | tr -d '\r' | grep -qi '^location: https://'
}

cert_has_all_sans() {
  local sans
  sans=$(echo | openssl s_client -connect "site1.$DOMAIN:443" -servername "site1.$DOMAIN" 2>/dev/null \
    | openssl x509 -noout -ext subjectAltName 2>/dev/null) || return 1
  for n in web1 site1 site2 blog docs ns1; do
    printf '%s\n' "$sans" | grep -q "DNS:$n.$DOMAIN" || return 1
  done
}

ssh_refused() {
  local out rc
  out=$("$@" 2>&1)
  rc=$?
  [ $rc -ne 0 ] || return 1
  printf '%s\n' "$out" | grep -Eqi 'permission denied|publickey|no supported authentication|authentication failed'
}

for n in web1 ns1 site1 site2 blog docs; do
  check "R4  DNS $n.$DOMAIN resolves to $EXPECTED_IP" dns_resolves_to_expected "$n"
done

check "R5  reverse DNS of $SERVER" bash -lc "dig +short -x '$SERVER' @'$SERVER' 2>/dev/null | tr -d '\r' | grep -q 'web1.$DOMAIN'"
check "R6  client resolves without naming the server" getent hosts "site1.$DOMAIN"

site1_md5=""
site2_md5=""
if http_ok "https://site1.$DOMAIN" && http_ok "https://site2.$DOMAIN"; then
  site1_md5=$(http_body_md5 "https://site1.$DOMAIN" || true)
  site2_md5=$(http_body_md5 "https://site2.$DOMAIN" || true)
fi
check "R8  site1 and site2 differ (HTTPS)" bash -lc "[ -n '$site1_md5' ] && [ -n '$site2_md5' ] && [ '$site1_md5' != '$site2_md5' ]"

check "R9  docs site answers (HTTPS)" http_ok "https://docs.$DOMAIN"
check "R10 http redirects to https" redirects_to_https "http://site1.$DOMAIN"
check "R11 certificate trusted (no -k)" curl -sfS --max-time 10 "https://site1.$DOMAIN"
check "R12 certificate lists all required names" cert_has_all_sans
check "R14 MySQL port closed from network" bash -lc "! nc -z -w2 '$SERVER' 3306"
check "R14b Apache backend port closed from network" bash -lc "! nc -z -w2 '$SERVER' 8080"
check "R2  password login refused" ssh_refused ssh -o PubkeyAuthentication=no -o PreferredAuthentications=password -o BatchMode=yes -o ConnectTimeout=5 "admin@$SERVER" true
check "R3  root login refused" ssh_refused ssh -o BatchMode=yes -o ConnectTimeout=5 "root@$SERVER" true

echo
echo "Passed: $PASS  Failed: $FAIL"
[ "$FAIL" -eq 0 ]
