#!/bin/bash

MODE=$1

reset_all() {
    iptables -F
    iptables -P INPUT ACCEPT
    iptables -P FORWARD ACCEPT
    iptables -P OUTPUT ACCEPT

    ip6tables -F
    ip6tables -P INPUT ACCEPT
    ip6tables -P FORWARD ACCEPT
    ip6tables -P OUTPUT ACCEPT
}

apply_base_ipv4() {
    iptables -P OUTPUT DROP
    iptables -A OUTPUT -o lo -j ACCEPT
    iptables -A OUTPUT -m conntrack --ctstate RELATED,ESTABLISHED -j ACCEPT
    iptables -A OUTPUT -d 10.0.0.0/8 -j ACCEPT
    iptables -A OUTPUT -p udp --dport 51820 -j ACCEPT
    iptables -A OUTPUT -p udp --dport 53 -j ACCEPT
    iptables -A OUTPUT -p tcp --dport 53 -j ACCEPT
    iptables -A OUTPUT -p icmp -j ACCEPT
}

apply_base_ipv6() {
    ip6tables -P OUTPUT DROP
    ip6tables -A OUTPUT -o lo -j ACCEPT
    ip6tables -A OUTPUT -m conntrack --ctstate RELATED,ESTABLISHED -j ACCEPT
    ip6tables -A OUTPUT -p udp --dport 51820 -j ACCEPT
    ip6tables -A OUTPUT -p udp --dport 53 -j ACCEPT
    ip6tables -A OUTPUT -p tcp --dport 53 -j ACCEPT
    ip6tables -A OUTPUT -p ipv6-icmp -j ACCEPT
}

case "$MODE" in
    strict)
        echo "[+] Applying STRICT DMZ policy..."
        reset_all
        apply_base_ipv4
        apply_base_ipv6
        echo "[+] Strict mode enabled."
        ;;
    maintenance)
        echo "[+] Applying MAINTENANCE policy..."
        reset_all
        apply_base_ipv4
        iptables -A OUTPUT -p tcp --dport 80 -j ACCEPT
        iptables -A OUTPUT -p tcp --dport 443 -j ACCEPT
        apply_base_ipv6
        ip6tables -A OUTPUT -p tcp --dport 80 -j ACCEPT
        ip6tables -A OUTPUT -p tcp --dport 443 -j ACCEPT
        echo "[+] Maintenance mode enabled."
        ;;
    open)
        echo "[+] Opening all traffic..."
        reset_all
        echo "[+] Firewall fully open."
        ;;
    *)
        echo "Usage: firewall.sh {strict|maintenance|open}"
        ;;
esac
