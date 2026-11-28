



Anga Space Hosting Engine


Project One — extension and implementation specification
Version 1.0 | Proposed scope for owner approval | OpenCode engineering handoff
Mission: preserve the private enterprise web/DNS lab and evolve its verified components into a secure, reproducible, publicly accessible hosting engine. Developers should deploy applications with minimal commands, use domains they own, and receive trusted HTTPS, isolation, secrets management, recovery and actionable diagnostics by default.


Instruction to OpenCode
Read this specification and the live repository before making changes. Treat it as an additive proposal, not permission to change live systems. Preserve all original requirements, milestones, evidence, teaching workflow and configurations. First produce a repository gap analysis, a proposed documentation diff, a dependency plan and questions for the owner. Stop for approval. Then work one milestone at a time; never implement the entire roadmap in one uncontrolled pass.


Release boundaries


P1 Core: original M1–M8, private lab, tag p1-done only after all original tests and drills pass.


P1 Engine: M9 onward, reusable automation and CLI, first tested public single-server release. Keep lab and public profiles separate.


Future: P2 backup depth, P3 monitoring depth, P4 fleet automation, P5 high availability, P6 database failover and later projects remain distinct. Reuse interfaces rather than duplicate them.


Source basis and status
Sources: infra-projects.zip (AGENTS.md; p1-web-dns charter, architecture, requirements, milestones, drills, runbook, configs and verify.sh); Anga Space Business Blueprint, November 2026, pp. 1–5. The blueprint proposes managed cloud/DevSecOps services first, AWS first for client work, reusable Terraform blueprints and a platform only after demand is proven. This extension is an internal engineering prototype, not a promise of commercial readiness.
No live VM, VPS, domain, repository release or customer account has been verified or modified. The archive is a snapshot; reconcile against the current checkout. All new milestones, technologies and thresholds below are proposed, not completed.




1 / Preserve the original project
Original scope explicitly excludes public exposure, registered domains, load balancing, monitoring and full automation. Obtain owner approval to amend the charter and AGENTS.md with a separate extension scope; do not silently override the lab-only restriction.


M1 Base setup — R1–R3; fixed IP, hostname, timezone, key-only SSH; recorded complete.


M2 Apache virtual hosts — R8 partly; localhost:8080, site1/site2; recorded complete.


M3 NGINX front end — R9/R10 partly; docs and reverse proxy; recorded complete.


M4 BIND DNS — R4–R7; forward/reverse zones; recorded complete.


M5 Private CA and HTTPS — R10–R12; SANs and trusted client CA; recorded complete.


M6 MySQL and dynamic site — R13/R14; PHP-FPM, WordPress or small PHP app, blog DB/user, local bind; pending in archive.


M7 Hardening and verification — R15–R19; ports, SELinux, logs, permissions, verify.sh, p1-done-candidate; pending.


M8 Failure drills and rebuild — R20; D1–D7 timed, fresh template rebuild, p1-done; pending.


Reconciliation before extension
R8/R9 remain partial in results; rerun HTTPS checks. R13–R20 need evidence. Architecture lists ns1 as CNAME while runbook correctly requires an address record for the NS target; reconcile with owner. Verify root README status against milestone evidence. Check verify.sh for false positives: DNS must match expected IP, HTTP must succeed before comparing content, SAN test must check every required name, SSH negative tests must distinguish refusal from network failure. Remove eval where practical; keep original requirement IDs and add tests, not weaker replacements.
Keep web1 192.168.56.10, client1 192.168.56.20, private angaspace.lan, NGINX 80/443, Apache loopback 8080, BIND lab-only 53, MySQL loopback 3306. Preserve original private CA and never expose its key. D1–D7 remain lab-only drills. Retain snapshots, evidence, runbook and commits per milestone.




2 / Target architecture and environments


