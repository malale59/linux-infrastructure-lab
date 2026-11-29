# Runbook: P1 rebuild from scratch

Goal: someone with the clean openEuler template can rebuild web1 and client1 using only this file.

- openEuler version: openEuler 24.03 (LTS-SP3)
- Hypervisor: VirtualBox
- Date last rebuilt and tested: 2026-11-28 (M1, M2, M3, M4, M5, M6)

## 0. Prerequisites
- Clean template VM (updated, admin user, key-based SSH). Snapshot name: template-clean. Base VM used: `openTesting`.
- Lab network 192.168.56.0/24 (VirtualBox host-only, DHCP off, host 192.168.56.1).
- Each VM has Adapter 1 = NAT (packages) and Adapter 2 = Host-only (lab).

## M1 Base setup

### 1. Clone VMs in VirtualBox
- Clone `openTesting` to `web1` (Full clone, generate new MAC addresses).
- Clone `openTesting` to `client1` (Full clone, generate new MAC addresses).
- On both VMs: Adapter 1 = NAT, Adapter 2 = Host-only (`vboxnet0` / 192.168.56.0/24).

### 2. web1 hostname and timezone
Run on web1:

```bash
cat /etc/os-release
sudo hostnamectl set-hostname web1.angaspace.lan
sudo timedatectl set-timezone Africa/Dar_es_Salaam
hostname
timedatectl
```

### 3. web1 fixed lab IP
Run on web1 (lab interface was `enp0s8`; check with `nmcli device status` and `ip -4 a` first):

```bash
nmcli device status
ip -4 a
sudo nmcli con add type ethernet ifname enp0s8 con-name lab ipv4.addresses 192.168.56.10/24 ipv4.method manual ipv4.gateway "" ipv4.dns "" connection.autoconnect yes
sudo nmcli con up lab
nmcli device status
ip -4 a show enp0s8
```

### 4. client1 hostname, timezone, and fixed lab IP
Run on client1:

```bash
sudo hostnamectl set-hostname client1.angaspace.lan
sudo timedatectl set-timezone Africa/Dar_es_Salaam
hostname
timedatectl

nmcli device status
ip -4 a
sudo nmcli con add type ethernet ifname enp0s8 con-name lab ipv4.addresses 192.168.56.20/24 ipv4.method manual ipv4.gateway "" ipv4.dns "" connection.autoconnect yes
sudo nmcli con up lab
nmcli device status
ip -4 a show enp0s8
```

### 5. Temporary local name resolution (until M4 DNS)
Run on both web1 and client1:

```bash
echo "192.168.56.10 web1.angaspace.lan web1" | sudo tee -a /etc/hosts
echo "192.168.56.20 client1.angaspace.lan client1" | sudo tee -a /etc/hosts
getent hosts web1.angaspace.lan
getent hosts client1.angaspace.lan
```

### 6. Create admin user on web1
Run on web1:

```bash
id admin
sudo useradd -m -s /bin/bash -G wheel admin
sudo passwd admin   # set interactively; do not store in Git
id admin
```

### 7. SSH key from client1 to web1
Run on client1:

```bash
ls -la ~/.ssh
ssh-keygen -t ed25519 -C "malale@client1"
ssh-copy-id admin@web1.angaspace.lan
ssh admin@web1.angaspace.lan hostname
```

Confirm the last command prints `web1.angaspace.lan` without a password before continuing.

### 8. Harden SSH on web1
Keep web1 VirtualBox console open before reloading sshd. Run on web1:

```bash
sudo mkdir -p /etc/ssh/sshd_config.d
printf '%s\n' 'PermitRootLogin no' 'PasswordAuthentication no' 'PubkeyAuthentication yes' | sudo tee /etc/ssh/sshd_config.d/99-hardening.conf
sudo cat /etc/ssh/sshd_config.d/99-hardening.conf
sudo sshd -t && echo "sshd config OK"
sudo systemctl reload sshd
```

### 9. Verify M1 (R1, R2, R3)
On web1:

```bash
hostname; echo "---"; ip -4 a; echo "---"; timedatectl
```

On client1 (new terminal, keep old session open until pass):

```bash
ssh admin@web1.angaspace.lan hostname
ssh -o PubkeyAuthentication=no -o PreferredAuthentications=password -o BatchMode=yes admin@web1.angaspace.lan
ssh -o BatchMode=yes root@web1.angaspace.lan
```

