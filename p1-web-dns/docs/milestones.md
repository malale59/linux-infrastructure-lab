# Milestones: P1

Do them in order. One at a time. After each: run its tests, save output to `evidence/`, update `runbook.md`, copy configs to `configs/`, commit, snapshot the VM.

Who does what: **Owner** types and approves; **Agent** explains, proposes commands and writes configs. The owner runs the first pass of anything new when possible.

- [x] **M1 Base setup (tests R1, R2, R3).** Clone the clean template to web1 and client1. Fixed IPs, hostnames, timezone, admin user, key-based SSH, root login off, password login off. Snapshot `p1-m1-base`. Evidence: `evidence/m1-r1-r2-r3.txt`.
- [x] **M2 Apache virtual hosts (R8 partly).** Install httpd. Listen on 127.0.0.1:8080. Create site1 and site2 with their own folders (owned by apache), logs and a different test page each. Test with `curl -H "Host: site1.angaspace.lan" http://127.0.0.1:8080`. Fix SELinux labels with `restorecon` if needed. Evidence: `evidence/m2-apache-vhosts.txt`. Snapshot: `p1-m2-apache`.
- [x] **M3 NGINX front end (R9, R10 partly).** Install nginx. Serve `docs.angaspace.lan` as a static site. Add reverse proxy for site1 and site2 to Apache, passing the Host header. HTTP only for now. Snapshot `p1-m3-nginx`. Evidence: `evidence/m3-nginx-front-end.txt`.
- [x] **M4 BIND DNS (R4, R5, R6, R7).** Install bind. Forward zone `angaspace.lan`, reverse zone `56.168.192.in-addr.arpa`, records from architecture.md. Allow queries from the lab network only, no recursion to the world (or forward to a chosen resolver). Run `named-checkconf` and `named-checkzone`. Open 53 in firewalld. Point client1 to web1 for DNS. Snapshot `p1-m4-dns`. Evidence: `evidence/m4-dns.txt`.
- [x] **M5 Private CA and HTTPS (R11, R12, R10).** Create a CA with OpenSSL (4096-bit key, 5-year certificate). Issue one server certificate with SANs for all names. Install it in NGINX, redirect 80 to 443, add sensible TLS settings (TLS 1.2+). Import the CA certificate on client1. Keep the CA key off Git. Snapshot `p1-m5-tls`. Evidence: `evidence/m5-tls.txt`.
- [x] **M6 MySQL and the dynamic site (R13, R14).** Install mysql-server (use the package your repository provides). Run the secure setup, bind to 127.0.0.1, create database `blog` and user `blog`. Install PHP-FPM and WordPress (or another small PHP app) under `/var/www/blog` as the `blog.angaspace.lan` virtual host. Allow the needed SELinux booleans (for example `httpd_can_network_connect_db`). Snapshot `p1-m6-blog`. Evidence: `evidence/m6-blog-db.txt`.
- [x] **M7 Hardening and verification (R15 to R19).** Final firewalld rules, SELinux enforcing, per-site logs, file permissions review. Write and run `scripts/verify.sh` from client1 and save the output. Tag the Git repo `p1-done-candidate`. Evidence: `evidence/m7-verify.txt`.
- [ ] **M8 Failure drills and rebuild (R20).** Do the drills in `drills.md` and record timings. Then rebuild web1 from the clean template using only `runbook.md`. Fix the runbook wherever it failed. Tag `p1-done`.

## Stretch (only after M8)
- Secondary DNS or zone transfer to client1.
- Let's Encrypt-style automation with a script that renews the private certificate.
- Log rotation tuned per site; a simple backup script for `/etc` and the database (preview of P2).
