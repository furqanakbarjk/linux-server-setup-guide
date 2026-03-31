#!/bin/bash
# =============================================================================
# backup.sh
# Automated backup of files + MySQL databases
# Author: Furqan Akbar <furqan9449@gmail.com>
# GitHub: https://github.com/furqanakbarjk
# Usage: bash backup.sh
# Cron:  0 2 * * * /path/to/backup.sh >> /var/log/backup.log 2>&1
# =============================================================================

set -euo pipefail

GREEN='\033[0;32m'; YELLOW='\033[1;33m'; RED='\033[0;31m'
CYAN='\033[0;36m'; NC='\033[0m'

info()    { echo -e "[$(date '+%H:%M:%S')] ${CYAN}INFO${NC}  $1"; }
success() { echo -e "[$(date '+%H:%M:%S')] ${GREEN}OK${NC}    $1"; }
warn()    { echo -e "[$(date '+%H:%M:%S')] ${YELLOW}WARN${NC}  $1"; }
error()   { echo -e "[$(date '+%H:%M:%S')] ${RED}ERROR${NC} $1"; exit 1; }

# =============================================================================
# CONFIG — edit these before use
# =============================================================================
BACKUP_DIRS=(
  "/var/www/html"
  "/etc/nginx"
  "/etc/apache2"
)

MYSQL_USER="root"
MYSQL_PASS=""          # leave empty to use ~/.my.cnf
BACKUP_DEST="/backups" # local destination
KEEP_DAYS=7            # delete backups older than N days

# Optional: rsync to remote server
REMOTE_BACKUP=false
REMOTE_HOST="user@your-backup-server.com"
REMOTE_PATH="/backups/$(hostname)"
# =============================================================================

DATE=$(date '+%Y-%m-%d_%H-%M')
BACKUP_DIR="$BACKUP_DEST/$DATE"
LOG_FILE="/var/log/backup_${DATE}.log"

mkdir -p "$BACKUP_DIR/files" "$BACKUP_DIR/databases"

info "Starting backup — $DATE"
info "Destination: $BACKUP_DIR"

# ── Files backup ──────────────────────────────────────────────────────────────
for dir in "${BACKUP_DIRS[@]}"; do
  if [[ -d "$dir" ]]; then
    DIRNAME=$(basename "$dir")
    info "Backing up $dir..."
    tar -czf "$BACKUP_DIR/files/${DIRNAME}_${DATE}.tar.gz" "$dir" 2>/dev/null
    SIZE=$(du -sh "$BACKUP_DIR/files/${DIRNAME}_${DATE}.tar.gz" | cut -f1)
    success "$dir → ${DIRNAME}_${DATE}.tar.gz ($SIZE)"
  else
    warn "Directory not found, skipping: $dir"
  fi
done

# ── MySQL backup ──────────────────────────────────────────────────────────────
if command -v mysqldump &>/dev/null; then
  info "Dumping MySQL databases..."
  MYSQL_OPTS="-u$MYSQL_USER"
  [[ -n "$MYSQL_PASS" ]] && MYSQL_OPTS="$MYSQL_OPTS -p$MYSQL_PASS"

  DATABASES=$(mysql $MYSQL_OPTS -e "SHOW DATABASES;" 2>/dev/null \
    | grep -Ev "^(Database|information_schema|performance_schema|sys)$")

  for db in $DATABASES; do
    info "Dumping database: $db"
    mysqldump $MYSQL_OPTS --single-transaction --quick "$db" \
      | gzip > "$BACKUP_DIR/databases/${db}_${DATE}.sql.gz"
    SIZE=$(du -sh "$BACKUP_DIR/databases/${db}_${DATE}.sql.gz" | cut -f1)
    success "Database $db → ${db}_${DATE}.sql.gz ($SIZE)"
  done
else
  warn "mysqldump not found — skipping database backup"
fi

# ── Remote sync ───────────────────────────────────────────────────────────────
if $REMOTE_BACKUP; then
  info "Syncing to remote: $REMOTE_HOST:$REMOTE_PATH"
  rsync -az --delete "$BACKUP_DIR/" "$REMOTE_HOST:$REMOTE_PATH/$DATE/" \
    && success "Remote sync complete" \
    || warn "Remote sync failed — local backup still available"
fi

# ── Cleanup old backups ───────────────────────────────────────────────────────
info "Cleaning up backups older than $KEEP_DAYS days..."
find "$BACKUP_DEST" -maxdepth 1 -type d -mtime +$KEEP_DAYS -exec rm -rf {} + 2>/dev/null || true
success "Old backups cleaned"

# ── Summary ───────────────────────────────────────────────────────────────────
TOTAL_SIZE=$(du -sh "$BACKUP_DIR" | cut -f1)
echo ""
echo -e "${GREEN}━━━ Backup Complete ━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "  Location : $BACKUP_DIR"
echo -e "  Total    : $TOTAL_SIZE"
echo -e "  Date     : $DATE"
echo -e "${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