Expected: R1 shows `web1.angaspace.lan`, `192.168.56.10`, `Africa/Dar_es_Salaam`; R2 key login works and password login refused; R3 root login refused. Evidence saved in `evidence/m1-r1-r2-r3.txt`.

### 10. Snapshot
Take VirtualBox snapshots: `p1-m1-base` for web1 and client1 (after verification passes).

## M2 Apache virtual hosts

### 1. Install httpd (if needed)
```bash
sudo dnf install -y httpd
rpm -q httpd
httpd -v
```

### 2. Make Apache listen on localhost only
```bash
sudo cp /etc/httpd/conf/httpd.conf /etc/httpd/conf/httpd.conf.bak.m2
sudo sed -i 's/^Listen 80$/Listen 127.0.0.1:8080/' /etc/httpd/conf/httpd.conf
grep '^Listen' /etc/httpd/conf/httpd.conf
```
Expected: `Listen 127.0.0.1:8080`

### 3. Create site folders and pages
```bash
sudo mkdir -p /var/www/site1 /var/www/site2
# Place site1/index.html and site2/index.html (see configs/web1/www/)
sudo chown -R apache:apache /var/www/site1 /var/www/site2
sudo find /var/www/site1 /var/www/site2 -type d -exec chmod 755 {} \;
sudo find /var/www/site1 /var/www/site2 -type f -exec chmod 644 {} \;
ls -ld /var/www/site1 /var/www/site2
ls -l /var/www/site1/index.html /var/www/site2/index.html
```

### 4. Add vhost config
Create `/etc/httpd/conf.d/angaspace-sites.conf` (see `configs/web1/angaspace-sites.conf`) with two VirtualHosts on `127.0.0.1:8080`: `site1.angaspace.lan` -> `/var/www/site1`, `site2.angaspace.lan` -> `/var/www/site2`, separate error/access logs, `Require all granted`, `Options -Indexes`.

### 5. Test, check SELinux, start
```bash
sudo apachectl configtest
getenforce
ls -Zd /var/www/site1 /var/www/site2
ls -Z /var/www/site1/index.html /var/www/site2/index.html
# If labels wrong: sudo restorecon -Rv /var/www/site1 /var/www/site2
sudo systemctl enable --now httpd
sudo systemctl status httpd --no-pager -l
sudo ss -ltnp | grep ':8080'
```

### 6. Verify M2 (local)
```bash
curl -s -H "Host: site1.angaspace.lan" http://127.0.0.1:8080 | grep -E '<title>|site1.angaspace.lan' | head -5
curl -s -H "Host: site2.angaspace.lan" http://127.0.0.1:8080 | grep -E '<title>|site2.angaspace.lan' | head -5
```
Evidence: `evidence/m2-apache-vhosts.txt`. Snapshot: `p1-m2-apache`.

## M3 NGINX front end

### 1. Install NGINX
```bash
sudo dnf install -y nginx
rpm -q nginx
nginx -v
```

### 2. Create docs static site
```bash
sudo mkdir -p /var/www/docs
# Place docs index.html (see configs/web1/www/docs/index.html)
sudo chown -R nginx:nginx /var/www/docs
sudo find /var/www/docs -type d -exec chmod 755 {} \;
sudo find /var/www/docs -type f -exec chmod 644 {} \;
```

### 3. Check existing NGINX config
```bash
ls -la /etc/nginx/conf.d/
sudo grep -Rsn "listen" /etc/nginx/nginx.conf /etc/nginx/conf.d 2>/dev/null | head -30
sudo cat /etc/nginx/conf.d/vhost.conf
```

### 4. Replace vhost config
Backup and write `/etc/nginx/conf.d/vhost.conf` (see `configs/web1/nginx-angaspace.conf`). It serves `docs.angaspace.lan` from `/var/www/docs` and proxies `site1.angaspace.lan` and `site2.angaspace.lan` to `http://127.0.0.1:8080` with Host/X-Forwarded headers.

```bash
sudo cp /etc/nginx/conf.d/vhost.conf /etc/nginx/conf.d/vhost.conf.bak.m3
# write new config
sudo nginx -t
```

