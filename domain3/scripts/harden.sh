#!/bin/bash
LOG="/home/raj-malla/sysadmin-projects/domain3/logs/harden.log"
SYSTEMCTL="systemctl restart"
echo "Starting hardening process...."
echo "[$(date '+%Y-%m-%dT%H:%M:%S')] hardening started" >> "$LOG"

#ssh/ufw Hardening
SRC="/etc/ssh/sshd_config"
BACKUP="/etc/ssh/sshd_config.bak.$(date '+%Y-%m-%dT%H%M%S')"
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
    else 
        echo "[$(date '+%Y-%m-%dT%H:%M:%S')] Firewall Inactive!!" >> "$LOG"
        exit 1
    fi
else
    echo "[$(date '+%Y-%m-%dT%H:%M:%S')] Failed to enable firewall" >> "$LOG"
    exit 1
fi

# fail2ban config

if ! command -v fail2ban-client > /dev/null 2>&1; then
    sudo apt-get install -y fail2ban
    echo "[$(date '+%Y-%m-%dT%H:%M:%S')] fail2ban installed" >> "$LOG"
else
    echo "[$(date '+%Y-%m-%dT%H:%M:%S')] fail2ban already installed" >> "$LOG"
fi 

sudo tee /etc/fail2ban/jail.local > /dev/null << 'EOF'
[sshd]
enabled = true
port = 2244
filter = sshd
logpath = /var/log/auth.log
maxretry = 5
findtime = 10m 
bantime = 1h
EOF
echo "[$(date '+%Y-%m-%dT%H:%M:%S')] jail local configured (fail2ban)" >> "$LOG"


if ! sudo fail2ban-client -t; then 
    
    echo "[$(date '+%Y-%m-%dT%H:%M:%S')] Invalid config" >> "$LOG"
    exit 1
fi


if ! sudo systemctl enable fail2ban; then
    echo "[$(date '+%Y-%m-%dT%H:%M:%S')] Enabling Failed" >> "$LOG"
    exit 1
fi 


if sudo systemctl is-enabled --quiet fail2ban; then 
    if ! sudo systemctl start fail2ban; then 
        echo "[$(date '+%Y-%m-%dT%H:%M:%S')] Fail2ban start Failed" >> "$LOG"
        exit 1
    fi    
    echo "[$(date '+%Y-%m-%dT%H:%M:%S')] Fail2ban enable and started" >> "$LOG"
else
    echo "[$(date '+%Y-%m-%dT%H:%M:%S')] fail2ban enable verification failed" >> "$LOG"
    exit 1
fi 

if ! sudo systemctl is-active --quiet fail2ban; then 
    echo "[$(date '+%Y-%m-%dT%H:%M:%S')] fail2ban active verification failed " >> "$LOG"
    exit 1
fi 

if ! sudo fail2ban-client status sshd &> /dev/null; then 
    echo "[$(date '+%Y-%m-%dT%H:%M:%S')] sshd jail failed" >> "$LOG"
    exit 1
fi    

echo "Hardening Complete " 
echo "[$(date '+%Y-%m-%dT%H:%M:%S')] Hardening complete " >> "$LOG"
exit 0
     
