#!/usr/bin/env bash

# Exit immediately if a pipeline fails, but allow individual command failures
# within conditional blocks for graceful degradation.
set -o pipefail

# Visual formatting variables
BOLD=$(tput bold 2>/dev/null || echo "")
RESET=$(tput sgr0 2>/dev/null || echo "")
SEPARATOR="=================================================="

print_header() {
    echo -e "\n${BOLD}$1${RESET}"
    echo "$SEPARATOR"
}

get_os_info() {
    print_header "System Information"
    
    # OS Version
    if [ -f /etc/os-release ]; then
        local os_name=$(grep -E "^PRETTY_NAME=" /etc/os-release | cut -d= -f2 | tr -d '"')
        echo "OS Version:       $os_name"
    else
        echo "OS Version:       $(uname -sr)"
    fi

    # Uptime & Load Average
    echo "Uptime:           $(uptime -p | sed 's/up //')"
    echo "Load Average:     $(cat /proc/loadavg | awk '{print $1", "$2", "$3}')"
    
    # User Sessions
    echo "Logged-in Users:  $(who | wc -l)"
}

get_cpu_usage() {
    print_header "Total CPU Usage"
    
    # Reading /proc/stat twice to calculate the delta is the most accurate 
    # method and avoids the unreliability of parsing top or mpstat outputs.
    read -r cpu user nice system idle iowait irq softirq steal guest guest_nice < /proc/stat
    local total1=$((user + nice + system + idle + iowait + irq + softirq + steal))
    local idle1=$((idle + iowait))

    sleep 0.5

    read -r cpu user nice system idle iowait irq softirq steal guest guest_nice < /proc/stat
    local total2=$((user + nice + system + idle + iowait + irq + softirq + steal))
    local idle2=$((idle + iowait))

    local total_delta=$((total2 - total1))
    local idle_delta=$((idle2 - idle1))

    if [ "$total_delta" -eq 0 ]; then
        echo "CPU Usage: 0.0%"
    else
        local usage=$(( 1000 * (total_delta - idle_delta) / total_delta ))
        printf "CPU Usage: %d.%d%%\n" $((usage/10)) $((usage%10))
    fi
}

get_memory_usage() {
    print_header "Total Memory Usage"
    # free -m outputs in Megabytes. awk calculates the percentage directly.
    free -m | awk 'NR==2{printf "Used: %s MB / %s MB (%.2f%%)\nFree: %s MB\n", $3, $2, $3*100/$2, $4}'
}

get_disk_usage() {
    print_header "Total Disk Usage (/)"
    # df -h gets human-readable disk space. We isolate the root partition (/).
    df -h / | awk 'NR==2{printf "Used: %s / %s (%s)\nFree: %s\n", $3, $2, $5, $4}'
}

get_top_processes_cpu() {
    print_header "Top 5 Processes by CPU Usage"
    # ps formatting: pid, user, command, cpu%. Sorted descending by CPU.
    ps -eo pid,user,%cpu,comm --sort=-%cpu | head -n 6
}

get_top_processes_mem() {
    print_header "Top 5 Processes by Memory Usage"
    # ps formatting: pid, user, command, mem%. Sorted descending by Memory.
    ps -eo pid,user,%mem,comm --sort=-%mem | head -n 6
}

get_security_stats() {
    print_header "Security Events (Failed Logins)"
    # Logs vary between Debian/Ubuntu (auth.log) and RHEL/CentOS (secure)
    local count=0
    if [ -r /var/log/auth.log ]; then
        count=$(grep -c "Failed password" /var/log/auth.log 2>/dev/null || echo 0)
        echo "Failed Attempts: $count"
    elif [ -r /var/log/secure ]; then
        count=$(grep -c "Failed password" /var/log/secure 2>/dev/null || echo 0)
        echo "Failed Attempts: $count"
    else
        echo "Notice: Read permission denied or log file not found."
        echo "Run as root (sudo) to view failed login attempts."
    fi
}

main() {
    get_os_info
    get_cpu_usage
    get_memory_usage
    get_disk_usage
    get_top_processes_cpu
    get_top_processes_mem
    get_security_stats
    echo -e "\n"
}

# Execute main function
main