### 5. SELinux/firewall checks and start
```bash
ls -Zd /var/www/docs /var/www/docs/index.html
getsebool httpd_can_network_connect httpd_can_network_relay
sudo firewall-cmd --state
sudo firewall-cmd --list-all
sudo ss -ltnp | grep ':80 '
sudo systemctl enable --now nginx
sudo systemctl status nginx --no-pager -l
sudo ss -ltnp | grep ':80 '
```
Note: 81/tcp and 82/tcp were present in firewalld; clean up in M7.

### 6. Verify M3 (HTTP only)
```bash
curl -s http://127.0.0.1 -H "Host: docs.angaspace.lan" | grep -E '<title>|docs.angaspace.lan' | head -5
curl -s http://127.0.0.1 -H "Host: site1.angaspace.lan" | grep -E '<title>|site1.angaspace.lan' | head -5
curl -s http://127.0.0.1 -H "Host: site2.angaspace.lan" | grep -E '<title>|site2.angaspace.lan' | head -5
```
Evidence: `evidence/m3-nginx-front-end.txt`. Snapshot: `p1-m3-nginx`.

## M4 BIND DNS

### 1. Install BIND
```bash
sudo dnf install -y bind bind-utils
rpm -q bind bind-utils
named -v
```

### 2. Configure /etc/named.conf
Backup and write `configs/web1/named.conf`. Key settings: listen on 127.0.0.1 and 192.168.56.10; allow-query localhost + 192.168.56.0/24; recursion no; dnssec-validation no; forward zone angaspace.lan; reverse zone 56.168.192.in-addr.arpa.

```bash
sudo cp /etc/named.conf /etc/named.conf.bak.m4
# write new config
sudo named-checkconf /etc/named.conf
```

### 3. Create zone files
Create `/var/named/angaspace.lan.zone` and `/var/named/56.168.192.in-addr.arpa.zone` (see `configs/web1/`). Note: ns1 must be an A record, not CNAME, because it is used as NS target.

```bash
sudo chown root:named /var/named/angaspace.lan.zone /var/named/56.168.192.in-addr.arpa.zone
sudo chmod 640 /var/named/angaspace.lan.zone /var/named/56.168.192.in-addr.arpa.zone
sudo named-checkzone angaspace.lan /var/named/angaspace.lan.zone
sudo named-checkzone 56.168.192.in-addr.arpa /var/named/56.168.192.in-addr.arpa.zone
```

### 4. Firewall and service
```bash
sudo firewall-cmd --permanent --add-service=dns
sudo firewall-cmd --reload
sudo firewall-cmd --list-all
sudo systemctl enable --now named
sudo systemctl status named --no-pager -l
sudo ss -ltnup | grep ':53 '
```

### 5. Point client1 DNS to web1
On client1:
```bash
nmcli con show
sudo nmcli con mod lab ipv4.dns "192.168.56.10" ipv4.ignore-auto-dns yes
sudo nmcli con mod enp0s3 ipv4.ignore-auto-dns yes
sudo nmcli con up lab
sudo nmcli con up enp0s3
cat /etc/resolv.conf
```
Note: BIND recursion is off, so client1 will not resolve internet names through web1.

### 6. Verify R4-R7
On web1/client1:
```bash
for n in web1 ns1 site1 site2 blog docs; do echo "=== $n ==="; dig +short $n.angaspace.lan @192.168.56.10; done
dig +short -x 192.168.56.10 @192.168.56.10
dig +short -x 192.168.56.20 @192.168.56.10
sudo named-checkzone angaspace.lan /var/named/angaspace.lan.zone
sudo named-checkzone 56.168.192.in-addr.arpa /var/named/56.168.192.in-addr.arpa.zone
```
On client1: `ping -c1 site1.angaspace.lan` should resolve without naming the server. Evidence: `evidence/m4-dns.txt`. Snapshot: `p1-m4-dns`.

## M5 Private CA and HTTPS

### 1. Create CA (web1)
```bash
sudo mkdir -p /etc/pki/lab-ca/{certs,crl,newcerts,private}
sudo chmod 700 /etc/pki/lab-ca/private
sudo openssl genrsa -out /etc/pki/lab-ca/private/ca.key.pem 4096
sudo chmod 400 /etc/pki/lab-ca/private/ca.key.pem
sudo openssl req -x509 -new -nodes -key /etc/pki/lab-ca/private/ca.key.pem -sha256 -days 1825 \
  -out /etc/pki/lab-ca/certs/ca.cert.pem -subj "/C=TZ/O=AngaSpace Lab/CN=AngaSpace Lab Root CA"
sudo chmod 444 /etc/pki/lab-ca/certs/ca.cert.pem
```
**CA private key stays off Git.**