Deployment profiles
lab-native: existing openEuler services and private DNS/CA. public-single: dedicated internet-reachable VPS or cloud VM with a supported OS, NGINX ingress, isolated application workloads, private data services, public DNS and ACME. Start with openEuler if supported by provider and runtime; otherwise propose a documented supported Linux adapter (e.g. Ubuntu LTS) for owner approval. Do not claim compatibility without testing.
A VPS is rented compute, not a domain registrar or DNS service. Obtain a stable public IP, provider firewall, SSH key, recovery console and budget approval. Suggested starting test size: 2–4 vCPU, 4–8 GB RAM, 40–80 GB SSD; measure actual workload needs. No public exposure of the existing lab VM. AWS EC2 is a later or optional provider implementation consistent with the business blueprint.
Developer CLI / CI  -- authenticated SSH -->  VPS management
Internet client --> public DNS --> NGINX :443 --> app runtime
                                           |--> private database
                                           |--> persistent volumes
Operator --> restricted management          |--> encrypted offsite backup
External probe --> HTTPS health endpoint --> alerts


Architecture choices


Use Python/Typer CLI and Ansible roles with Jinja2 templates as proposed defaults; record ADRs before adopting. Terraform is optional for creating cloud resources, not required to configure an existing VPS.


Keep NGINX as ingress; retain Apache/PHP native lab behavior. Public profile uses isolated containers (prefer rootless Podman if verified; Docker alternative with explicit privilege review). Do not require Apache for every runtime. No public database, container socket or internal management port.


Separate local CLI, privileged provisioning, runtime identity and deployment state. Use SSH with verified host keys and narrowly scoped sudo or a controlled helper; no unrestricted remote root execution for developers.


Single VPS is a single failure domain. Document capacity, maintenance windows and recovery. No high-availability or zero-downtime claims; later P5/P6 handle redundancy.




3 / Milestones M9–M14: engine foundation


M9 — Baseline and design contract
After M8, freeze original evidence and tag. Add extension charter, ADRs, threat model, profile matrix, state model, new requirements and test plan. Acceptance: owner approves diff; all R1–R20 remain intact; no live public changes.


M10 — Reproducible infrastructure
Create Ansible roles for base, SSH, firewall, SELinux, NGINX, Apache, DNS, TLS, DB and verification. Parameterize addresses, ports and paths. Check syntax before reload, back up managed files, avoid overwriting unmanaged files. Acceptance: clean lab clone builds, second run makes no unintended changes, original tests pass, failure is recoverable.


M11 — CLI and secure distribution
Implement versioned CLI, init, doctor, plan, status and help. Package signed release artifacts, checksum manifest, dependency locks and release CI. Acceptance: fresh supported machine installs verified CLI; tampered artifact rejected; unsupported OS and conflicting ports fail safely; offline dependency error is actionable.


M12 — Application deployment and isolation
Support static and PHP/MySQL lab demos; public profile supports static and explicit OCI image/Dockerfile or approved build template. Per-app identity, network, limits and storage. Acceptance: two apps deploy independently; failed build does not alter active release; isolation tests pass.


M13 — Lifecycle and developer workflow
Implement list, logs, update, rollback, restart, remove, domain, secrets and health commands. Add manifest validation, deployment locks, structured output and CI integration. Acceptance: deploy from local path and pinned Git revision/image; update and rollback preserve routing and data; deletion needs confirmation.


M14 — Public VPS staging
Provision owner-approved dedicated VPS using public profile. Validate provider firewall, host firewall, SSH access, DNS reachability and external HTTPS prerequisites. Acceptance: only approved ports reachable, console recovery verified, lab regression passes; public staging uses non-sensitive demo data.




4 / Milestones M15–M21: public release


M15 — Custom domains and public DNS
Support customer-managed DNS and optional provider API adapter. Verify ownership, resolve public records and reject collisions. Acceptance: two independently owned/authorized hostnames route correctly from external network; wrong DNS and unverified domains fail closed.


M16 — Trusted HTTPS lifecycle
ACME staging then production, automatic renewal, expiry alerts, safe reload and certificate cleanup. Acceptance: normal browser and curl without -k trust each public hostname; simulated renewal and failure alerts work.


M17 — Secrets and security gates
Scoped credentials, encrypted secret storage, runtime injection, rotation, supply-chain scanning, tenant boundary tests, audit trail and incident runbook. Acceptance: no secret in Git/logs/artifacts; cross-app access denied; security findings triaged before release.


