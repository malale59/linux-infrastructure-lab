# Architecture: P1

## Machines
| VM | Hostname | IP | Role | Suggested size |
| --- | --- | --- | --- | --- |
| Server | web1.angaspace.lan | 192.168.56.10 | NGINX, Apache, BIND, MySQL | 2 GB RAM, 20 GB disk, 2 CPU |
| Client | client1.angaspace.lan | 192.168.56.20 | Tests only; uses web1 as its DNS server | 1 GB RAM, 15 GB disk |

Each VM has a second NAT adapter for installing packages (or a local mirror). The lab network is 192.168.56.0/24.

## Names (zone angaspace.lan)
| Name | Type | Value | Served by |
| --- | --- | --- | --- |
| web1.angaspace.lan | A | 192.168.56.10 | n/a |
| client1.angaspace.lan | A | 192.168.56.20 | n/a |
| ns1.angaspace.lan | A | 192.168.56.10 | DNS (NS target must be an A/AAAA record, not CNAME) |
| site1.angaspace.lan | CNAME | web1.angaspace.lan | Apache (virtual host) |
| site2.angaspace.lan | CNAME | web1.angaspace.lan | Apache (virtual host) |
| blog.angaspace.lan | CNAME | web1.angaspace.lan | Apache + PHP + MySQL (WordPress) |
| docs.angaspace.lan | CNAME | web1.angaspace.lan | NGINX (static site) |
| reverse zone 56.168.192.in-addr.arpa | PTR | .10 and .20 | DNS |

## Design decision: who listens on 80 and 443
NGINX and Apache cannot both use ports 80 and 443 on one IP. So:
- NGINX listens on 80 and 443. It redirects HTTP to HTTPS, terminates TLS for every name, serves `docs.angaspace.lan` itself, and reverse-proxies the Apache sites.
- Apache listens only on 127.0.0.1:8080 and serves site1, site2 and blog as name-based virtual hosts.
- BIND listens on 53 (UDP and TCP) on 192.168.56.10 and 127.0.0.1.
- MySQL listens on 127.0.0.1:3306 only.
- SSH on 22, key-based only.

```
client1 ──DNS 53──► BIND (web1)
   │
   └──HTTPS 443──► NGINX (web1) ──► docs.angaspace.lan  (static, served by NGINX)
                         │
                         └─proxy──► Apache 127.0.0.1:8080
                                      ├─ site1.angaspace.lan
                                      ├─ site2.angaspace.lan
                                      └─ blog.angaspace.lan ──► MySQL 127.0.0.1:3306
```

## Open ports (firewalld, zone public)
22/tcp, 53/tcp, 53/udp, 80/tcp, 443/tcp. Nothing else from the network. 8080 and 3306 stay local.

## Filesystem layout
| Path | Purpose |
| --- | --- |
| /var/www/site1, /var/www/site2, /var/www/blog | Apache document roots |
| /usr/share/nginx/docs (or /var/www/docs) | NGINX static site |
| /var/named/ | Zone files |
| /etc/pki/lab-ca/ | Private CA key and certificate (key stays private, never in Git) |
| /etc/pki/tls/lab/ | Server certificates |

## Users and permissions
- `admin` (wheel): administration with sudo.
- Web content owned by `apache` (Apache sites) or `nginx` (docs), mode 755 for directories and 644 for files, no world write.
- MySQL user `blog` has rights only on database `blog`, from localhost.
