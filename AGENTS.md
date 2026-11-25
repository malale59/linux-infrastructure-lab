# AGENTS.md: instructions for the coding agent

You are helping one person (the owner) build 12 infrastructure projects in a private lab of virtual machines.
The owner is learning Huawei openEuler (HCIA/HCIP) and openGauss. The goal is the owner's skill, not just a working result.

## Current project
P1: Enterprise Web Hosting and DNS Management Server. Read, in this order:
1. `p1-web-dns/docs/charter.md`  (why and what)
2. `p1-web-dns/docs/architecture.md`  (machines, IPs, ports, names)
3. `p1-web-dns/docs/requirements.md`  (pass or fail tests that define "done")
4. `p1-web-dns/docs/milestones.md`  (the work, in order)

Work on ONE milestone at a time. Stop at the end of each milestone and wait for the owner.

## Environment
- OS: openEuler (check the exact version with `cat /etc/os-release` and note it in `p1-web-dns/runbook.md`). Use `dnf`, `systemctl`, `firewall-cmd`, `nmcli`.
- Lab network: 192.168.56.0/24, private domain `angaspace.lan`. Nothing here is on the public internet.
- Hypervisor: ask the owner if you need it. VMs: web1 (192.168.56.10, server) and client1 (192.168.56.20, tests).

## Hard rules
1. Only touch the lab VMs listed in architecture.md. Never scan, attack or change any other machine or network.
2. Before any command that changes a server (firewall, disk, SSH, network, SELinux, package removal), show the exact command, explain it in one line, and wait for the owner to approve it.
3. Never disable SELinux or the firewall to make something work. Find the right rule or label instead and record it.
4. Never put passwords, keys or tokens in files in this repo. Use `.env.example` with placeholders; real values stay on the VM.
5. Never run destructive commands (`rm -rf`, `mkfs`, `dd`, `drop database`) without explicit approval for that exact command.
6. Remind the owner to take a VM snapshot before risky steps (SSH, firewall, network changes).
7. Do not claim something works until you have run its test from requirements.md and pasted the real output into `evidence/`.

## How to work (teach while building)
- Explain each step in plain words before doing it: what, why, and what could go wrong.
- Prefer small, readable configs with comments over clever one-liners.
- After each milestone: update `runbook.md` with the exact commands that worked, in order, and save config files under `configs/` and scripts under `scripts/`.
- When something fails, show the error, explain the cause, then fix it. Add it to the "Problems and fixes" table in `runbook.md`.
- Ask the owner when a choice is theirs (names, domain, versions). Do not guess.

## Definition of done (every project)
Requirements pass; failure drill done and timed; runbook lets a stranger rebuild it; all configs/scripts/diagrams in Git; screenshots or a short recording in `evidence/`.

## Style
Plain English, short sentences. Commands in code blocks. No emoji.