M18 — Backup and disaster recovery
App data, DB, platform state and configuration backups to encrypted offsite destination. Acceptance: restore to clean staging VPS, verify application data and measure RPO/RTO; retention and deletion documented.


M19 — Reliability and operations
Health checks, restart policy, resource limits, log rotation, external uptime, alerts, patch and maintenance procedures. Acceptance: reboot recovery, bad release rollback, disk pressure and service failure drills; measured recovery and alert delivery.


M20 — End-to-end public acceptance
Independent tester installs from release, deploys sample apps, binds custom domain, verifies TLS, updates, rolls back, restores backup and removes app. Security regression and evidence review. No unresolved critical security defects.


M21 — Hosting Engine v1.0 release
Publish signed versioned artifacts, installation guide, operator guide, compatibility matrix, limitations, demo recording, release notes and support policy. Tag engine separately (e.g. hosting-v1.0.0). Owner signs off; paid pilots require separate operational/legal approval.




5 / Installation and internet distribution
The command angaspace init is not available on a clean server until the CLI is installed. Distribute the CLI through an owner-controlled release repository (e.g. GitHub Releases), optionally a signed RPM or package repository later. Do not invent a live URL, package or signing key.
# Illustrative workflow; placeholders, not runnable release URLs
# 1. Download versioned artifact + signed manifest from official release
# 2. Verify signature against independently trusted release public key
# 3. Verify SHA-256 checksum; install verified CLI
angaspace init --profile public-single --host admin@VPS
angaspace doctor --host admin@VPS
init loads versioned automation bundled with the CLI or fetches a signed compatible bundle. It detects OS/architecture, checks resources, DNS, internet connectivity, ports and privileges, presents a plan, then installs dependencies from trusted signed OS repositories. It pulls approved OCI images by digest from trusted registries, validates config, starts services and runs health checks. It records versions and state. No silent upgrade of unrelated packages.


Distribution and update security


Release CI: protected branches, reviewed changes, pinned actions/dependencies, tests, SBOM, vulnerability scan, signed artifacts and provenance. Store signing credentials outside source; document rotation and revocation.


Verify signatures before privileged execution. Avoid curl | sudo bash. TLS alone is not artifact integrity. Never disable package signature checks; fail closed on mismatch. Cache verified artifacts for repeatability and optional offline installation.


Separate CLI upgrade from server upgrade. Use version compatibility checks, explicit plan, backup, maintenance approval and rollback; prevent downgrade to known vulnerable versions. Document supported release channels and end-of-life.


No public distribution until repository ownership, licensing, release permissions and trusted signing mechanism are confirmed. The archive has a LICENSE; review it before release.


Preflight and recovery
Detect existing services and unmanaged configurations; refuse unsafe adoption. Preserve SSH access, verify host keys, keep recovery console and snapshots. Journal steps with redacted logs, use locks, stage changes atomically, and resume or roll back after interruption. Never overwrite an existing installation blindly.




6 / Developer experience and command contract
angaspace init --profile public-single --host admin@VPS
angaspace deploy ./my-app --name my-app --domain app.example.com
angaspace domain status my-app
angaspace status my-app
angaspace logs my-app --tail 100
angaspace secrets set my-app DATABASE_URL   # secure prompt/stdin
angaspace update my-app --ref COMMIT
angaspace rollback my-app --release RELEASE_ID
angaspace backup create my-app
angaspace restore my-app --backup BACKUP_ID --target staging
angaspace doctor
angaspace remove my-app --plan
Commands are proposed interfaces, not existing features. Support --help, --version, --dry-run/plan where meaningful, --json, nonzero exit codes, explicit target context, and noninteractive CI mode with scoped authorization. No secret values in arguments, history or JSON output. Require confirmation for destructive operations and production changes; CI approval gates must be explicit.


