# Molnbrandvägg – implementerade regler

**Underlag:** flödestabellen i `docs/network/zonmodell.md` (avsnitt 3). Bara flöden som filtreras i molnplattformen har regler här. Privata flöden (F3–F10, F13, F14) filtreras bara på värden, eftersom de går över det privata nätet och inte passerar molnbrandväggen.

Senast uppdaterad: 2 december 2026 (F11d begränsad till två uppdateringsspeglar).

## Standardregler

Kursens standardregler (tidigare regel 1–4) släppte in tcp 1–21 och 23–65535, all udp och icmp. De avvek från flödestabellen och är borttagna efter bekräftelse från Peter. All inkommande trafik nekas nu utom F1.

## Regler

Så här ser `moln brandvägg regel lista` ut 2026-12-02:

| Regel | Riktning | Protokoll | Port | Källa/mål | Flöde | Tillåt/neka |
|---|---|---|---|---|---|---|
| 1 | in | tcp | 80 | 0.0.0.0/0 | F1 | Tillåt |
| 2 | ut | udp | 53 | 185.12.64.1 | F11a | Tillåt |
| 3 | ut | udp | 53 | 185.12.64.2 | F11a | Tillåt |
| 4 | ut | tcp | 53 | 185.12.64.1 | F11b | Tillåt |
| 5 | ut | tcp | 53 | 185.12.64.2 | F11b | Tillåt |
| 6 | ut | udp | 123 | 213.239.239.164 | F11c | Tillåt |
| 7 | ut | udp | 123 | 213.239.239.165 | F11c | Tillåt |
| 8 | ut | udp | 123 | 213.239.239.166 | F11c | Tillåt |
| 9 | ut | tcp | 443 | 137.226.34.46 (ftp.halifax.rwth-aachen.de) | F11d | Tillåt |
| 10 | ut | tcp | 443 | 82.98.66.230 (mirror.plusline.net) | F11d | Tillåt |

Utgående trafik som inte står i tabellen nekas (`moln brandvägg regel lista` visar "implicit neka"). ICMP inkommande nekas eftersom det inte står i flödestabellen.

## Ändring 2026-12-02: F11d begränsad

- **Före:** regel 6, `ut tcp 443 0.0.0.0/0` – tcp/443 ut mot hela internet.
- **Varför ändrat:** 443 ut mot hela internet är samma väg som exfiltreringen i U6.5 använde (återkoppling från muntlig validering). Värdbrandväggen (`zon.nft`) begränsades redan 28/11, men molnlagret släppte fortfarande allt.
- **Så gjordes det:** först lades två nya regler till för speglarna (nu regel 9 och 10), sedan togs den breda regeln bort. Uppdateringarna var alltså aldrig avstängda.
- **Nu:** tcp/443 ut går bara till de två Rocky-speglarna i både molnet och värden. dnf är inställt på samma två speglar (`baseurl=`, ändrat 28/11).
- **Om en spegel byter adress:** ändra flödestabellen först, sedan molnregeln och `zon.nft`, och kör testskriptet.

## Verifiering

**2026-12-02, efter ändringen** – `bash scripts/test-firewall.sh` på elev-12: 13 godkända, 0 underkända (`scripts/testresultat/resultat-elev-12-20261202-071952.csv`).

- **F11d:** F11d-till (ftp.halifax.rwth-aachen.de:443) och F11d-till2 (mirror.plusline.net:443) → oppen. F11d-nek443 (1.1.1.1:443) → tyst.
- **F11b (DNS över tcp):** F11b-till (185.12.64.1 tcp/53) → oppen. F11b-nek (8.8.8.8:53) → tyst.
- **dnf fungerar:** `sudo dnf makecache` → BaseOS, AppStream och Extras hämtade, "Metadata cache created."

**2026-10-26, före begränsningen** (från teamets elevserver):

- **Utgående neka:** `curl -m 5 http://example.com` gav timeout, så tcp/80 ut är nekat.
- **F11d:** `curl -sI https://example.com` gav HTTP/2 200. *(Gäller inte längre – example.com är inte en uppdateringsspegel och nekas nu.)*
- **F11a (DNS):** `getent ahostsv4 example.com` gav adresser.
- **F11c (NTP):** efter `chronyc burst` var LastRx 4 sekunder med ett nytt sample, så udp/123 når tidsservrarna.
- **F1 (inkommande tcp/80):** `curl -I http://2.28.98.110` från egen dator → HTTP/1.1 200 OK (se spårbarhetslistan).

## Beslut och öppna frågor

- **Regel 1–4 (standard):** borttagna efter Peters bekräftelse. SSH från jump och ctf-kontrollerna går över det privata nätet 172.20.1.0/24 och påverkas inte, men filtreras på servern med nftables.
- **F2 (SSH in):** gäller jump i Admin-zonen, inte elevservern, så den har ingen regel här.
- **F11d:** begränsad till två fasta speglar 2026-12-02 (se ovan). Den öppna frågan om varierande speglar är löst genom att dnf använder fasta `baseurl=` i stället för `mirrorlist`.
- **NTP:** tabellen anger ntp.hetzner.com, men chrony använder just nu ntp2.hetzner.de. Båda pekar på 213.239.239.165, och reglerna täcker alla tre adresserna.
