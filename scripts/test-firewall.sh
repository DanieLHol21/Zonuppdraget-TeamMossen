#!/usr/bin/env bash
# Brandväggstest – läser testfallen från testfall.csv
# Kör: bash test-firewall.sh [källa]  (standard: elev-12)
# Svar: oppen = handskakning klar
#       avvisad = snabbt nej (RST/ICMP-fel)
#       tyst = timeout, eller stoppat av egen ut-kedja
# OBS: blockerade test ut larmar T1571 (2b) – förväntat.
set -u

KALLA="${1:-elev-12}"
CSV="$(dirname "$0")/testfall.csv"
TIMEOUT=3
LOGDIR="$(dirname "$0")/testresultat"
mkdir -p "$LOGDIR"
RESULTAT="$LOGDIR/resultat-$KALLA-$(date +%Y%m%d-%H%M%S).csv"
PASS=0; FAIL=0; SKIP=0

# TCP-test: tolkar svaret
tcp_test() {
  local fel rc
  fel=$(timeout "$TIMEOUT" bash -c "exec 3<>/dev/tcp/$1/$2" 2>&1)
  rc=$?
  if [[ $rc -eq 0 ]]; then echo "oppen"
  elif [[ $rc -eq 124 ]]; then echo "tyst"
  elif [[ $fel == *"not permitted"* ]]; then echo "tyst"
  elif [[ $fel == *"refused"* ]]; then echo "avvisad"
  elif [[ $fel == *"No route"* ]]; then echo "avvisad"
  else echo "okant"
  fi
}

# Ping: svar = oppen, inget svar = tyst
icmp_test() {
  if ping -c1 -W"$TIMEOUT" "$1" >/dev/null 2>&1
  then echo "oppen"; else echo "tyst"; fi
}

H="id,kalla,destination,port,protokoll,riktning"
echo "$H,forvantat,faktiskt" > "$RESULTAT"
echo "=== Brandväggstest – källa: $KALLA – $(date) ==="

while IFS=, read -r -u 9 id kalla dest port proto rikt forv _; do
  [[ "$id" == "id" ]] && continue
  forv="${forv%$'\r'}"
  if [[ "$kalla" != "$KALLA" ]]; then
    echo "[SKIP] $id (körs från $kalla)"; ((SKIP+=1)); continue
  fi
  case "$proto" in
    tcp)  fakt=$(tcp_test "$dest" "$port") ;;
    icmp) fakt=$(icmp_test "$dest") ;;
    *)    echo "[SKIP] $id ($proto)"; ((SKIP+=1)); continue ;;
  esac
  echo "$id,$kalla,$dest,$port,$proto,$rikt,$forv,$fakt" >> "$RESULTAT"
  if [[ "$fakt" == "$forv" ]]; then
    echo "[PASS] $id $dest:$port – förväntat $forv, faktiskt $fakt"; ((PASS+=1))
  else
    echo "[FAIL] $id $dest:$port – förväntat $forv, faktiskt $fakt"; ((FAIL+=1))
  fi
done 9< "$CSV"

echo "=== Godkända: $PASS · Underkända: $FAIL · Ej här: $SKIP ==="
echo "Resultat: $RESULTAT"
[[ $FAIL -eq 0 ]] && exit 0 || exit 1
