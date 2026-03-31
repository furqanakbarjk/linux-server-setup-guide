#!/bin/bash
# =============================================================================
# ssl-install.sh
# Automated Let's Encrypt SSL via Certbot + auto-renewal setup
# Author: Furqan Akbar <furqan9449@gmail.com>
# GitHub: https://github.com/furqanakbarjk
# Usage: sudo bash ssl-install.sh yourdomain.com nginx
#        sudo bash ssl-install.sh yourdomain.com apache
# =============================================================================

set -euo pipefail

GREEN='\033[0;32m'; YELLOW='\033[1;33m'; RED='\033[0;31m'
CYAN='\033[0;36m'; BOLD='\033[1m'; NC='\033[0m'

info()    { echo -e "${CYAN}[INFO]${NC}  $1"; }
success() { echo -e "${GREEN}[OK]${NC}    $1"; }
warn()    { echo -e "${YELLOW}[WARN]${NC}  $1"; }
error()   { echo -e "${RED}[ERROR]${NC} $1"; exit 1; }
step()    { echo -e "\n${BOLD}━━━ $1 ━━━${NC}"; }

[[ $EUID -ne 0 ]] && error "Run as root: sudo bash $0 <domain> <webserver>"
[[ $# -lt 2 ]]    && error "Usage: sudo bash ssl-install.sh <domain> <nginx|apache>"

DOMAIN="$1"
WEBSERVER="${2,,}"
EMAIL="${3:-admin@$DOMAIN}"

[[ "$WEBSERVER" != "nginx" && "$WEBSERVER" != "apache" ]] \
  && error "Webserver must be 'nginx' or 'apache'"

echo -e "${CYAN}${BOLD}"
echo "  ┌──────────────────────────────────────────┐"
echo "  │     Let's Encrypt SSL Installer v1.0     │"
echo "  └──────────────────────────────────────────┘"
echo -e "${NC}"
echo -e "  Domain     : ${CYAN}$DOMAIN${NC}"
echo -e "  Webserver  : ${CYAN}$WEBSERVER${NC}"
echo -e "  Email      : ${CYAN}$EMAIL${NC}"
echo ""

# =============================================================================
# STEP 1 — Install Certbot
# =============================================================================
step "Installing Certbot"
apt-get update -qq
apt-get install -y -qq certbot

if [[ "$WEBSERVER" == "nginx" ]]; then
  apt-get install -y -qq python3-certbot-nginx
  success "Certbot + Nginx plugin installed"
else
  apt-get install -y -qq python3-certbot-apache
  success "Certbot + Apache plugin installed"
fi

# =============================================================================
# STEP 2 — Check DNS resolves to this server
# =============================================================================
step "Checking DNS"
SERVER_IP=$(curl -s https://ipinfo.io/ip 2>/dev/null || echo "unknown")
DOMAIN_IP=$(dig +short "$DOMAIN" 2>/dev/null | tail -n1 || echo "unknown")

if [[ "$SERVER_IP" == "$DOMAIN_IP" ]]; then
  success "DNS OK — $DOMAIN resolves to $SERVER_IP"
else
  warn "DNS mismatch — server IP: $SERVER_IP, domain IP: $DOMAIN_IP"
  warn "SSL may fail if DNS hasn't propagated yet"
  read -rp "Continue anyway? (yes/no): " CONT
  [[ "$CONT" != "yes" ]] && { info "Aborted."; exit 0; }
fi

# =============================================================================
# STEP 3 — Obtain certificate
# =============================================================================
step "Obtaining SSL Certificate"
if [[ "$WEBSERVER" == "nginx" ]]; then
  certbot --nginx \
    -d "$DOMAIN" \
    -d "www.$DOMAIN" \
    --non-interactive \
    --agree-tos \
    --email "$EMAIL" \
    --redirect
else
  certbot --apache \
    -d "$DOMAIN" \
    -d "www.$DOMAIN" \
    --non-interactive \
    --agree-tos \
    --email "$EMAIL" \
    --redirect
fi
success "SSL certificate obtained for $DOMAIN and www.$DOMAIN"

# =============================================================================
# STEP 4 — Verify auto-renewal
# =============================================================================
step "Setting Up Auto-Renewal"
# Certbot installs a systemd timer by default — verify it
if systemctl is-active --quiet certbot.timer 2>/dev/null; then
  success "Certbot auto-renewal timer is active"
else
  # Fallback: add cron job
  (crontab -l 2>/dev/null; echo "0 3 * * * certbot renew --quiet --post-hook 'systemctl reload $WEBSERVER'") | crontab -
  success "Auto-renewal cron job added (runs daily at 3am)"
fi

# Test renewal dry run
info "Testing renewal (dry run)..."
certbot renew --dry-run --quiet && success "Renewal test passed"

# =============================================================================
# Done
# =============================================================================
echo -e "\n${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${GREEN}  SSL setup complete!${NC}"
echo -e "${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo ""
echo -e "  Domain     : ${CYAN}https://$DOMAIN${NC}"
echo -e "  Cert path  : ${CYAN}/etc/letsencrypt/live/$DOMAIN/${NC}"
echo -e "  Renews     : ${CYAN}automatically every 60 days${NC}"
echo -e "  Expires    : ${CYAN}$(certbot certificates 2>/dev/null | grep "Expiry Date" | head -1 | awk '{print $3, $4}')${NC}"
echo ""
