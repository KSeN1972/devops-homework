#!/bin/bash
# Zabbix Agent automatic provisioning script for Vagrant

# 1. Update package cache and install zabbix-agent and python3
apt-get update -y
apt-get install -y zabbix-agent python3

# 2. Configure Zabbix Agent (allow connections from Zabbix Server)
# Allow connections from localhost and from server 192.168.1.109
sed -i 's/^Server=127.0.0.1$/Server=127.0.0.1,192.168.1.109/' /etc/zabbix/zabbix_agentd.conf

# For auto-discovery, use system hostname
sed -i 's/^# HostnameItem=system.hostname$/HostnameItem=system.hostname/' /etc/zabbix/zabbix_agentd.conf

# 3. Create directories for custom UserParameters (for different Zabbix versions)
mkdir -p /etc/zabbix/zabbix_agentd.d
mkdir -p /etc/zabbix/zabbix_agentd.conf.d

# 4. Create Bash script for custom parameters
cat > /usr/local/bin/zabbix_custom.sh << 'EOF'
#!/bin/bash
if [ "$1" == "1" ]; then
  echo "Иванов С. Н."
elif [ "$1" == "2" ]; then
  date
else
  echo "Error: use 1 or 2"
fi
EOF
chmod +x /usr/local/bin/zabbix_custom.sh

# 5. Create Python script for system info
cat > /usr/local/bin/zabbix_python.py << 'EOF'
#!/usr/bin/env python3
import sys
import platform

if len(sys.argv) > 1:
    if sys.argv[1] == "os":
        print(platform.system())
    elif sys.argv[1] == "ver":
        print(platform.release())
    else:
        print("Error: use 'os' or 'ver'")
else:
    print("Error: no argument provided")
EOF
chmod +x /usr/local/bin/zabbix_python.py

# 6. Add UserParameters to both possible directories (for compatibility)
echo 'UserParameter=my.custom.info[*],/usr/local/bin/zabbix_custom.sh $1' > /etc/zabbix/zabbix_agentd.d/userparameter_custom.conf
echo 'UserParameter=my.custom.info[*],/usr/local/bin/zabbix_custom.sh $1' > /etc/zabbix/zabbix_agentd.conf.d/userparameter_custom.conf

echo 'UserParameter=python.info[*],/usr/bin/python3 /usr/local/bin/zabbix_python.py $1' > /etc/zabbix/zabbix_agentd.d/userparameter_python.conf
echo 'UserParameter=python.info[*],/usr/bin/python3 /usr/local/bin/zabbix_python.py $1' > /etc/zabbix/zabbix_agentd.conf.d/userparameter_python.conf

# 7. Enable and restart Zabbix Agent service
systemctl enable zabbix-agent
systemctl restart zabbix-agent

echo "Zabbix Agent configured and started successfully!"
