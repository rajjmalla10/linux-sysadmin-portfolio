#!/bin/bash
INTERVAL=30
USER_NAME="Raj"
RED="\e[31m"
GREEN="\e[32m"
RESET="\e[0m"

while true; do    
    clear
    CURRENT_DATE=$(date '+%Y-%m-%d')
    RAM_USAGE=$(free -h | grep "Mem:" | awk '{print $3 "/" $2}')
    DISK_USAGE=$(df -h / | awk 'NR==2 {print($3 "/" $4)}')
    DISK_PERCENTAGE=$(df -h / | awk 'NR==2 {print($5)}' | tr -d '%')
    CPU_IDLE=$(top -bn1 | grep "Cpu(s)" | awk '{print $8}')

    echo "-----------------------------------------"
    echo "Welcome $USER_NAME"
    echo "Today is: $CURRENT_DATE"
    echo "RAM USAGE (used/total): $RAM_USAGE"
    echo "DISK USAGE (used/total): $DISK_USAGE"
    if [ "$DISK_PERCENTAGE" -gt 80 ]; then
        COLOR=$RED
    else
        COLOR=$GREEN
    fi
    echo -e "${COLOR}Disk Usage: $DISK_PERCENTAGE%${RESET}"
    echo "CPU IDLE: $CPU_IDLE%"
    echo "------------------------------------------"
    echo "Top 3 Process consuming most RAM"
    echo "USER       PID  %RAM COMMAND"
    ps aux --sort=-%mem | awk  'NR>1 && NR<=4 {print $1, $2, $4, $11}'
    echo "------------------------------------------"
    echo "Top 3 Process consuming most RAM"
    echo "USER       PID  %CPU COMMAND"
    ps aux --sort=-%cpu | awk  'NR>1 && NR<=4 {print $1, $2, $3, $11}'
    echo ""
    echo "Service Status:"
    for service in ssh nginx cron; do 
        if systemctl is-active --quiet $service; then 
            echo -e "${GREEN}$service: Running${RESET}"
        else
            echo -e "${RED}$service: Inactive${RESET}"
        fi
    done    
    sleep $INTERVAL
done
