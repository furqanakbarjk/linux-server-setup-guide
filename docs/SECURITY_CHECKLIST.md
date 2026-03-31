# Server Security Checklist

20-point checklist before taking any server live. Based on real production experience.

---

## System

- [ ] All packages updated (`apt-get update && apt-get upgrade`)
- [ ] Automatic security updates enabled
- [ ] Unnecessary packages removed (`apt-get autoremove`)
- [ ] Timezone set correctly (`timedatectl`)

## SSH

- [ ] Root login disabled (`PermitRootLogin no`)
- [ ] SSH using key authentication (not just password)
- [ ] SSH port changed from default 22
- [ ] `MaxAuthTries` set to 3 or less
- [ ] `LoginGraceTime` set to 30s or less

## Firewall

- [ ] UFW enabled (`ufw status`)
- [ ] Only required ports open (80, 443, SSH port)
- [ ] All other incoming traffic blocked by default

## Fail2Ban

- [ ] Fail2ban installed and running
- [ ] SSH jail configured and active
- [ ] Ban time set (recommended: 3600s minimum)

## SSL / Certificates

- [ ] SSL certificate installed for all domains
- [ ] HTTP redirects to HTTPS
- [ ] Auto-renewal configured and tested

## Backups

- [ ] Automated backup script configured
- [ ] Backup tested and restored at least once
- [ ] Backups stored off-server (remote or cloud)

## Monitoring

- [ ] Disk alert configured (alert at 80%)
- [ ] Cron job for backup is active (`crontab -l`)

---

## Quick audit commands

```bash
# Check open ports
sudo ss -tlnp

# Check UFW status
sudo ufw status verbose

# Check fail2ban jails
sudo fail2ban-client status

# Check who is logged in
w

# Check recent failed logins
sudo grep "Failed password" /var/log/auth.log | tail -20

# Check crontabs
crontab -l
sudo crontab -l

# Check SSL expiry
sudo certbot certificates
```

---

*Built by Furqan Akbar — [github.com/furqanakbarjk](https://github.com/furqanakbarjk)*
