# P1: Enterprise Web Hosting and DNS Management Server

One openEuler server that hosts several websites, resolves their names with its own DNS server, and serves them over HTTPS.

**Problem:** organizations need to host multiple sites and reach them by name, securely, without paying for outside DNS or hosting for internal services.

**Result:** from a client VM, `site1.angaspace.lan`, `site2.angaspace.lan` and `blog.angaspace.lan` resolve through the private DNS server and open over HTTPS with no certificate warning.

## Where things are
| Path | What |
| --- | --- |
| docs/charter.md | Why this project exists, scope, success |
| docs/architecture.md | Machines, IPs, ports, names, diagram |
| docs/requirements.md | Pass or fail tests |
| docs/milestones.md | The work in order |
| docs/drills.md | Failure drills |
| runbook.md | Rebuild steps (filled in as you build) |
| configs/ | Configuration files copied from the server |
| scripts/ | Scripts, including `verify.sh` |
| evidence/ | Screenshots, logs, drill timings |

## Quick check
On client1: `bash scripts/verify.sh` prints PASS or FAIL for each requirement.
