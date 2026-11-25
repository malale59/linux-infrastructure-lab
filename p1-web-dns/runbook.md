# Runbook: P1 rebuild from scratch

Goal: someone with the clean openEuler template can rebuild web1 and client1 using only this file.

- openEuler version: openEuler 24.03 (LTS-SP3)
- Hypervisor: VirtualBox
- Date last rebuilt and tested: 2026-11-24 (M1 only)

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
## M3 NGINX front end
## M4 BIND DNS
## M5 Private CA and HTTPS
## M6 MySQL and the dynamic site
## M7 Hardening and verification
## M8 Rebuild test

## Problems and fixes
| Symptom | Cause | Fix |
| --- | --- | --- |
| | | |
