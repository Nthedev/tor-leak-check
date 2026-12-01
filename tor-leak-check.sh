#!/usr/bin/bash
set -euo pipefail

if [[ $EUID -ne 0 ]]; then
    echo "Please run again as root: sudo $0" >&2
    exit 1
fi

## Add Safe Configuration option in new .conf file
ls /etc/tor/torrc.d >/dev/null || sudo mkdir -p /etc/tor/torrc.d
sudo touch /etc/tor/torrc.d/no-leaks.conf
if ! sudo grep -q "SafeSocks 1" /etc/tor/torrc.d/no-leaks.conf; then
    echo "SafeSocks 1" | sudo tee -a /etc/tor/torrc.d/no-leaks.conf >/dev/null
fi
if ! sudo grep -q "no-leaks.conf" /etc/tor/torrc; then
    echo "%include /etc/tor/torrc.d/no-leaks.conf" | sudo tee -a /etc/tor/torrc > /dev/null
fi
echo "Added Tor safe configuration option"

## Start tor
if ! systemctl is-active --quiet tor; then
    echo "Starting Tor (requires privileges)"
    sudo systemctl start tor || { echo "Failed to start Tor"; exit 1; }
else sudo systemctl reload-or-restart tor
fi
sleep 1

finished=false

for ((attempt = 1; attempt <= 15; attempt++)); do
    if systemctl is-active --quiet tor; then
    finished=true
    break
    fi
    sleep 1
done

if [[ $finished == false ]]; then
    echo "Tor failed to start"
    exit 1
fi

## Fetch "normal" ip address and ip address after routing traffic through tor
ip=$(curl -s --max-time 10 https://api.ipify.org)
ipv6=$(curl -s --max-time 10 https://api6.ipify.org)
printf "Public ip address:\nipv4: %s \n ipv6: %s\n" "$ip" "$ipv6"

torip=$(torsocks curl -s --max-time 10 https://api.ipify.org)
toripv6=$(torsocks curl -s --max-time 10 https://api6.ipify.org)
printf "Anonymized ip address:\nipv4: %s \n ipv6: %s" "$torip" "$toripv6"


## Check if a request came back empty and check if the tor ip address matches the user's public ip address indicating a tor leak 
if [[ "$ip" = "" ]]; then
    echo "IPv4 is not working"
elif [[ "$torip" = "" ]]; then
    echo "tor IPv4 is not working" 
elif [[ "$ip" != "$torip" ]]; then 
    echo "No IPv4 leaks detected"
else echo "IPv4 leak detected"
    exit 1
fi

if [[ "$ipv6" = "" ]]; then
    echo "IPv6 is not working"
elif [[ "$toripv6" = "" ]]; then
    echo "tor IPv6 is not working"
elif [[ "$ipv6" != "$toripv6" ]]; then
    echo "No IPv6 leaks detected"
else echo "IPv6 leak detected"
    exit 1
fi


## Use ipleak.net to check for other ip leaking vectors (Web-RTC, DNS, etc.)

printf "If you would like to route your browser traffic through tor, use the official tor browser, then visit https://ipleak.net and https://check.torproject.org \n"