Application manifest
name: my-app
runtime: container
source: ./my-app
port: 8080
healthcheck: /health
domains: [app.example.com]
resources: {cpu: 1, memory: 512Mi}
secrets: [DATABASE_URL]
volumes: []
Illustrative schema: version it, validate strictly, reject path traversal, shell injection, invalid hostnames and arbitrary privileged settings. Source can be local directory, pinned Git commit or immutable image digest. Use read-only deploy keys for private Git; no secrets in build context. Framework detection may suggest a template, but ambiguous builds require explicit selection. Do not execute arbitrary build scripts on host.


Deployment transaction
Validate source and domain → check quota → build in isolated worker → scan artifact → provision scoped DB/secrets if requested → start candidate → health check → validate ingress config → switch routing atomically → verify externally → record release. On failure preserve last healthy release and clean only candidate resources. Database migrations need explicit plan and backup; application rollback cannot guarantee schema rollback.




7 / Public DNS and certificate lifecycle


Bring your own domain
Customer registers or already owns a domain at any registrar. Default: keep authoritative DNS with customer provider (e.g. Cloudflare, Route 53 or registrar). CLI prints exact A record to stable VPS IPv4, AAAA only when IPv6 is configured and tested, or CNAME for eligible subdomains. Apex CNAME is generally not valid; use A/AAAA or provider-supported alias/flattening. Do not change unrelated MX/TXT/NS records.
For managed service onboarding, require proof of authorization and unique TXT challenge or equivalent domain control verification before claiming a hostname. Check authoritative and public recursive answers, TTL, conflicting records, CAA and proxy/CDN behavior. Handle IDNA safely, domain collisions, stale records and removal. Optional provider API integration uses zone-scoped tokens, dry-run and explicit approval. Do not require transferring domains to Anga Space.
BIND remains private for lab. Public authoritative DNS hosting is optional future work requiring delegated zones, redundant nameservers, TCP/UDP 53, restricted transfers, DNSSEC operations and no open recursion. Do not expose the lab resolver or force customer traffic through it.


Trusted certificates
Use an ACME client such as Certbot with Let’s Encrypt, subject to supported OS and package verification. HTTP-01 requires public DNS and port 80 challenge reachability; DNS-01 uses scoped TXT updates and is needed for wildcard certificates. Start with staging to avoid production rate limits. Keep challenge paths reachable while redirecting other HTTP traffic to HTTPS.
Use per-domain certificates, TLS 1.2+, secure key permissions, automated renewal timer and expiry alerts. Validate config before reload, preserve working cert if renewal fails, test renewal dry-run and verify full chain and hostname from outside. Never bypass certificate verification. Enable HSTS only after stable HTTPS; avoid preload/includeSubDomains without owner consent. No public certificates for .lan; private CA stays in lab.


Public network policy
Expose 80/443; restrict SSH to approved admin IP/VPN where practical. Provider firewall plus host firewall; verify IPv4 and IPv6. No public 3306, 8080, DNS 53 (unless explicitly delegated authoritative service), management API or runtime socket. Default unknown Host/SNI must not route to another customer app.




8 / Security architecture and isolation
Threat model: hostile app source, compromised dependencies, malicious tenant, leaked credentials, DNS takeover, unauthorized deploy, resource exhaustion, vulnerable host and operator error. Treat every customer workload as untrusted. Security defaults must not depend on user expertise.


Run workloads as non-root; separate identities, networks, volumes and DB users. Rootless containers where supported; no privileged mode, host networking, host PID, runtime socket mounts or arbitrary host paths. Drop capabilities, use seccomp and SELinux enforcing, read-only root filesystem where compatible, writable scoped volumes only.


Containers share the host kernel and are not a strong boundary for hostile unrelated tenants. Initial public release is single organization/trusted workloads per VPS. Use separate VPS/VM per customer trust boundary until stronger isolation and independent review are proven.


Enforce CPU, RAM, PID, disk and build time limits; rate limit ingress, cap uploads and timeouts. Restrict egress and cloud metadata access where feasible; avoid exposing internal networks to builds.


Secrets: encrypted at rest with key stored separately (e.g. SOPS/age for operator-managed configuration or a reviewed secret store); inject only at runtime via restricted files or runtime secrets. No plaintext in Git, images, logs, CLI arguments, backups without encryption or generated evidence. Rotate/revoke credentials; test recovery of keys separately.


