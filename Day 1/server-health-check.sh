
#!/usr/bin/env bash

# Linux Server Health Check
# Day 01 - Linux Administration Portfolio

set -u
set -o pipefail

REPORT_DIR="$HOME/linux-learning/portfolio/day-01-linux-health-check"
REPORT_FILE="$REPORT_DIR/server-health-report-$(date +%Y%m%d-%H%M%S).txt"

mkdir -p "$REPORT_DIR"

section() {
    echo
    echo "=================================================="
    echo "$1"
    echo "=================================================="
}

{
    echo "LINUX SERVER HEALTH CHECK REPORT"
    echo "Generated at : $(date)"
    echo "Hostname     : $(hostname)"
    echo "=============================================="

    section "1. OPERATING SYSTEM"
    hostnamectl
    cat /etc/os-release
    uname -r

    section "2. CPU INFORMATION"
    lscpu

    section "3. MEMORY INFORMATION"
    free -h

    section "4. SYSTEM UPTIME"
    uptime

    section "5. DISK FILESYSTEM"
    df -hT

    section "6. INODE UTILIZATION"
    df -ih

    section "7. BLOCK DEVICES"
    lsblk -f

    section "8. NETWORK INTERFACES"
    ip -br address

    section "9. NETWORK ROUTING"
    ip route

    section "10. LISTENING PORTS"
    ss -tuln

    section "11. FAILED SYSTEM SERVICES"
    systemctl --failed --no-pager

    echo
    echo "END OF REPORT"

} 2>&1 | tee "$REPORT_FILE"

echo
echo "Report saved to: $REPORT_FILE"
