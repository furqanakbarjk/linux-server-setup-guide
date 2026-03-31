# Initial Server Setup Guide

A complete walkthrough for taking a fresh Linux VPS from first login to production-ready. This is the exact process I use for every new server.

---

## Prerequisites

- Fresh Ubuntu 20.04 or 22.04 LTS server
- Root access (via SSH key or password)
- A domain name pointed to the server's IP (if needed)

---

## Step 1 — First login

Connect as root:

```bash
ssh root@YOUR_SERVER_IP
```

Check what you're working with:

```bash
lsb_release -a      # OS version
df -h               # disk space
free -h             # RAM
nproc               # CPU cores
```

---

## Step 2 — Run initial setup script

```bash
wget https://raw.githubusercontent.com/furqanakbarjk/linux-server-setup-guide/main/scripts/setup/initial-setup.sh
chmod +x initial-setup.sh
sudo bash initial-setup.sh yourname
```

This will:
- Update all packages
- Install essential tools
- Create a new sudo user
- Set timezone to Asia/Kolkata
- Create a 2GB swapfile (if none exists)
- Configure UFW firewall
- Enable fail2ban

---

## Step 3 — Add your SSH key

After the script creates your user, add your public key so you can log in without a password:

**On your local machine:**
```bash
cat ~/.ssh/id_rsa.pub
```

Copy the output. Then on the server:
```bash
nano /home/yourname/.ssh/authorized_keys
```
Paste your public key. Save and exit.

**Test it before closing your root session:**
```bash
ssh yourname@YOUR_SERVER_IP
```

---

## Step 4 — Security hardening

```bash
sudo bash scripts/security/harden.sh
# Or with a custom SSH port:
sudo bash scripts/security/harden.sh 2222
```

This hardens SSH, configures fail2ban, and applies kernel security parameters.

> **Important:** Keep your current terminal open while testing the new SSH connection. If something goes wrong you need a way back in.

---

## Step 5 — Install your web server

**Option A — LAMP stack (Apache + MySQL + PHP)**
```bash
sudo bash scripts/setup/lamp-stack.sh
```

**Option B — Nginx + PHP-FPM**
```bash
sudo bash scripts/setup/nginx-setup.sh
```

---

## Step 6 — SSL certificate

Once your domain DNS is pointing to the server:

```bash
# For Nginx:
sudo bash scripts/security/ssl-install.sh yourdomain.com nginx admin@yourdomain.com

# For Apache:
sudo bash scripts/security/ssl-install.sh yourdomain.com apache admin@yourdomain.com
```

---

## Step 7 — Set up automated backups

Edit `scripts/maintenance/backup.sh` — update `BACKUP_DIRS` and MySQL credentials, then:

```bash
# Test it manually first
sudo bash scripts/maintenance/backup.sh

# Then add to cron (runs at 2am daily)
crontab -e
# Add: 0 2 * * * /path/to/backup.sh >> /var/log/backup.log 2>&1
```

---

## Step 8 — Verify everything

```bash
# Check firewall
sudo ufw status verbose

# Check fail2ban
sudo fail2ban-client status sshd

# Check services
sudo systemctl status nginx   # or apache2
sudo systemctl status mysql

# Run health snapshot
bash scripts/monitoring/server-stats.sh
```

---

## Quick reference

| Task | Command |
|------|---------|
| Check server health | `bash scripts/monitoring/server-stats.sh` |
| Live monitoring | `bash scripts/monitoring/server-stats.sh --watch` |
| Check failed SSH attempts | `sudo fail2ban-client status sshd` |
| View firewall rules | `sudo ufw status numbered` |
| Check disk usage | `df -h` |
| Check RAM | `free -h` |
| List running services | `systemctl list-units --type=service --state=running` |
| View error logs (Nginx) | `sudo tail -f /var/log/nginx/error.log` |
| View auth log | `sudo tail -f /var/log/auth.log` |
| Run manual backup | `sudo bash scripts/maintenance/backup.sh` |

---

## Common issues

**SSH connection refused after hardening**
- Check you're using the right port: `ssh -p 2222 user@IP`
- Check UFW allowed the new port: `sudo ufw status`

**Let's Encrypt fails**
- DNS may not have propagated — wait and retry
- Port 80 must be open: `sudo ufw allow 80/tcp`
- Check certbot logs: `sudo cat /var/log/letsencrypt/letsencrypt.log`

**Disk full**
- Run cleanup: `sudo bash scripts/maintenance/cleanup.sh`
- Find large files: `sudo du -sh /* | sort -rh | head -20`

---

*Built by Furqan Akbar — [github.com/furqanakbarjk](https://github.com/furqanakbarjk)*
