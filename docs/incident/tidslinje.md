# Incidenttidslinje – Huvudincident

**Ansvarig (Person 1):** Philip Kwarteng (elev-25)  
**Vald huvudincident (pcap-fil):** `U8.1-scenario.pcap` (`elev-25`)  
**Motivering till val:** Fångsten visar en tydlig och kronologiskt sammanhängande angreppskedja i fyra steg från rekognosering via initial åtkomst och lateral rörelse till dataexfiltration via DNS, utan luckor i nätverksbevisen.

## Tidslinje

| Tid (UTC) | Steg | ATT&CK | Paketbevis (paketnummer) | Loggbevis (loggpost – Person 3) | Källa | Säkerhet |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `2026-11-18 11:08:24 – 11:09:39` | 1. Portskanning mot 220 portar på `172.20.1.125` | `T1046` | `#33 – #535` (ink. `#340 – #342`), Rad 1 | *Fylls i av Person 3* | `172.20.1.109` | Hög |
| `2026-11-18 11:09:39 – 11:09:58` | 2. Initial åtkomst / SSH-inloggning mot `172.20.1.125` | `T1078` | `#535 – #594`, Rad 2 | *Fylls i av Person 3* | `172.20.1.109` | Medel / Hög |
| `2026-11-18 11:09:46` | 3. Lateral rörelse via SSH till intern värd `172.20.1.113` | `T1021` | `#546 – #555`, Rad 3 | *Fylls i av Person 3* | `172.20.1.125` | Hög |
| `2026-11-18 11:09:51 – 11:09:54` | 4. Dataexfiltration via DNS-tunnling till extern server | `T1048` | `#556 – #589`, Rad 4 | *Fylls i av Person 3* | `172.20.1.125` | Hög |

*(Notering: `T1110` Brute Force är utelämnad eftersom fångsten endast visar en enstaka portskanningsprob `#340 – #342` följd av en enda etablerad SSH-session `#535 – #594`, inte upprepade misslyckade inloggningsförsök. Återkommande trafik var femte sekund mellan `172.20.1.125` och `172.20.1.58` är avfärdad som normalt brus/felkonfigurerad klient).*

## Motivering per steg ("Varför tror du det?")

* **Steg 1 – Portskanning (`T1046`):**  
  `172.20.1.109` skickar rena TCP SYN-paket mot 220 olika portar på `172.20.1.125` under 75 sekunder (`#33 – #535`, Rad 1 i avvikelselistan). Beteendet avviker tydligt från normal klienttrafik som riktar sig mot en enskild tjänsteport och visar systematisk kartläggning av öppna tjänster.
* **Steg 2 – Initial åtkomst via SSH (`T1078`):**  
  Direkt i slutet av portskanningen öppnas en fullständig SSH-session från `172.20.1.109:41516` till `172.20.1.125:22` (`#535 – #594`, Rad 2 i avvikelselistan) där 5 382 byte utväxlas under 19 sekunder. Eftersom inga misslyckade brute force-sessioner föregår inloggningen tyder datamängden och sessionens varaktighet på att ett giltigt konto eller nyckel använts (bekräftas slutgiltigt av SSH-loggar i Person 3:s kolumn).
* **Steg 3 – Lateral rörelse via SSH (`T1021`):**  
  Sju sekunder efter att `172.20.1.109` loggat in på `172.20.1.125` initierar `172.20.1.125:42740` en ny SSH-session mot den interna grannservern `172.20.1.113:22` (`#546 – #555`, Rad 3 i avvikelselistan, 10 paket / 4 382 byte). Tidssambandet visar att angriparen hoppar vidare internt från den komprometterade servern.
* **Steg 4 – Dataexfiltration via DNS (`T1048`):**  
  Fem sekunder efter den laterala SSH-sessionen börjar `172.20.1.125` skicka täta DNS-frågor mot extern IP `185.12.64.1` (`#556 – #589`, Rad 4 i avvikelselistan) med base32-kodade subdomäner under `.sync.telemetri-app.net` (t.ex. `3onvw64ttorsw4.sync.telemetri-app.net`). Kodade unika subdomäner i tät följd till en extern namnserver är ett tydligt tecken på DNS-tunnling för att föra ut data ur nätverket.
