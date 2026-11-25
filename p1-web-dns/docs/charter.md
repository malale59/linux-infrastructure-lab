# Project Charter: P1 Enterprise Web Hosting and DNS Management Server

|               |                                                  |
| ------------- | ------------------------------------------------ |
| Owner         | George Robert Thobias                            |
| Start         | 2026-11-23                                       |
| Target finish | 2026-12-13 (about 2 weeks, 8 to 10 hours a week) |
| Status        | started                                          |

## 1. Problem statement
Small organizations run several websites and internal tools. Without central hosting and naming they face:
- Sites reached by IP address or hosts-file edits, which break when anything changes.
- No private names for internal services, so every user remembers numbers.
- Traffic in plain HTTP, readable by anyone on the network.
- Each site configured by hand differently, so faults are slow to find and fix.
- A single unmanaged server where one wrong edit takes every site down.

## 2. What this project solves
- One server hosts several sites, each with its own folder, permissions and logs.
- Its own DNS server gives every site a stable name (forward and reverse).
- Every site is served over HTTPS using a private certificate authority.
- A database backs one dynamic site (a blog), showing a real web, database and DNS stack.
- Only the needed ports are open, and faults can be found from logs in minutes.

## 3. Objectives
1. Host three sites: two on Apache, one on NGINX.
2. Run BIND for the private zone `angaspace.lan` with forward and reverse records.
3. Issue certificates from a private CA and serve all sites over HTTPS.
4. Run one dynamic site (WordPress or similar) backed by MySQL.
5. Restrict access with firewalld, SELinux enforcing and key-only SSH.
6. Document everything so a stranger can rebuild it.

## 4. Scope
In scope: web, DNS, TLS, database, firewall, SSH hardening, backup of configs, documentation.
Out of scope: public internet exposure, a real registered domain, load balancing (P5), monitoring (P3), full automation (P4). Those come in later projects, and this project's configs will be reused there.

## 5. Deliverables
- Working server `web1` and test client `client1`.
- All configs in `configs/`, scripts in `scripts/`.
- `runbook.md` (rebuild from scratch), `requirements.md` results, failure drill report.
- Architecture diagram and screenshots in `evidence/`.

## 6. Success criteria
Every test in `requirements.md` passes from `client1`, the failure drills are completed and timed, and the runbook is tested by rebuilding the server from the clean template at least once.

## 7. Skills practised
openEuler administration, Apache, NGINX, BIND DNS, TCP/IP, SSH, firewalld, SELinux, OpenSSL and TLS, MySQL, file permissions, Git.

## 8. Assumptions and constraints
- Lab only, on a private host-only or internal network 192.168.56.0/24.
- About 2 GB RAM for web1 and 1 GB for client1.
- openEuler repositories reachable for packages (a NAT adapter or local mirror).
- Effort: 8 to 10 hours a week.

## 9. Risks
| Risk | Effect | Response |
| --- | --- | --- |
| SELinux blocks a service | Site returns 403 or fails to start | Read the audit log, fix the label or boolean; never disable SELinux |
| Firewall or SSH change locks you out | Lose access to web1 | Keep a second session open; snapshot first |
| DNS wrong or slow | Names fail even though sites work | Test with `dig` first; check zone serial and syntax with `named-checkzone` |
| Package names differ on your openEuler version | Install fails | Search with `dnf search`; record the real names in the runbook |
| Time runs over | Later projects slip | Cut the stretch items, keep core requirements |

## 10. Sign-off
Done when all requirements pass and the owner has read and understood every configuration in the repo.