### 2. Server key and CSR with SANs
Create `/etc/pki/tls/lab/web1-san.cnf` (see `configs/web1/web1-san.cnf`) with SANs for web1,site1,site2,blog,docs,ns1.angaspace.lan.
```bash
sudo mkdir -p /etc/pki/tls/lab
sudo openssl genrsa -out /etc/pki/tls/lab/web1.key.pem 4096
sudo chmod 400 /etc/pki/tls/lab/web1.key.pem
sudo openssl req -new -key /etc/pki/tls/lab/web1.key.pem -out /etc/pki/tls/lab/web1.csr.pem -config /etc/pki/tls/lab/web1-san.cnf
```

### 3. Sign server cert
Create `configs/web1/web1-ext.cnf`-style ext file on server and sign:
```bash
sudo openssl x509 -req -in /etc/pki/tls/lab/web1.csr.pem \
  -CA /etc/pki/lab-ca/certs/ca.cert.pem -CAkey /etc/pki/lab-ca/private/ca.key.pem \
  -CAcreateserial -out /etc/pki/tls/lab/web1.cert.pem -days 365 -sha256 \
  -extfile /etc/pki/tls/lab/web1-ext.cnf
sudo chmod 444 /etc/pki/tls/lab/web1.cert.pem
```

### 4. NGINX HTTPS + redirect
Backup and replace `/etc/nginx/conf.d/vhost.conf` with `configs/web1/nginx-angaspace-m5.conf`. HTTP 80 redirects to HTTPS; 443 serves docs and proxies site1/site2 to Apache 127.0.0.1:8080. TLS 1.2+.
```bash
sudo nginx -t
sudo firewall-cmd --permanent --add-service=https
sudo firewall-cmd --reload
```

### 5. 443 conflict fix
If Apache ssl.conf takes 443, disable it and restart services:
```bash
sudo mv /etc/httpd/conf.d/ssl.conf /etc/httpd/conf.d/ssl.conf.bak.m5
sudo apachectl configtest
sudo systemctl restart httpd
sudo systemctl reload nginx
sudo ss -ltnp | grep -E ':80|:443|:8080'
```

### 6. Web1 name resolution fix
Ensure /etc/hosts has correct lab names: `192.168.56.10 web1.angaspace.lan web1` and `192.168.56.10 site1.angaspace.lan site2.angaspace.lan blog.angaspace.lan docs.angaspace.lan ns1.angaspace.lan`.

### 7. Import CA on client1 (R11)
```bash
scp admin@web1.angaspace.lan:/etc/pki/lab-ca/certs/ca.cert.pem /tmp/angaspace-lab-ca.crt
sudo cp /tmp/angaspace-lab-ca.crt /etc/pki/ca-trust/source/anchors/angaspace-lab-ca.crt
sudo update-ca-trust
curl -s https://site1.angaspace.lan | grep -E '<title>|Linux Infrastructure Lab' | head -3
curl -sI http://site1.angaspace.lan | grep -iE '^HTTP|^Location'
```

Evidence: `evidence/m5-tls.txt`. Snapshot: `p1-m5-tls`.

## M6 MySQL and the dynamic site

### 1. Install/check packages
```bash
rpm -q mysql-server php-fpm php-mysqlnd
```

### 2. Bind MySQL to localhost (R14)
Create `/etc/my.cnf.d/bind-local.cnf`:
```ini
[mysqld]
bind-address = 127.0.0.1
mysqlx-bind-address = 127.0.0.1
```
Then restart and verify:
```bash
sudo systemctl restart mysqld
sudo ss -ltnp | grep 3306
```

### 3. MySQL root password recovery (if needed)
`MYSQLD_OPTS` may be ignored by systemd unit. Use a temporary systemd override with `--skip-grant-tables --skip-networking`, reset root password, then remove override and restart normally. See Problems and fixes.

### 4. Create blog DB and user
```sql
CREATE DATABASE blog CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE USER 'blog'@'localhost' IDENTIFIED BY '...';
GRANT ALL PRIVILEGES ON blog.* TO 'blog'@'localhost';
FLUSH PRIVILEGES;
```

