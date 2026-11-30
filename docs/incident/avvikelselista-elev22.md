# Avvikelselista – elev-22 (huvudfall)
 
**Underlag:** `U8.1-scenario.pcap` (elev-22) – 762 paket, 2026-11-18 11:14:22–11:17:26 UTC
**Tidsreferens:** UTC ur fångsten (Wireshark: *UTC Date and Time of Day*)
**Säkerhet:** *hög* = flera oberoende belägg (paket + logg eller entydigt mönster) · *medel* = ett belägg · *låg* = hypotes
 
Baslinjejämförelse, felkonfiguration och avfärdat brus finns i [`baslinjejamforelse.md`](baslinjejamforelse.md).
 
## 1. Nedbrytning enligt de sex frågorna
 
| # | Fråga | Svar | Hur |
|---|---|---|---|
| 1 | Vad finns? | 762 paket på ca 3 min, 100 % IPv4. TCP 95 % av paketen (726, nästan alla små), SSH 32 paket men 25 % av byten, DNS 36 paket, HTTP 10 paket. Ingen ARP. | *Statistics → Protocol Hierarchy* |
| 2 | Vilka pratar? | 7 IPv4-konversationer, alla med .122. .106 ↔ .122 dominerar (602 paket). Övriga: .122 ↔ .58 (74), .122 ↔ 185.12.64.1 (36), .102/.104/.109/.114 ↔ .122 (10–20 var). | *Statistics → Conversations → IPv4/TCP* |
| 3 | Vad är normalt? | SSH ska bara komma från jump (FL-01, F3). DNS, loggtrafik och HTTP från andra interna värdar: kan inte avgöras mot baslinjen. | [`baslinjejamforelse.md`](baslinjejamforelse.md) |
| 4 | Vad avviker? | Rad 1–5 nedan | Filter per rad |
| 5 | Vad hände i tidsordning? | Felkonfigurationen pågår hela tiden. Angreppet: skanning → lösenordsgissning → inloggning → DNS-exfiltration under inloggningen. | Tidsstämplar i tabellen nedan |
| 6 | Vad betyder det? | En intern värd (.106) tog sig in på min server med ett gissat SSH-lösenord och förde ut data via DNS. Inloggningsuppgifterna är röjda och data har lämnat nätet. Samtidigt når serverns loggar inte loggservern. | Se tidslinjen och korrelationen |
 
## 2. Avvikelser
 
| # | Tid (UTC) | Paketnummer | Flöde | Vad som avviker | Filter | Säkerhet | Bedömning |
|---|---|---|---|---|---|---|---|
| 1 | 11:14:26.34–11:17:26.33 | 5–761 | 172.20.1.122 → 172.20.1.58:1514/tcp | 37 SYN mot samma mål och port med exakt 5,00 s mellanrum under hela fångsten, ny källport varje gång, RST som svar varje gång | `ip.dst==172.20.1.58 && tcp.flags.syn==1` | Hög | **Felkonfiguration** – loggklient på fel port (log tar emot på 514/6514). Bekräftat av `kontrollera U8.4`. |
| 2 | 11:16:17.35 → | 91 (första), 265 (träff på tcp/22) | 172.20.1.106:44000 → 172.20.1.122, 220 portar | Ett SYN per port från fast källport 44000, RST tillbaka från stängda portar, i snabb följd | `tcp.srcport==44000` | Hög | **Angrepp** – portskanning (T1046) |
| 3 | 11:16:33.21–11:16:36.87 | 539–681 | 172.20.1.106 → 172.20.1.122:22/tcp | 15 korta SSH-anslutningar på 3,7 s (ca 0,3 s mellanrum, ca 10 paket var), ny källport varje gång | `tcp.flags.syn==1 && tcp.flags.ack==0 && tcp.dstport==22` | Hög (mönster), medel (att de misslyckades – SSH är krypterat) | **Angrepp** – lösenordsgissning (T1110) |
| 4 | 11:16:40.85–11:16:59.39 | 691 (SYN) – 739 (FIN) | 172.20.1.106:55343 → 172.20.1.122:22/tcp | Längre SSH-session efter 4 s paus i gissningarna. Loggpost 11:16:41.77 UTC: `Accepted password for student from 172.20.1.106 port 55343`, nonce=a0df0ff3 | `tcp.port==55343 && (tcp.flags.syn==1 \|\| tcp.flags.fin==1)` | Hög (paket + logg) | **Angrepp** – lyckad inloggning med giltigt konto (T1078) |
| 5 | 11:16:50.22–11:16:54.82 | 702–734 | 172.20.1.122 → 185.12.64.1:53/udp | 14 DNS TXT-frågor mot en domän <!-- TODO: fyll i tunneldomänen -->, base32-kodade etiketter med sekvenssiffra först. 4 avkodas till ord (flaggan för U8.1), 10 är brus. Sker **under** SSH-sessionen i rad 4. | `dns.flags.response==0 && dns.qry.name.len > 25` | Hög | **Angrepp** – exfiltration via DNS-tunnel (T1048) |
 
## 3. Kontrollerat men inte avvikande
 
| Vad | Paket / filter | Bedömning |
|---|---|---|
| Lateral rörelse (SSH från .122 till en tredje värd) | *Conversations → IPv4*: .122 initierar bara trafik mot .58 och resolvern | **Finns inte** i fångsten – T1021 ingår inte (bekräftat av `kontrollera U8.2`: 4 steg) |
| HTTP från .102, .104, .109, .114 → .122:80 | `tcp.dstport==80` | **Kan inte avgöras** mot baslinjen; ingen koppling till angreppet |
| 4 DNS A-frågor mot resolvern | paket 1, 3, 716, 718 | **Normalt** – avfärdat brus |
| RST-svar, återsändningar (0), ARP (0) | se baslinjejämförelsen | **Normalt** – avfärdat brus |
 