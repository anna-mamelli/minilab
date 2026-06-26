#!/bin/bash
# Mise a jour de tout le parc MiniLab depuis gw (root + cle SSH)
KEY="/root/.ssh/parc_key"

declare -A PARC=(
    ["srv1"]="192.168.15.253"
    ["srv2"]="192.168.15.252"
    ["client1"]="192.168.15.50"
)

echo "=== Mise a jour du parc MiniLab - $(date) ==="

for nom in "${!PARC[@]}"; do
    ip="${PARC[$nom]}"
    echo ""
    echo "----- $nom ($ip) -----"
    if ssh -i "$KEY" -o ConnectTimeout=5 -o BatchMode=yes "root@$ip" \
        "apt-get update -qq && apt-get -y upgrade"; then
        echo "[OK] $nom mis a jour"
    else
        echo "[ECHEC] $nom injoignable ou erreur"
    fi
done

echo ""
echo "=== Mise a jour gw (local) ==="
apt-get update -qq && apt-get -y upgrade
echo ""
echo "=== Termine ==="
