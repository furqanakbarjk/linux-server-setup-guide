#!/bin/bash
# =============================================================================
# initial-setup.sh
# Fresh server first-run configuration
# Author: Furqan Akbar <furqan9449@gmail.com>
# GitHub: https://github.com/furqanakbarjk
# Tested: Ubuntu 20.04, 22.04 LTS
# =============================================================================

set -euo pipefail

# ── Colors ────────────────────────────────────────────────────────────────────
RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'
BLUE='\033[0;34m'; CYAN='\033[0;36m'; NC='\033[0m'

# ── Helpers ───────────────────────────────────────────────────────────────────
info()    { echo -e "${CYAN}[INFO]${NC}  $1"; }
success() { echo -e "${GREEN}[OK]${NC}    $1"; }
warn()    { echo -e "${YELLOW}[WARN]${NC}  $1"; }
error()   { echo -e "${RED}[ERROR]${NC} $1"; exit 1; }
step()    { echo -e "\n${BLUE}━━━ $1 ━━━${NC}"; }

# ── Root check ────────────────────────────────────────────────────────────────
[[ $EUID -ne 0 ]] && error "Run as root: sudo bash $0"

# ── Banner ────────────────────────────────────────────────────────────────────
echo -e "${CYAN}"
cat <<'EOF'
  ┌─────────────────────────────────────────┐
  │     Linux Server Initial Setup v1.0     │
  │     github.com/furqanakbarjk            │
  └─────────────────────────────────────────┘
EOF
echo -e "${NC}"

# ── Config — edit before running ──────────────────────────────────────────────
NEW_USER="${1:-}"           # pass as argument or set here
TIMEZONE="Asia/Kolkata"     # change to your timezone
HOSTNAME_NEW="${2:-}"       # optional: set server hostname

# ── Prompt for username if not passed ─────────────────────────────────────────
if [[ -z "$NEW_USER" ]]; then
  read -rp "Enter new sudo username: " NEW_USER
  [[ -z "$NEW_USER" ]] && error "Username cannot be empty"
fi

# =============================================================================
# STEP 1 — System update
# =============================================================================
step "System Update"
info "Updating package lists..."
apt-get update -qq
info "Upgrading installed packages..."
apt-get upgrade -y -qq
apt-get autoremove -y -qq
success "System updated"

# =============================================================================
# STEP 2 — Essential packages
# =============================================================================
step "Installing Essential Packages"
PACKAGES=(
  curl wget git unzip zip
  vim nano htop net-tools
  ufw fail2ban
  software-properties-common
  apt-transport-https ca-certificates
  gnupg lsb-release
  build-essential
)
apt-get install -y -qq "${PACKAGES[@]}"
success "Essential packages installed"

# =============================================================================
# STEP 3 — Create sudo user
# =============================================================================
step "Creating Sudo User: $NEW_USER"
if id "$NEW_USER" &>/dev/null; then
  warn "User $NEW_USER already exists — skipping creation"
else
  adduser --gecos "" "$NEW_USER"
  usermod -aG sudo "$NEW_USER"
  success "User $NEW_USER created and added to sudo group"
fi

# SSH key directory for new user
USER_HOME="/home/$NEW_USER"
mkdir -p "$USER_HOME/.ssh"
chmod 700 "$USER_HOME/.ssh"
touch "$USER_HOME/.ssh/authorized_keys"
chmod 600 "$USER_HOME/.ssh/authorized_keys"
chown -R "$NEW_USER:$NEW_USER" "$USER_HOME/.ssh"
success "SSH directory configured for $NEW_USER"

# =============================================================================
# STEP 4 — Timezone
# =============================================================================
step "Setting Timezone"
timedatectl set-timezone "$TIMEZONE"
success "Timezone set to $TIMEZONE"

# =============================================================================
# STEP 5 — Hostname (optional)
# =============================================================================
if [[ -n "$HOSTNAME_NEW" ]]; then
  step "Setting Hostname"
  hostnamectl set-hostname "$HOSTNAME_NEW"
  echo "127.0.1.1 $HOSTNAME_NEW" >> /etc/hosts
  success "Hostname set to $HOSTNAME_NEW"
fi

# =============================================================================
# STEP 6 — Swap (if no swap exists)
# =============================================================================
step "Checking Swap"
if [[ $(swapon --show | wc -l) -eq 0 ]]; then
  info "No swap found — creating 2GB swapfile..."
  fallocate -l 2G /swapfile
  chmod 600 /swapfile
  mkswap /swapfile
  swapon /swapfile
  echo '/swapfile none swap sw 0 0' >> /etc/fstab
  sysctl vm.swappiness=10
  echo 'vm.swappiness=10' >> /etc/sysctl.conf
  success "2GB swap created and enabled"
else
  warn "Swap already exists — skipping"
fi

# =============================================================================
# STEP 7 — Firewall (UFW)
# =============================================================================
step "Configuring UFW Firewall"
ufw --force reset
ufw default deny incoming
ufw default allow outgoing
ufw allow ssh
ufw allow 80/tcp
ufw allow 443/tcp
ufw --force enable
success "UFW enabled — SSH, HTTP, HTTPS allowed"

# =============================================================================
# STEP 8 — Automatic security updates
# =============================================================================
step "Enabling Automatic Security Updates"
apt-get install -y -qq unattended-upgrades
dpkg-reconfigure -f noninteractive unattended-upgrades
success "Automatic security updates enabled"

# =============================================================================
# STEP 9 — Set up basic fail2ban
# =============================================================================
step "Configuring Fail2Ban"
systemctl enable fail2ban
systemctl start fail2ban
success "Fail2ban enabled and running"

# =============================================================================
# Done
# =============================================================================
echo -e "\n${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${GREEN}  Setup complete!${NC}"
echo -e "${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo ""
echo -e "  User created : ${CYAN}$NEW_USER${NC}"
echo -e "  Timezone     : ${CYAN}$TIMEZONE${NC}"
echo -e "  Firewall     : ${CYAN}UFW active${NC}"
echo -e "  Fail2ban     : ${CYAN}running${NC}"
echo ""
echo -e "${YELLOW}  Next steps:${NC}"
echo -e "  1. Add your SSH public key:"
echo -e "     ${CYAN}nano /home/$NEW_USER/.ssh/authorized_keys${NC}"
echo -e "  2. Run security hardening:"
echo -e "     ${CYAN}sudo bash scripts/security/harden.sh${NC}"
echo -e "  3. Install your stack (LAMP or Nginx):"
echo -e "     ${CYAN}sudo bash scripts/setup/lamp-stack.sh${NC}"
echo ""
