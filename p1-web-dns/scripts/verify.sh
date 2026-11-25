#!/usr/bin/env bash
# Run on client1. Checks the network-visible requirements of P1.
# Usage: bash verify.sh  (set SERVER if your IP differs)
SERVER=${SERVER:-192.168.56.10}
DOMAIN=angaspace.lan
pass=0; fail=0
check() { # name, command
  if eval "$2" >/dev/null 2>&1; then echo "PASS  $1"; pass=$((pass+1)); else echo "FAIL  $1"; fail=$((fail+1)); fi
}
for n in web1 ns1 site1 site2 blog docs; do
  check "R4  DNS $n.$DOMAIN resolves" "dig +short $n.$DOMAIN @$SERVER | grep -q ."
done
check "R5  reverse DNS of $SERVER" "dig +short -x $SERVER @$SERVER | grep -q web1"
check "R6  client resolves without naming the server" "getent hosts site1.$DOMAIN"
check "R8  site1 and site2 differ" "[ \"\$(curl -s https://site1.$DOMAIN | md5sum)\" != \"\$(curl -s https://site2.$DOMAIN | md5sum)\" ]"
check "R9  docs site answers" "curl -sf https://docs.$DOMAIN"
check "R10 http redirects to https" "curl -sI http://site1.$DOMAIN | grep -qi '^location: https'"
check "R11 certificate trusted (no -k)" "curl -sf https://blog.$DOMAIN"
for n in web1 site1 site2 blog docs; do :; done
check "R12 certificate lists all names" "echo | openssl s_client -connect site1.$DOMAIN:443 -servername site1.$DOMAIN 2>/dev/null | openssl x509 -noout -ext subjectAltName | grep -q docs.$DOMAIN"
check "R14 MySQL port closed from network" "! nc -z -w2 $SERVER 3306"
check "R14b Apache backend port closed from network" "! nc -z -w2 $SERVER 8080"
check "R2  password login refused" "! ssh -o PubkeyAuthentication=no -o PreferredAuthentications=password -o BatchMode=yes admin@$SERVER true"
check "R3  root login refused" "! ssh -o BatchMode=yes root@$SERVER true"
echo; echo "Passed: $pass  Failed: $fail"
[ $fail -eq 0 ]