Authentication: SSH key-only, verified host keys, least privilege, named operators, MFA on provider/Git/DNS accounts. Separate operator and deploy roles; CI token scoped to app/environment. Record who changed what, when, target and outcome; redact sensitive values.


Secure ingress: validate Host and forwarded headers, prevent cross-app routing, use safe defaults, rate limits and request bounds. Application owners remain responsible for app-level authentication, authorization, CSRF and data handling.


Supply chain: scan OS/packages, images, dependencies and secrets; SBOM per release; pin artifacts; isolate builds. Block critical exploitable findings and document time-limited exceptions with owner approval. Patch and retest; no disabling SELinux/firewall.




9 / Data protection and operational reliability


Backup and restore
Back up persistent app volumes, consistent DB dumps/snapshots, deployment state, config and required certificate/account metadata. Use encrypted offsite storage with separate scoped credentials, integrity checks, retention and restore testing. Do not rely on VPS snapshots alone. Protect backup keys separately; include deletion/retention policy and customer consent. Use database-consistent procedures rather than copying live data files blindly.
Proposed initial targets for demo: daily backups, RPO ≤24 hours, RTO ≤4 hours on a replacement VPS; measure and report actual results. Example retention 7 daily + 4 weekly, subject to cost and customer approval. Restore to isolated staging first; verify data, domain routing and health. Never overwrite live data without explicit approval.


Reliability and monitoring
Use systemd/runtime restart policies, readiness and liveness checks, bounded retries, timeouts, deployment locks and atomic routing. External HTTPS probes, CPU/RAM/disk, DB health, certificate expiry, backup age and error rates; send actionable alerts to owner-approved channel. Structured per-app logs, retention and redaction. Monitor backup success independently of job exit alone.
Define a measured availability objective for pilots, not an SLA promise. Single-node outage and provider failure remain possible. Document maintenance windows, capacity limits, escalation, incident response, patch schedule and restore steps. P3/P5/P6 extend monitoring, HA and database failover.


Cost and business operations
Show resource use and estimated cost before provisioning; set provider budget alerts (not hard caps). Customer pays provider directly or under explicit managed-service agreement. Do not purchase VPS, domain or paid services without approval. Document ownership, data residency, privacy, acceptable use, support hours and offboarding. No real customer data until legal and security readiness is approved.


Differentiation to validate
One-command reproducibility, security-first preflight, domain freedom, explainable doctor output, verified restore, safe rollback and portable blueprints are proposed differentiators, not claims of market uniqueness. Validate with developer interviews and low-risk pilots, consistent with the business blueprint.




10 / Acceptance requirements and evidence
Append new IDs to a separate extension requirements file. Keep R1–R20 unchanged. Each test must record date, profile, release, command, expected/actual result, exit code and redacted evidence. The following are minimum release gates.


E01 (M9–10): fresh lab build and repeat init; no unintended changes; R1–R20 pass.


E02 (M11): verified release install; altered signature/checksum rejected; unsupported OS and port conflict fail safely.


E03 (M12–13): static, PHP/DB and OCI demo as supported; two apps independent; invalid manifest and injection strings rejected; failed update leaves old app healthy.


E04 (M14): authorized external port checks; only approved ports open; reboot and SSH recovery verified.


E05 (M15): two authorized custom hostnames, public DNS resolution, unknown host rejected, duplicate/unverified domain refused.


E06 (M16): browser/curl trusted HTTPS without bypass, HTTP redirect, renewal dry-run, expiry alert and failure preservation.


E07 (M17): cross-app file/network/DB access denied, limits enforced, no privileged containers, secret rotation and redaction tested, audit trail and scans reviewed.


E08 (M18): encrypted offsite backup, restore on clean target, data checksum/functional verification, measured RPO/RTO.


E09 (M19): service crash/reboot recovery, disk pressure alert, failed deploy rollback, monitoring alert received, patch procedure tested.


