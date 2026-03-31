#!/bin/bash
# =============================================================================
# server-stats.sh
# Clean snapshot of server health: CPU, RAM, disk, load, uptime
# Author: Furqan Akbar <furqan9449@gmail.com>
# GitHub: https://github.com/furqanakbarjk
# Usage: bash server-stats.sh
#        bash server-stats.sh --watch    (refresh every 5s)
# =============================================================================

CYAN='\033[0;36m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'
RED='\033[0;31m'; BOLD='\033[1m'; NC='\033[0m'; DIM='\033[2m'

WATCH_MODE=false
[[ "${1:-}" == "--watch" ]] && WATCH_MODE=true

bar() {
  local pct=$1 width=20 filled empty
  filled=$(( pct * width / 100 ))
  empty=$(( width - filled ))
  local color
  (( pct >= 90 )) && color=$RED || (( pct >= 70 )) && color=$YELLOW || color=$GREEN
  printf "${color}["
  printf '#%.0s' $(seq 1 $filled) 2>/dev/null || true
  printf "${DIM}"
  printf '·%.0s' $(seq 1 $empty) 2>/dev/null || true
  printf "${color}]${NC} ${BOLD}%3d%%${NC}" "$pct"
}

print_stats() {
  clear

  # Header
  echo -e "${CYAN}${BOLD}"
  echo "  ╔══════════════════════════════════════════════╗"
  echo "  ║           SERVER HEALTH SNAPSHOT             ║"
  printf "  ║  %-44s  ║\n" "$(hostname) — $(date '+%Y-%m-%d %H:%M:%S')"
  echo "  ╚══════════════════════════════════════════════╝"
  echo -e "${NC}"

  # Uptime & Load
  UPTIME=$(uptime -p | sed 's/up //')
  LOAD=$(cut -d' ' -f1-3 /proc/loadavg)
  CORES=$(nproc)
  echo -e "  ${BOLD}Uptime${NC}      $UPTIME"
  echo -e "  ${BOLD}Load avg${NC}    $LOAD  ${DIM}(${CORES} cores)${NC}"
  echo ""

  # CPU
  CPU_IDLE=$(top -bn1 | grep "Cpu(s)" | awk '{print $8}' | tr -d '%id,')
  CPU_USE=$(echo "100 - ${CPU_IDLE:-0}" | bc 2>/dev/null || echo "0")
  CPU_INT=${CPU_USE%.*}
  printf "  ${BOLD}CPU${NC}         "
  bar "${CPU_INT:-0}"
  echo ""

  # RAM
  RAM_INFO=$(free -m | awk '/^Mem:/{print $2, $3, $4}')
  RAM_TOTAL=$(echo $RAM_INFO | awk '{print $1}')
  RAM_USED=$(echo $RAM_INFO  | awk '{print $2}')
  RAM_FREE=$(echo $RAM_INFO  | awk '{print $3}')
  RAM_PCT=$(( RAM_USED * 100 / RAM_TOTAL ))
  printf "  ${BOLD}RAM${NC}         "
  bar "$RAM_PCT"
  echo -e "  ${DIM}            ${RAM_USED}MB used / ${RAM_TOTAL}MB total / ${RAM_FREE}MB free${NC}"

  # Swap
  SWAP_INFO=$(free -m | awk '/^Swap:/{print $2, $3}')
  SWAP_TOTAL=$(echo $SWAP_INFO | awk '{print $1}')
  SWAP_USED=$(echo $SWAP_INFO  | awk '{print $2}')
  if [[ $SWAP_TOTAL -gt 0 ]]; then
    SWAP_PCT=$(( SWAP_USED * 100 / SWAP_TOTAL ))
    printf "  ${BOLD}Swap${NC}        "
    bar "$SWAP_PCT"
    echo -e "  ${DIM}            ${SWAP_USED}MB used / ${SWAP_TOTAL}MB total${NC}"
  fi
  echo ""

  # Disk
  echo -e "  ${BOLD}Disk Usage${NC}"
  while IFS= read -r line; do
    MOUNT=$(echo "$line" | awk '{print $6}')
    PCT=$(echo "$line"   | awk '{print $5}' | tr -d '%')
    SIZE=$(echo "$line"  | awk '{print $2}')
    USED=$(echo "$line"  | awk '{print $3}')
    printf "  ${DIM}%-12s${NC} " "$MOUNT"
    bar "$PCT"
    echo -e "  ${DIM}            ${USED} used / ${SIZE} total${NC}"
  done < <(df -h --output=source,size,used,avail,pcent,target | grep '^/dev/' | grep -v 'loop')
  echo ""

  # Network
  echo -e "  ${BOLD}Network${NC}"
  ip -brief addr show | grep -v '^lo' | while read -r iface state addr rest; do
    echo -e "  ${DIM}$iface${NC}  $addr"
  done
  echo ""

  # Top processes by CPU
  echo -e "  ${BOLD}Top Processes${NC}"
  ps aux --sort=-%cpu | awk 'NR==1{next} NR<=6{printf "  %-20s CPU: %5s%%  MEM: %5s%%\n", $11, $3, $4}'
  echo ""

  # Services status
  echo -e "  ${BOLD}Services${NC}"
  SERVICES=(ssh nginx apache2 mysql fail2ban ufw)
  for svc in "${SERVICES[@]}"; do
    if systemctl is-active --quiet "$svc" 2>/dev/null; then
      echo -e "  ${GREEN}●${NC} $svc"
    elif systemctl list-unit-files --quiet "$svc.service" &>/dev/null; then
      echo -e "  ${RED}●${NC} $svc ${DIM}(stopped)${NC}"
    fi
  done
  echo ""

  $WATCH_MODE && echo -e "  ${DIM}Refreshing every 5s — Ctrl+C to exit${NC}"
}

if $WATCH_MODE; then
  while true; do
    print_stats
    sleep 5
  done
else
  print_stats
fi
