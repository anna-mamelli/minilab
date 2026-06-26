#!/bin/bash
# Pare-feu iptables - passerelle MiniLab
# WAN = ens33 (Internet) | LAN = ens37 (192.168.15.254)

WAN="ens33"
LAN="ens37"
VPN_PORT="1194"        # OpenVPN (UDP)

# --- Remise à zéro ---
iptables -F
iptables -t nat -F

# --- Politique par défaut : tout bloqué ---
iptables -P INPUT DROP
iptables -P FORWARD DROP
iptables -P OUTPUT ACCEPT

# --- INPUT ---
iptables -A INPUT -i lo -j ACCEPT                                   # boucle locale
iptables -A INPUT -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT
iptables -A INPUT -m conntrack --ctstate INVALID -j DROP
iptables -A INPUT -i $LAN -j ACCEPT                                 # LAN de confiance
iptables -A INPUT -i $WAN -p udp --dport $VPN_PORT -j ACCEPT        # VPN seul côté WAN
iptables -A INPUT -i tun+ -j ACCEPT                                 # trafic du tunnel VPN
iptables -A INPUT -p icmp --icmp-type echo-request -m limit --limit 5/second -j ACCEPT

# --- FORWARD (routage) ---
iptables -A FORWARD -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT
iptables -A FORWARD -i $LAN -o $WAN -j ACCEPT                       # LAN -> Internet
iptables -A FORWARD -i tun+ -o $LAN -j ACCEPT                       # VPN -> LAN
iptables -A FORWARD -i $LAN -o tun+ -j ACCEPT                       # LAN -> VPN

# --- NAT : sortie Internet ---
iptables -t nat -A POSTROUTING -o $WAN -j MASQUERADE

echo "Pare-feu applique."