E10 (M20–21): independent clean install from signed release; full public demo, lab regression, docs, evidence, no unresolved critical defects, owner sign-off.
Add unit tests for validation/state, integration tests on disposable VMs, end-to-end external checks and CI regression. Test interrupted provisioning, concurrent deployments, DNS delay, expired cert, revoked token, unavailable registry, failed backup and restore. Perform destructive drills only on approved staging/lab targets with snapshots. Never fabricate PASS or substitute mocked output for live acceptance.




11 / Repository and agent workflow
p1-web-dns/                 # preserve existing files
  docs/extension/            # charter, ADRs, threat model, requirements
  automation/roles/          # reusable Ansible roles
  automation/inventory/      # lab/public examples; no credentials
  cli/                       # Python package and command tests
  templates/                 # validated app/ingress manifests
  tests/                     # unit, integration, e2e, security
  examples/                  # static, PHP/DB, OCI demos
  release/                   # build/sign/verify scripts, SBOM policy
  evidence/extension/        # redacted actual results
  runbook.md                 # original plus links to extension runbooks
Suggested layout only. Inspect existing structure and propose minimal additive changes. Keep source configs, evidence, original milestone IDs and p1-done tag. Maintain separate release tags. Never commit real inventory credentials, CA private keys, tokens, customer data or sensitive logs.


Operating instructions for OpenCode
Read AGENTS.md first, then charter, architecture, requirements, milestones, drills, runbook, configs, scripts and evidence. Inspect git status without discarding owner changes. Report current milestone and blockers. Explain each step in plain English, what/why/risk. Show exact server-changing commands and wait for owner approval; owner runs first pass where possible. Snapshot before risky operations. Never scan or modify third-party systems. Public VPS work requires explicit authorized target, scope and revised AGENTS.md approved by owner.
At each milestone: run acceptance tests, save actual redacted output, update runbook and problems/fixes, copy configs/scripts, commit with owner approval, snapshot where applicable and stop. If test fails, report failure and fix or mark blocked. No fabricated outputs or silent scope expansion.


First response expected from OpenCode
Return (1) source reconciliation and current M1–M8 status; (2) proposed docs-only diff and extension milestone dependency graph; (3) decisions needed: supported OS/runtime, VPS provider/budget, domain ownership, release repository/signing, backup destination and security boundaries; (4) exact next step for first incomplete original milestone. Wait for approval before editing or executing changes.




12 / Final demonstration and release checklist
Use a fresh authorized VPS and an independent internet-connected client. A real owned domain is required for the public demo; example.com below is only a placeholder. Show the installation provenance and version, not a preconfigured machine.
angaspace init --profile public-single --host admin@VPS
angaspace deploy ./demo --name demo --domain app.example.com
angaspace domain status demo
angaspace status demo
angaspace doctor
# From an independent client, with actual authorized hostname:
curl --fail https://app.example.com/health
Show DNS instructions or authorized API update, public DNS validation, trusted TLS in browser, two isolated apps, a secret set without disclosure, a successful update and failed update rollback. Create sample DB data, back up, restore to staging and verify data. Show external uptime alert and recovery after a controlled restart. Record actual elapsed times and limits; do not claim instant deployment or guaranteed uptime.


Release gate


Original lab complete and preserved; extension charter and agent scope approved.


Signed release and clean-machine install independently verified.


Public custom domain and trusted HTTPS verified without bypass.


Isolation, least privilege, secrets, audit, firewall and supply-chain gates pass.


Backup restore and recovery measured; limitations and support procedures published.


No critical unresolved defects; owner approves release and any paid pilot separately.


How to hand this document to OpenCode
Place this DOCX in the repository (e.g. p1-web-dns/docs/extension/). If OpenCode cannot parse DOCX, extract text locally using pandoc or python-docx into a Markdown/text file; inspect extraction for missing content. Prompt: “Read the Anga Space Hosting Engine specification and AGENTS.md. Preserve M1–M8. Perform the first-response workflow in section 11 only. Do not edit or execute server changes until I approve your plan.”
Owner decision: approve this as an extension, not a replacement. Public infrastructure, release publishing, domain changes and spending are not authorized by this document alone.

