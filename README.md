# linux-server-setup-guide

> Production-ready scripts and documentation for setting up, securing, and maintaining Linux servers. Built from real infrastructure work managing servers at scale.

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![Shell](https://img.shields.io/badge/Shell-Bash-green.svg)](https://www.gnu.org/software/bash/)
[![Platform](https://img.shields.io/badge/Platform-Ubuntu%20%7C%20CentOS%20%7C%20Debian-orange.svg)]()
[![Status](https://img.shields.io/badge/Status-Active-brightgreen.svg)]()

---

## What this is

A collection of battle-tested bash scripts and guides I use daily as a Linux server manager. Everything here comes from real production environments — not tutorials, not theory. If it's in this repo, it works.

Covers the full lifecycle of a server: initial setup → security hardening → monitoring → ongoing maintenance.

---

## Who this is for

- Sysadmins setting up new VPS or dedicated servers
- Web hosting companies managing multiple client servers
- Developers who want a secure, production-ready environment fast
- Anyone tired of repeating the same 40 manual steps every time

---

## Repository structure

```
linux-server-setup-guide/
├── scripts/
│   ├── setup/
│   │   ├── initial-setup.sh          # First thing to run on a fresh server
│   │   ├── lamp-stack.sh             # Apache + MySQL + PHP full install
│   │   └── nginx-setup.sh            # Nginx + PHP-FPM configuration
│   ├── security/
│   │   ├── harden.sh                 # SSH hardening + fail2ban + UFW
│   │   ├── ssl-install.sh            # Let's Encrypt SSL automation
│   │   └── audit.sh                  # Quick security audit checks
│   ├── monitoring/
│   │   ├── server-stats.sh           # CPU, RAM, disk, uptime snapshot
│   │   └── disk-alert.sh             # Email alert when disk > 80%
│   └── maintenance/
│       ├── backup.sh                 # Automated backup to remote location
│       └── cleanup.sh                # Log rotation + temp file cleanup
├── docs/
│   ├── INITIAL_SETUP.md              # Step-by-step new server guide
│   ├── SECURITY_CHECKLIST.md         # Pre-launch security checklist
│   └── WHMCS_SETUP.md               # WHMCS server environment guide
└── README.md
```

---

## Quick start

**Clone the repo**
```bash
git clone https://github.com/furqanakbarjk/linux-server-setup-guide.git
cd linux-server-setup-guide
```

**Make scripts executable**
```bash
chmod +x scripts/**/*.sh
```

**Run initial setup on a fresh Ubuntu server**
```bash
sudo bash scripts/setup/initial-setup.sh
```

> Always read a script before running it. These are written to be transparent — no hidden magic.

---

## Scripts overview

### Setup

| Script | What it does | Tested on |
|--------|-------------|-----------|
| `initial-setup.sh` | Updates system, creates sudo user, sets hostname, configures timezone | Ubuntu 20.04, 22.04 |
| `lamp-stack.sh` | Full LAMP install with secure MySQL setup | Ubuntu 20.04, 22.04 |
| `nginx-setup.sh` | Nginx + PHP-FPM with optimized config | Ubuntu 20.04, 22.04, Debian 11 |

### Security

| Script | What it does | Tested on |
|--------|-------------|-----------|
| `harden.sh` | Disables root SSH, changes SSH port, installs fail2ban + UFW | Ubuntu 20.04, 22.04 |
| `ssl-install.sh` | Certbot SSL for Apache or Nginx, auto-renewal cron | Ubuntu, Debian |
| `audit.sh` | Checks open ports, failed logins, running services | Ubuntu, CentOS |

### Monitoring

| Script | What it does |
|--------|-------------|
| `server-stats.sh` | Prints a clean snapshot of CPU, RAM, disk, load, uptime |
| `disk-alert.sh` | Sends email when any partition exceeds 80% — set up as cron |

### Maintenance

| Script | What it does |
|--------|-------------|
| `backup.sh` | Backs up specified directories + MySQL databases to remote via rsync |
| `cleanup.sh` | Clears old logs, temp files, apt cache. Safe to run weekly via cron |

---

## Docs

- **[Initial Setup Guide](docs/INITIAL_SETUP.md)** — Full walkthrough for a fresh server from first login to production-ready
- **[Security Checklist](docs/SECURITY_CHECKLIST.md)** — 20-point checklist before you go live
- **[WHMCS Setup Guide](docs/WHMCS_SETUP.md)** — Server environment setup specifically for WHMCS hosting panels

---

## Requirements

- Ubuntu 20.04 / 22.04 LTS (primary support)
- Debian 10/11 (compatible)
- CentOS 7/8 (partial — noted per script)
- Root or sudo access
- Bash 4.0+

---

## Contributing

Found a bug or want to add a script? Open an issue or submit a PR. If you're using these in production and have improvements from real-world experience, that's especially welcome.

---

## About

Built and maintained by **Furqan Akbar** — Server Manager at [Elyspace](https://elyspace.com), Front-End Developer at [FadaHosting](https://fadahosting.com).

1.5 years managing Linux and Windows servers in production. These scripts save me hours every week.

**Contact:** furqan9449@gmail.com  
**GitHub:** [@furqanakbarjk](https://github.com/furqanakbarjk)  
**Portfolio:** [furqanakbar.web1337.net](https://furqanakbar.web1337.net)

---

## License

MIT — use freely, credit appreciated.
