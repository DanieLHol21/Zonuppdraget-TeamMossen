# Testfallslista – elev-12

Testfallen i `testfall.csv` är skrivna **innan** testerna körs (workshop 2, 29/10). Id:t pekar på raden i `docs/network/zonmodell.md` (avsnitt 3, flödestabellen): `-till` ska släppas igenom, `-nek` ska stoppas.

**Uppdaterad 19/11 (vecka 7):** D5 togs bort 12/11, så D5-till blev **D5-bort** (514 ska nu vara stängd). Ny rad F13c (ctf → tcp/7512) gav testfallet **F13c-nek**.

**Uppdaterad 28/11 (efter muntlig validering):**
- `test-firewall.sh` läser nu testfallen från `testfall.csv` i stället för att ha dem i skriptet, och skiljer på **tyst** och **avvisad**.
- **F11d** (tcp/443 ut) gällde hela internet. Nu går 443 bara till två fasta Rocky-speglar, och `dnf` är låst till dem. `F11d-till` pekar därför på en spegel i stället för `mirrors.rockylinux.org`.
- Nya testfall: **F11d-till2**, **F11d-nek443** och **Lo-avvisad**.

## Så körs testet

| Var | Kommando | Kör raderna med källa |
|---|---|---|
| elev-12 | `bash ~/scripts/test-firewall.sh` | `elev-12` |
| jump | `bash ~/test-firewall.sh jump` (kopiera skriptet och csv-filen dit först) | `jump` |

Rader med en annan källa visas som `[SKIP]`. Varje körning sparar förväntat och faktiskt utfall i `testresultat/resultat-<källa>-<datum>.csv`. Slutkoden är 1 om något test är underkänt.

Skriptet ska köras **efter varje regeländring** i `zon.nft`.

## Så tolkas svaret

- **Riktning:** in eller ut, sett från servern vars regel testas (elev-12).
- **Källa:** där testet körs. `jump` körs på jump, `elev-12` på elev-12, `kamrat` på en teamkamrats server i teamnätet och `egen-dator` med `curl` från internet.

| Förväntat | Betyder | Hur skriptet ser det |
|---|---|---|
| *oppen* | Handskakningen blir klar | Returkod 0 |
| *tyst* | Inget svar – paketet släpps (`policy drop`) | Returkod 124 (timeout efter 3 s), eller felet *Operation not permitted* när min egen ut-kedja stoppar paketet |
| *avvisad* | Snabbt nej – RST eller ICMP-fel | Felet *Connection refused* eller *No route to host* |

Ett svar som inte passar någon av dem blir *okant* och räknas som underkänt.

## Varför vi förväntar oss det vi gör

| Testfall | Förväntat | Varför |
|---|---|---|
| F3-till, F14-till | oppen | Regel F3 (SSH) och F14 (ping) släpper in från jump 172.20.1.2 |
| F3-nek, F1-nek, Nek-in | tyst | Ingen regel för porten från jump på eth1 → `policy drop` i kedjan in, utan svar |
| F13c-nek | tyst | F13c släpper bara in ctf 172.20.1.10 på tcp/7512 – från jump stoppas det av `policy drop` |
| F1-till | oppen | Webb från internet in på eth0 – passerar molnet (regel F1) och värden (`iif "eth0"`) |
| F11b-till, F7a-till | oppen | Utgående regler finns; mottagaren lyssnar |
| F11d-till, F11d-till2 | oppen | F11d släpper ut tcp/443 bara till de två Rocky-speglarna (137.226.34.46, 82.98.66.230) |
| F11d-nek443 | tyst | 443 till alla andra adresser stoppas – samma väg som exfiltreringen i U6.5 använde |
| F11b-nek | tyst | DNS bara till Hetzners resolvrar – 8.8.8.8 stoppas i kedjan ut |
| F11d-nek | tyst | tcp/80 ut stoppas |
| D5-bort | tyst | D5 (tcp/514) är borttagen 12/11 – loggarna går bara över TLS (F7a) |
| D5-nek, F7a-nek | tyst | Mot log släpps bara 6514 – 80 och 22 stoppas i kedjan ut |
| FL03-nek | tyst | Baslinjens FL-03 (elev → ctf) är stängd |
| Team-nek-ut | tyst | Elev → elev i teamnätet nekas – stoppas i kedjan ut på elev-12 |
| Team-nek-in, F14-nek | tyst | Elev → elev nekas – stoppas i kedjan in på elev-12 (ping bara från jump) |
| Lo-avvisad | avvisad | `lo` är tillåtet och port 1 är stängd, så kärnan svarar med RST. Visar att skriptet skiljer avvisad från tyst |

**Krav från läraren:** minst ett testfall mellan två servrar i teamnätet 10.40.6.0/24 – Team-nek-ut, Team-nek-in och F14-nek.

## Uppdateringsspeglar (F11d)

- `dnf` använde `mirrors.rockylinux.org`, som svarar med en lista över många speglar som kan ändras. Därför gick det inte att begränsa 443 på det sättet.
- Repona `baseos`, `appstream` och `extras` har nu `baseurl` till två fasta speglar och ingen `mirrorlist`:
  - `ftp.halifax.rwth-aachen.de` (137.226.34.46)
  - `mirror.plusline.net` (82.98.66.230)
- Kontrollerat: `repomd.xml` gav 200 för alla tre repona på båda speglarna, och `dnf makecache` fungerar med den nya regeln.
- Om en spegel byter adress blir `F11d-till` eller `F11d-till2` underkänt. Då ska adressen i `zon.nft` uppdateras.
- Säkerhetskopior: `/root/yum.repos.d.bak` (repona) och `/etc/nftables/zon.nft.bak6` (regelverket före ändringen).

## Rader som inte testas med skriptet

| Rad | Varför | Hur den kontrolleras i stället |
|---|---|---|
| F11a (DNS udp), F11c (NTP udp) | Skriptet provar TCP-anslutningar; UDP har ingen handskakning | `getent hosts mirrors.rockylinux.org` och `chronyc burst 1/1; chronyc sources` |
| D6 (DHCP) | UDP, och syns först när lånet förnyas | `ip -br addr` efter omstart – alla nätkort har adress |
| F13a, F13b, F13c | Källan är ctf, som vi inte kan köra skript på | Kursens kontroller: `kontrollera U4.1` (F13a), `kontrollera U7.2` (F13b), `kontrollera U7.3` (F13c) |
| F2, F4a, F4b, F5, F7b | Reglerna ligger på kursens servrar (jump, log, wazuh), inte på elev-12 | – (ej vår server) |
| F6a, F6b, F7c–e, F8, F9, F10, F12a–f | Zonerna finns inte i labbet | – (planerad) |

## Senaste körning (28/11)

| Var | Resultat |
|---|---|
| elev-12 | 13 av 13 godkända (efter ändringen av F11d) |
| jump | 6 av 6 godkända |

Resultatfilerna ligger i `scripts/testresultat/`.
