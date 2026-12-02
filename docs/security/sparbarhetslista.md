# Spårbarhetslista – från flödestabell till regel

Listan visar vilken regel som hör till vilken rad i flödestabellen (`docs/network/zonmodell.md`, avsnitt 3), i vilket lager den ligger och om den är testad. Mallen kommer från studieguiden för vecka 4.

- **Riktning** = in eller ut, sett från servern där regeln ligger.
- **Lager:** *värd* = nftables på elevservern (`configs/nftables/zon.nft`) · *moln* = Hetzners molnbrandvägg (`moln brandvägg regel lista`).
- **Regelns identifierare:** kommentaren i nftables, eller beskrivningen i molnregeln. Båda börjar med radens id.
- **Status:** *planerad* = inte byggd · *implementerad* = regeln finns · *verifierad* = ett test visar att den fungerar.
- **Server:** elev-12 (eth0 2.28.98.110, eth1 172.20.1.112, eth2 10.40.6.4). Regelfilen är densamma på teamets alla elevservrar.

Senast uppdaterad: 2 december 2026 (F11d begränsad till två uppdateringsspeglar i både värd och moln, F11b verifierad, F11c i molnet rättad till tre adresser, skäl för F6 och F9 uppdaterade).

## 1. Regler som är byggda

### Värden – kedjan `in`

| Rad-id | Riktning | Källa | Mål | Proto/port | Lager | Regelns identifierare | Loggar? | Status |
|---|---|---|---|---|---|---|---|---|
| F3 (D1) | in | jump 172.20.1.2 | elevservern (eth1) | tcp/22 | värd | `"F3 SSH från jump (D1)"` | nej | verifierad – ny inloggning via jump efter laddning och efter omstart |
| F13a (D2) | in | ctf 172.20.1.10 | elevservern (eth1) | tcp/22 | värd | `"F13a kontroll från ctf (D2)"` | nej | verifierad – `kontrollera U4.1` loggar in från ctf |
| F1 | in | internet (eth0) | elevservern, publik adress | tcp/80 | värd | `"F1 webb från internet"` | nej | verifierad – `curl -I http://2.28.98.110` från egen dator via internet → HTTP/1.1 200 OK |
| F13b | in | ctf 172.20.1.10 | elevservern (eth1) | tcp/80 | värd | `"F13b webbkontroll från ctf"` | nej | verifierad – `kontrollera U7.2`: ctf hämtar /zon/kvitto.txt (17/11) |
| F13c | in | ctf 172.20.1.10 | elevservern (eth1) | tcp/7512 (7500 + elevnummer) | värd | `"F13c zonvaktkontroll från ctf (U7.3)"` | nej | verifierad – `kontrollera U7.3`: ctf når zonvakt (17/11); från jump → tyst (`test-firewall-in.sh`) |
| F14 | in | jump 172.20.1.2 | elevservern (eth1) | icmp echo-request | värd | `"F14 ping från jump"` | nej | verifierad – `ping -c2 172.20.1.112` från jump → 0 % packet loss |
| Nekanderegel | in | alla övriga | elevservern | alla | värd | `"ZON-IN-DROP "` (loggregel) + `policy drop` | **ja** | verifierad – SSH från 172.20.1.203 → tyst (`kontrollera U4.1`); nekad rad framme på log (`kontrollera U4.2`) |

### Värden – kedjan `ut`

