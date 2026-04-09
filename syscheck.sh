#!/bin/bash
USER_NAME="Raj"
CURRENT_DATE=$(date '+%Y-%m-%d')
RAM_USAGE=$(free -h | grep "Mem:" | awk '{print $3 "/" $2}')

echo "-----------------------------------------"
echo "Welcome $USER_NAME"
echo "Today is: $CURRENT_DATE"
echo "RAM USAGE (used/total): $RAM_USAGE"
echo "------------------------------------------"
