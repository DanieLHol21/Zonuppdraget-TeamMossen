# Avvikelselista – Philip Kwarteng (elev-25)

**Fångst:** `/home/elev-25/ctf/U8.1-scenario.pcap`  
**Datum:** 2026-11-18 (UTC)

| Rad | Tid (UTC) | Paketnummer | Källa → Mål | Observation (vad syns i paketen?) |
| :--- | :--- | :--- | :--- | :--- |
| 1 | `2026-11-18 11:08:24 – 11:09:39` | `#33 – #535` | `172.20.1.109` → `172.20.1.125` | 220 TCP SYN-paket utan ACK mot olika destinationsportar (bl.a. port 3, 5, 8, 13, 15, 21, 22, 30, 31, 39 m.fl.). Del av skanningen träffar port 22 i `#340 – #342` (3 paket, 162 B, kl. `11:09:26`). |
| 2 | `2026-11-18 11:09:39 – 11:09:58` | `#535 – #594` | `172.20.1.109:41516` → `172.20.1.125:22` | Etablerad SSH-session direkt efter att portskanningen hittar port 22. Totalt 10 paket och 5 382 byte data utväxlas under 19 sekunder. |
| 3 | `2026-11-18 11:09:46` | `#546 – #555` | `172.20.1.125:42740` → `172.20.1.113:22` | Ny utgående SSH-session från den angripna värden `172.20.1.125` mot en annan intern värd (`172.20.1.113:22`). Totalt 10 paket och 4 382 byte utväxlas medan sessionen i rad 2 pågår. |
| 4 | `2026-11-18 11:09:51 – 11:09:54` | `#556 – #589` | `172.20.1.125` → `185.12.64.1:53` | Sekvens av utgående DNS-frågor och svar mot extern IP `185.12.64.1` med base32-liknande slumpade subdomäner under `.sync.telemetri-app.net` (t.ex. `4z7mszdrs.sync.telemetri-app.net`, `1mjzgs3dmn5za.sync.telemetri-app.net`, `3onvw64ttorsw4.sync.telemetri-app.net`). |
