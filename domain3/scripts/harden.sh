#!/bin/bash
LOG="/home/raj-malla/sysadmin-projects/domain3/logs/harden.log"
SYSTEMCTL="systemctl restart"
echo "Starting hardening process...."
echo "[$(date '+%Y-%m-%dT%H:%M:%S')] hardening started" >> "$LOG"

#ssh/ufw Hardening
SRC="/etc/ssh/sshd_config"
BACKUP="/etc/ssh/sshd_config.bak"
PORT='s/^#Port 22/Port 2244/'
ROOT_LOGIN='s/^#PermitRootLogin prohibit-password/PermitRootLogin no/'
PASS_AUTH='s/^#PasswordAuthentication yes/PasswordAuthentication no/'
UFW_RULES=(
    "2244/tcp"
    "80/tcp"
    "443/tcp"
    )
    

sudo cp "$SRC" "$BACKUP"
echo "[$(date '+%Y-%m-%dT%H:%M:%S')] SSH config backup" >> "$LOG"
sudo sed -i "$PORT" "$SRC"
sudo sed -i "$ROOT_LOGIN" "$SRC"
sudo sed -i "$PASS_AUTH" "$SRC"


#check if changes occured or not 
if grep -qi "port 2244" "$SRC" && grep -qi "permitrootlogin no" "$SRC" && grep -qi "passwordauthentication no" "$SRC"; then 
        echo "[$(date '+%Y-%m-%dT%H:%M:%S')] Sucessfully made changes by sed" >> "$LOG"
        if sudo sshd -t; then
            sudo $SYSTEMCTL ssh
            echo "[$(date '+%Y-%m-%dT%H:%M:%S')] Sucessfully made changes on sshd_config file (valid syntax)" >> "$LOG"
        else 
            echo "[$(date '+%Y-%m-%dT%H:%M:%S')] Failed to make changes on sshd_config file (invlaid syntax)" >> "$LOG"
            exit 1
        fi    
    else
        echo  "[$(date '+%Y-%m-%dT%H:%M:%S')] Failed to make changes by sed " >> "$LOG" 
        exit 1
fi        

#ufw Hardening
sudo ufw default deny incoming 
sudo ufw default allow outgoing 
echo "[$(date '+%Y-%m-%dT%H:%M:%S')] Starting Firewall Setup" >> "$LOG"
for rules in "${UFW_RULES[@]}"; do 

    sudo ufw allow $rules
    echo "[$(date '+%Y-%m-%dT%H:%M:%S')] $rules staged" >> "$LOG"
        
done
UFW_ADDED=$(sudo ufw show added)


for rules in "${UFW_RULES[@]}"; do
    if ! echo "$UFW_ADDED" | grep -qi "$rules"; then
        echo "[$(date '+%Y-%m-%dT%H:%M:%S')] WARNING $rules missing after added" >> "$LOG"
        exit 1
    else 
        echo "[$(date '+%Y-%m-%dT%H:%M:%S')] $rules Confirmed staged" >> "$LOG"
    fi
done    
    

echo "[$(date '+%Y-%m-%dT%H:%M:%S')] Enabling ufw ..." >> "$LOG"
if sudo ufw --force enable 2>&1 | grep -qi "Firewall is active"; then 
    echo "[$(date '+%Y-%m-%dT%H:%M:%S')] Firewall enabled sucesfully!!!" >> "$LOG"
    
    UFW_STATUS=$(sudo ufw status verbose)    
    if [[ "$UFW_STATUS" == *"Status: active"* ]]; then 
        echo "[$(date '+%Y-%m-%dT%H:%M:%S')] Firewall active!!" >> "$LOG"
        exit 0
    else 
        echo "[$(date '+%Y-%m-%dT%H:%M:%S')] Firewall Inactive!!" >> "$LOG"
        exit 1
    fi
else
    echo "[$(date '+%Y-%m-%dT%H:%M:%S')] Failed to enable firewall" >> "$LOG"
    exit 1
fi






