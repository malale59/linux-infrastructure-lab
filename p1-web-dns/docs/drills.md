# Failure drills: P1

For each drill: record the start time, the symptom, how you found the cause, the fix and the total time. Take a snapshot first.

| # | Break this | What you should see | How to find it | Record |
| --- | --- | --- | --- | --- |
| D1 | Add a typo to an Apache virtual host file and reload | Reload fails or one site breaks | `apachectl configtest`, `journalctl -u httpd` | time to fix |
| D2 | Stop `named` | Names stop resolving, IPs still work | `dig`, `systemctl status named` | time to fix |
| D3 | Change a zone record without raising the serial | Client keeps old answer (or secondary does) | `named-checkzone`, compare serial | time to fix |
| D4 | Rename the certificate file NGINX uses | NGINX fails to start | `nginx -t`, `journalctl -u nginx` | time to fix |
| D5 | Set the wrong SELinux label on a site folder (`chcon -t user_home_t`) | 403 even though permissions look right | `ausearch -m avc -ts recent`, `ls -Z` | time to fix |
| D6 | Close port 443 in firewalld | HTTPS times out, ping still works | `curl -v`, `firewall-cmd --list-all` | time to fix |
| D7 | Stop MySQL | Blog shows a database error, static sites fine | Blog error page, `systemctl status mysqld` | time to fix |

Write one paragraph after the drills: what was the hardest to find and what would you check first next time.
