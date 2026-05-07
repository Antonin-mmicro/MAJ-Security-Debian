#!/bin/bash
set -euo pipefail
if [ "$EUID" -ne 0 ]; then
    echo "Please run as root"
    exit 1
fi

if [ ! -f /etc/debian_version ]; then
    echo "Erreur : ce système n'est pas Debian."
    exit 1
fi

CODENAME=$(lsb_release -cs 2>/dev/null || true)

if [ -z "$CODENAME" ]; then
    CODENAME=$(grep VERSION_CODENAME /etc/os-release | cut -d'=' -f2)
fi

if [ -z "$CODENAME" ]; then
    echo "Erreur : impossible de détecter la version de Debian."
    exit 1
fi

FICHIER="/etc/apt/sources.list.d/security.list"

cat > "$FICHIER" <<EOF
# Debian Security - $CODENAME

deb http://security.debian.org/debian-security ${CODENAME}-security main contrib non-free non-free-firmware
EOF

echo "Version détectée : Debian $CODENAME"
echo "Fichier créé : $FICHIER"
echo ""
cat "$FICHIER"

OPTIONS="-o quiet=1 -o APT::Get::List-Cleanup=false -o Dir::Etc::SourceList=/etc/apt/sources.list.d/security.list -o Dir::Etc::SourceParts=/dev/null"

{ # try
    apt $OPTIONS update > /dev/null 2>&1
    UPDATES=$(apt list --upgradable 2>/dev/null | grep -c "\-security" || true)
    if [ "$UPDATES" -gt 0 ]; then
        echo "$UPDATES mise(s) a jour de securite disponible(s)"
        echo "Mise a jour en cours..."
        { # try
            apt $OPTIONS upgrade -y > /dev/null 2>&1
            echo "Mise a jour terminee"
        } || { # catch
            echo "Failed to upgrade packages."
            exit 1
        }
    else
        echo "Systeme deja a jour"
    fi
} || { # catch
    echo "Failed to update package lists."
    exit 1
}