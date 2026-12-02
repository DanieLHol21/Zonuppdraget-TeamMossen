#!/usr/bin/env bash
# Verifieringsskript för Person 1 – Härdning av SSH och konton
# Omkörbart (läser enbart aktiv konfiguration utan att ändra systemet)

set -euo pipefail

FEL=0

kontrollera() {
    local beskrivning="$1"
    local status="$2"
    if [ "$status" -eq 0 ]; then
        echo "[OK]      $beskrivning"
    else
        echo "[AVVIKER] $beskrivning"
        FEL=1
    fi
}

echo "=== Verifierar SSH-konfiguration och konton (Person 1) ==="

# 1. Kontrollera att PasswordAuthentication är avstängt i aktiv sshd-konfiguration
SSHD_CONF=$(sudo sshd -T 2>/dev/null)

echo "$SSHD_CONF" | grep -q "^passwordauthentication no$"
kontrollera "SSH: PasswordAuthentication är 'no'" $?

echo "$SSHD_CONF" | grep -q "^pubkeyauthentication yes$"
kontrollera "SSH: PubkeyAuthentication är 'yes'" $?

# 2. Kontrollera MaxAuthTries och X11Forwarding
MAX_TRIES=$(echo "$SSHD_CONF" | awk '/^maxauthtries / {print $2}')
if [ -n "$MAX_TRIES" ] && [ "$MAX_TRIES" -le 4 ]; then
    kontrollera "SSH: MaxAuthTries är begränsat ($MAX_TRIES <= 4)" 0
else
    kontrollera "SSH: MaxAuthTries är för högt eller saknas ($MAX_TRIES)" 1
fi

echo "$SSHD_CONF" | grep -q "^x11forwarding no$"
kontrollera "SSH: X11Forwarding är 'no'" $?

# 3. Kontrollera att endast root har UID 0
UID0_KONTON=$(awk -F: '$3 == 0 {print $1}' /etc/passwd | tr '\n' ' ' | xargs)
if [ "$UID0_KONTON" = "root" ]; then
    kontrollera "Konton: Endast 'root' har UID 0" 0
else
    kontrollera "Konton: Oväntade UID 0-konton hittades ($UID0_KONTON)" 1
fi

# 4. Kontrollera medlemmar i sudo-gruppen (wheel)
WHEEL_MEDLEMMAR=$(getent group wheel | awk -F: '{print $4}')
if [ "$WHEEL_MEDLEMMAR" = "student" ]; then
    kontrollera "Sudo: Endast 'student' är medlem i wheel-gruppen" 0
else
    kontrollera "Sudo: Kontrollera medlemmar i wheel-gruppen ($WHEEL_MEDLEMMAR)" 1
fi

# 5. Kontrollera att inga tjänstekonton under UID 1000 (förutom root/sync/shutdown/halt) har interaktivt skal
FEL_SKAL=$(awk -F: '$3 > 0 && $3 < 1000 && $7 !~ /(nologin|false|sync|shutdown|halt)$/ {print $1}' /etc/passwd)
if [ -z "$FEL_SKAL" ]; then
    kontrollera "Konton: Inga systemkonton har interaktivt inloggningsskal" 0
else
    kontrollera "Konton: Systemkonton med interaktivt skal hittades ($FEL_SKAL)" 1
fi

echo "========================================================"
if [ "$FEL" -eq 0 ]; then
    echo "RESULTAT: Alla kontroller för Person 1 godkända."
    exit 0
else
    echo "RESULTAT: Minst en kontroll avvek – se rader märkta [AVVIKER]."
    exit 1
fi