### 5. Blog app files
- `/var/www/blog/index.php` (simple PHP+PDO app)
- `/var/www/blog/config.php` (real DB password on server only; repo has `config.php.template`)
```bash
sudo chown -R apache:apache /var/www/blog
sudo find /var/www/blog -type d -exec chmod 755 {} \;
sudo find /var/www/blog -type f -exec chmod 640 {} \;
```

### 6. Apache vhost and PHP-FPM
Add blog vhost to `configs/web1/angaspace-sites-m6.conf`. Replace mod_php-style php.conf with PHP-FPM handler (`configs/web1/php.conf`).
```bash
sudo apachectl configtest
sudo systemctl reload httpd
```

### 7. NGINX proxy for blog
Add `blog.angaspace.lan` to HTTP redirect and HTTPS proxy in `configs/web1/nginx-angaspace-m6.conf`.
```bash
sudo nginx -t
sudo systemctl reload nginx
```

### 8. SELinux
```bash
getsebool httpd_can_network_connect_db
sudo setsebool -P httpd_can_network_connect_db on   # if needed
```

### 9. Verify R13/R14
Client1:
```bash
curl -sk -X POST -d "title=M6+Test+Post&body=This+post+should+persist+after+reload" https://blog.angaspace.lan -o /dev/null -w "%{http_code}\n"
curl -sk https://blog.angaspace.lan | grep -E 'M6 Test Post|should persist'
timeout 2 bash -c '</dev/tcp/192.168.56.10/3306' && echo OPEN || echo CLOSED_OR_FILTERED
```
Evidence: `evidence/m6-blog-db.txt`. Snapshot: `p1-m6-blog`.

## M7 Hardening and verification

### 1. Firewall cleanup (R15/R17)
Removed leftover 81/82/tcp:
```bash
sudo firewall-cmd --permanent --remove-port=81/tcp --remove-port=82/tcp
sudo firewall-cmd --reload
sudo firewall-cmd --list-all
```

### 2. SELinux and logs (R16/R18)
- `getenforce` = Enforcing.
- Per-site logs present: `/var/log/httpd/site1-*, site2-*, blog-*` and `/var/log/nginx/access.log,error.log`.

### 3. verify.sh (client1)
Updated `scripts/verify.sh` (no eval, DNS expected IP, HTTP checks before diff, all SANs, SSH refusal detection). Copied to client1 and ran:
```bash
bash ~/verify.sh
```
Result: Passed 17, Failed 0. Evidence: `evidence/m7-verify.txt`.

### 4. Git
R19 requires configs saved in Git and milestone commits. Tag `p1-done-candidate` after M7 commit (owner action).

## M8 Rebuild test

## Problems and fixes
| Symptom | Cause | Fix |
| --- | --- | --- |
| `sudo mysql -u root -p` access denied; no temp password in `/var/log/mysqld.log` | MySQL root password unknown. `MYSQLD_OPTS` env var was ignored because openEuler mysqld systemd unit hardcodes `ExecStart`. | Stop mysqld, add systemd override with `ExecStart=` cleared and `mysqld --skip-grant-tables --skip-networking`, `daemon-reload`, start, `FLUSH PRIVILEGES; ALTER USER 'root'@'localhost' IDENTIFIED BY ...;`, then remove override, daemon-reload, start normally, test login. Never leave skip-grant-tables enabled. |
| Blog page shows raw `<?php ... ?>` | Apache php.conf was mod_php-style; PHP-FPM was running but Apache had no active PHP-FPM handler. | Replace php.conf with PHP-FPM proxy handler (`SetHandler "proxy:unix:/run/php-fpm/www.sock|fcgi://localhost"`), ensure proxy_fcgi loaded, configtest, reload httpd. |
| verify.sh on client1 fails R6/R8-R12 with "Could not resolve host", R2/R3 fail unexpectedly | client1 `/etc/resolv.conf` reverted to public DNS first (8.8.8.8/1.1.1.1), causing NXDOMAIN for private `angaspace.lan`; stale SSH host key caused `Host key verification failed`. | Restore NM DNS: `nmcli con mod lab ipv4.dns 192.168.56.10 ipv4.ignore-auto-dns yes`, clear enp0s3 DNS, re-up connections; remove stale keys with `ssh-keygen -R`; accept new key with `ssh -o StrictHostKeyChecking=accept-new ...`; rerun verify.sh. |