| Rad-id | Riktning | Källa | Mål | Proto/port | Lager | Regelns identifierare | Loggar? | Status |
|---|---|---|---|---|---|---|---|---|
| F11a–b (D3) | ut | elevservern | 185.12.64.1, 185.12.64.2 | udp/53, tcp/53 | värd | `"F11a-b DNS (D3)"` | nej | verifierad – `getent hosts mirrors.rockylinux.org` svarar |
| F11c (D4) | ut | elevservern | internet via eth0 | udp/123 | värd | `"F11c NTP (D4)"` | nej | verifierad – `chronyc burst` → LastRx 5 s |
| F11d (D7) | ut | elevservern | Rocky-speglarna 137.226.34.46, 82.98.66.230 via eth0 | tcp/443 | värd | `"F11d uppdateringar (D7) bara Rocky-speglarna"` | nej | verifierad 2/12 – testskriptet: F11d-till och F11d-till2 → oppen, F11d-nek443 (1.1.1.1:443) → tyst (`scripts/testresultat/resultat-elev-12-20261202-071952.csv`) |
| ~~D5~~ | ut | elevservern | log 172.20.1.58 | tcp/514 | värd | – | – | **borttagen 12/11** – ersatt av F7a (TLS 6514). Kontroll före: `ss -tnp` visade bara :6514. Test efter: tcp/514 ut → tyst. |
| F7a | ut | elevservern | log 172.20.1.58 | tcp/6514 | värd | `"F7a loggar till log TLS"` | nej | verifierad – loggar når Wazuh över TLS (vecka 5–7) |
| D6 | ut | elevservern | DHCP-servern: 172.31.1.1 (eth0), 172.20.0.1 (eth1), 10.40.6.1 (eth2) | udp 68 → 67 | värd | `"D6 DHCP"` | nej | implementerad – syns först när lånet (24 h) förnyas |
| Nekanderegel | ut | elevservern | alla övriga | alla | värd | `"ZON-UT-DROP "` (loggregel) + `policy drop` | **ja** | verifierad – ut till ctf 172.20.1.10:8081 → tyst (124); ping till teamkamrat 10.40.6.3 → stoppad; `kontrollera U4.1` |

### Molnet

| Rad-id | Riktning | Källa | Mål | Proto/port | Lager | Regelns identifierare | Loggar? | Status |
|---|---|---|---|---|---|---|---|---|
| F1 | in | 0.0.0.0/0 | elevservern | tcp/80 | moln | `"F1 webb från internet"` | nej | verifierad – samma test: trafiken passerar molnet och värden; regeln granskad av `kontrollera U4.4` |
| F11a | ut | elevservern | 185.12.64.1/32, 185.12.64.2/32 | udp/53 | moln | `"F11a DNS"` (två regler) | nej | verifierad – DNS svarar efter U4.4 |
| F11b | ut | elevservern | 185.12.64.1/32, 185.12.64.2/32 | tcp/53 | moln | `"F11b DNS tcp"` (två regler) | nej | verifierad 2/12 – testskriptet: F11b-till (185.12.64.1 tcp/53) → oppen |
| F11c | ut | elevservern | 213.239.239.164/32, .165/32, .166/32 | udp/123 | moln | `"F11c NTP"` (tre regler) | nej | verifierad – `chronyc burst` efter U4.4 |
| F11d | ut | elevservern | 137.226.34.46/32, 82.98.66.230/32 | tcp/443 | moln | `"F11d uppdateringar rwth-aachen"`, `"F11d uppdateringar plusline"` (två regler) | nej | verifierad 2/12 – den breda regeln (0.0.0.0/0) borttagen; testskriptet: båda speglarna → oppen, 1.1.1.1:443 → tyst |
| Nekanderegel | in + ut | övrigt | övrigt | alla | moln | inbyggt: bara det som står i reglerna släpps | nej (molnet loggar inte) | implementerad – kursens startregler borttagna; "Utgående: bara det som står i ut-reglerna" |

Molnet filtrerar bara eth0 (internet). Rader i labbnätet och teamnätet finns därför bara i värdlagret.

## 2. Rader som inte är regler på elevservern

| Rad-id | Varför ingen regel på elevservern | Status |
|---|---|---|
| F2 | Internet → jump. Filtreras på jump, som är kursens server. | ej vår server |
| F4a, F4b, F5 | jump → log/wazuh. Filtreras på log och wazuh, kursens servrar. | ej vår server |
| F7b | jump → log. Filtreras på jump och log. | ej vår server |
| F6a, F6b | jump → Server, Data tcp/22. Subnäten finns i labbet (10.40.6.0/27 och 10.40.6.48/29), men ingen server ligger i Data-zonen och teamets servrar nås i dag från jump över labbnätet (F3). Införs som regel när servrarna flyttas till zonsubnäten. | planerad – medvetet uppskjuten 2/12 |
| F7c, F7d, F7e | Server, Data, Klient → log. Zonerna finns inte i labbet. | planerad |
| F8 | DMZ → Server tcp/8080. Teamet väljer vilka servrar som spelar DMZ och Server. | planerad |
| F9 | Server → Data tcp/5432. Det finns ingen databasserver i labbet, så flödet har ingen mottagare. En regel utan mottagare går inte att testa. Införs när databasen byggs. | planerad – medvetet uppskjuten 2/12 |
| F10 | Klient → DMZ. Zonen finns inte i labbet. | planerad |
| F12a–f | Klient, Gäst → internet. Zonerna finns inte i labbet. | planerad |
