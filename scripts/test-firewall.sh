#!/usr/bin/env bash

# Brandväggstest - läser testfall från CSV

set -u

FIL="${1:-testfall.csv}"

PASS=0
FAIL=0
SKIP=0

if [[ ! -f "$FIL" ]]; then
    echo "Fel: Hittar inte $FIL"
    exit 1
fi

echo "=================================="
echo " BRANDVÄGGSTEST"
echo " Datum: $(date)"
echo " Server: $(hostname)"
echo "=================================="

echo "ID | Förväntat | Faktiskt | Resultat"
echo "----------------------------------"

while IFS=, read -r id kalla destination port protokoll riktning forvantat faktiskt; do

    # Hoppa över rubrik och tomma rader
    [[ "$id" == "id" || -z "$id" ]] && continue

    # Denna version testar endast TCP
    if [[ "$protokoll" != "tcp" ]]; then
        echo "$id | $forvantat | SKIP | Ej TCP"
        ((SKIP+=1))
        continue
    fi

    start=$(date +%s%N)

    timeout 4 bash -c \
        "exec 3<>/dev/tcp/$destination/$port" 2>/dev/null

    rc=$?

    ms=$(( ($(date +%s%N) - start) / 1000000 ))

    if [[ $rc -eq 0 ]]; then
        utfall="oppen"
    elif [[ $rc -eq 124 ]]; then
        utfall="tyst"
    else
        utfall="avvisad"
    fi

    if [[ "$utfall" == "$forvantat" ]]; then
        echo "[PASS] $id | $forvantat | $utfall | ${ms}ms"
        ((PASS+=1))
    else
        echo "[FAIL] $id | $forvantat | $utfall | ${ms}ms"
        ((FAIL+=1))
    fi

done < <(tail -n +2 "$FIL")

echo "=================================="
echo "SAMMANFATTNING"
echo "Godkända: $PASS"
echo "Underkända: $FAIL"
echo "Ej testade: $SKIP"
echo "=================================="

if (( FAIL > 0 )); then
    exit 1
else
    exit 0
fi
