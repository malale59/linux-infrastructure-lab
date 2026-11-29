# Requirements and tests: P1

A requirement passes only when its test is run and the output is saved in `evidence/`. Run the tests from client1 unless it says web1.

| ID | Requirement | Test | Expected |
| --- | --- | --- | --- |
| R1 | web1 has fixed IP, hostname and time | web1: `hostname; ip -4 a; timedatectl` | web1.angaspace.lan, 192.168.56.10, correct timezone |
| R2 | Admin login by key only | client1: `ssh admin@web1.angaspace.lan hostname`; then `ssh -o PubkeyAuthentication=no admin@web1.angaspace.lan` | First works; second is refused |
| R3 | Root cannot log in over SSH | `ssh root@web1.angaspace.lan` | Permission denied |
| R4 | Forward DNS works for every name | `dig +short site1.angaspace.lan @192.168.56.10` (repeat for site2, blog, docs, web1, ns1) | 192.168.56.10 (CNAMEs show web1 then the IP) |
| R5 | Reverse DNS works | `dig +short -x 192.168.56.10 @192.168.56.10` | web1.angaspace.lan. |
| R6 | Client uses web1 as its DNS server | client1: `resolvectl status` or `cat /etc/resolv.conf`, then `ping -c1 site1.angaspace.lan` | Resolves without naming the server |
| R7 | Zone file is valid | web1: `named-checkzone angaspace.lan /var/named/angaspace.lan.zone` | OK |
| R8 | Apache serves two different sites | `curl -sk https://site1.angaspace.lan; curl -sk https://site2.angaspace.lan` | Two different pages |
| R9 | NGINX serves its own site | `curl -sk https://docs.angaspace.lan` | The docs page |
| R10 | HTTP redirects to HTTPS | `curl -sI http://site1.angaspace.lan` | 301 to https |
| R11 | Certificates trusted by client (no -k) | `curl -s https://site1.angaspace.lan` after importing the CA | Page loads, no certificate error |
| R12 | Certificate covers all names | `openssl s_client -connect site1.angaspace.lan:443 -servername site1.angaspace.lan </dev/null \| openssl x509 -noout -ext subjectAltName` | All 4 site names listed |
| R13 | Dynamic site works with database | Open https://blog.angaspace.lan, create a post, reload | Post persists |
| R14 | Database is not reachable from the network | client1: `nc -zv 192.168.56.10 3306` | Connection refused or timed out |
| R15 | Only needed ports open | client1: `nmap -p 1-1024,3306,8080 192.168.56.10` (own lab only) | Only 22, 53, 80, 443 open |
| R16 | SELinux enforcing | web1: `getenforce` | Enforcing |
| R17 | Firewall active | web1: `firewall-cmd --list-all` | Only the ports in architecture.md |
| R18 | Logs are per site | web1: `ls /var/log/httpd /var/log/nginx` | Separate access and error logs per site |
| R19 | Configs saved in Git | `git log --oneline` in this repo | A commit per milestone |
| R20 | Rebuild works | Follow `runbook.md` on a fresh clone of the template | All tests above pass |

## Results table (fill in)
| ID | Date | Pass or fail | Evidence file |
| --- | --- | --- | --- |
| R1 | 2026-11-24 | Pass | evidence/m1-r1-r2-r3.txt |
| R2 | 2026-11-24 | Pass | evidence/m1-r1-r2-r3.txt |
| R3 | 2026-11-24 | Pass | evidence/m1-r1-r2-r3.txt |
| R4 | 2026-11-27 | Pass | evidence/m4-dns.txt |
| R5 | 2026-11-27 | Pass | evidence/m4-dns.txt |
| R6 | 2026-11-27 | Pass | evidence/m4-dns.txt |
| R7 | 2026-11-27 | Pass | evidence/m4-dns.txt |
| R8 | 2026-11-27 | Pass | evidence/m5-r8-r9-https-rerun.txt |
| R9 | 2026-11-27 | Pass | evidence/m5-r8-r9-https-rerun.txt |
| R10 | 2026-11-27 | Pass | evidence/m5-tls.txt |
| R11 | 2026-11-27 | Pass | evidence/m5-tls.txt |
| R12 | 2026-11-27 | Pass | evidence/m5-tls.txt |
| R13 | 2026-11-28 | Pass | evidence/m6-blog-db.txt |
| R14 | 2026-11-28 | Pass | evidence/m6-blog-db.txt |
| R15 | 2026-11-29 | Pass | evidence/m7-verify.txt (firewall cleaned; 3306/8080 closed; ss shows only 22,53,80,443 externally) |
| R16 | 2026-11-29 | Pass | evidence/m7-verify.txt (getenforce Enforcing) |
| R17 | 2026-11-29 | Pass | evidence/m7-verify.txt (firewall-cmd: dns https ssh + 80/tcp; 81/82 removed) |
| R18 | 2026-11-29 | Pass | evidence/m7-verify.txt (per-site httpd/nginx logs verified) |
| R19 | 2026-11-29 | Pending commit | configs/evidence/docs updated; commit/tag required |
