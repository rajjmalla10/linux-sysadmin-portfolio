# Sys Automation Project

A Linux system administration project focoused on monitoring, service recovery, and system hardening using bash scripting.

---

## Project Structure

### domain1 - System Health Monitor
Real-time system monitoring script.

**Features:**
- RAM and disk usage tracking
- Color coded disk alerts (red >80%)
- CPU idle percentage
- Top 3 processes by CPU and RAM
- Critical service status monitoring
- Auto-refreshes every 4 seconds

## Usage
chmod +x syscheck.sh
./syscheck.sh

### domain2 - Service Guardian 

Real-time service monitoring and auto recovery script. 

**Features:**
- Monitor ssh, ngnix, cron services 
- Detects service failures 
- Automatically restarts failed services 
- Logs services status and recovery actions 
- Tracks Services health over time

## Usage: 
chmod +x domain2/guardian.sh 
./domain2/guardian.sh

## doamin3 - System Hardening Automation 
Linux secuirty hardening script. 

**Features:**
- SSH hardening (port changes, disable root login, disable password auth)
- UFW firewall configuration 
- Firewall rule validation 
- Backup of SSH configuration before changes 

Usage: 
chmod +x domain3/scripts/harden.sh
sudo ./domain3/scripts/harden.sh


## Skills demonstrated
- Bash scripting
- Linux system monitoring
- Process management
- Service administration
- Security Hardening practices
