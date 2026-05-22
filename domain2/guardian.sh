 #!/bin/bash

NOW=$(date '+%Y-%m-%d %H:%M:%S')
SYSTEMCTL=/usr/bin/systemctl
LOGFILE="/home/raj-malla/sysadmin-projects/domain2/service_errors.log"
SERVICES=("ssh" "nginx" "cron")
for service in "${SERVICES[@]}"; do
    if $SYSTEMCTL is-active --quiet "$service";then 
        echo "[$(date '+%Y-%m-%d %H:%M:%S')] $service is healthy" >> "$LOGFILE"
    else

        echo "[$(date '+%Y-%m-%d %H:%M:%S')] ALERT: $service is Down - Attempting restart" >> "$LOGFILE"

        sudo $SYSTEMCTL start "$service"
        
        /usr/bin/sleep 2

        if $SYSTEMCTL is-active --quiet "$service"; then
            echo "[$(date '+%Y-%m-%d %H:%M:%S')] $service was restored" >> "$LOGFILE"
        else 
            echo "[$(date '+%Y-%m-%d %H:%M:%S')] Failed to Restore the $service-session" >> "$LOGFILE"

        fi    
    fi  
done    
