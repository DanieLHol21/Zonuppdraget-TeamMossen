# AI-förslag och domar – milstolpe 8

Tidsreferens: UTC ur fångsten. Huvudfall: elev-25.

**Ansvarig (Person 4):** Rrezart Binaku (elev-12)
**Underlag till AI:** `avvikelselista-Philip.md`, maskerad före användning (se nedan). Hela fångsten delades inte.
**Kontroll:** varje påstående har prövats mot paketnumren i `avvikelselista-Philip.md` och `tidslinje.md`.

## Så gjordes det
- **Maskering:** VARD_A = källan i avvikelselistans rad 1, VARD_B = målet i rad 1 och 2, VARD_C = målet i rad 3. Elevnummer, sökväg och de kodade DNS-subdomänerna (flaggdata) togs bort. Tolkande ord ("angripna") togs bort så att AI:n inte fick svaret serverat.
- **AI-assistent:** Claude (chatt). Prompt och råsvar finns i bilagan längst ned.
- **Domar:** *stämmer* = fångsten stöder påståendet · *fel* = fångsten säger emot · *ogrundat* = fångsten kan inte avgöra.

## Domar

| Nr | AI:s förslag (kort) | Dom | Skäl | Paketnummer |
|---|---|---|---|---|
| P1 | Rad 1 är en SYN-portskanning (T1046) från VARD_A mot VARD_B | **Stämmer** | 220 SYN utan ACK mot olika portar från en källa på 75 s. Många portar, en gång var = skanning, inte en trasig klient. | #33–#535 |
| P2 | Port 22 svarade med SYN-ACK och var öppen | **Ogrundat** | Listan visar 3 paket på 162 byte (54 byte var). Det passar SYN, SYN-ACK, RST, men flaggorna står inte i underlaget. Måste kontrolleras i paketet. | #340–#342 |
| P3 | VARD_A loggade in med giltiga uppgifter (T1078) | **Ogrundat** i fångsten | Paketen visar en krypterad SSH-session med 5 382 byte, inte att inloggningen lyckades. Det avgörs av sshd-loggens "Accepted" (loggbeviset i korrelationstabellen). | #535–#594 |
| P4 | Inloggningen kan ha föregåtts av brute force (T1110) | **Fel** | Det finns bara en SSH-session från VARD_A. Brute force skulle ge många korta sessioner mot port 22. Steget är utelämnat i tidslinjen. | #535–#594 (en session) |
| P5 | Rad 3 är lateral rörelse över SSH (T1021.004), alltså är VARD_B tagen | **Stämmer** | Ny SSH-session *från* VARD_B mot VARD_C startar 7 s in i sessionen från VARD_A och medan den pågår. | #546–#555 |
| P6 | VARD_C är också komprometterad | **Ogrundat** | Fångsten visar en session på 4 382 byte men inte vad som gjordes. Det kräver sshd- och auditd-loggar från VARD_C. | #546–#555 |
| P7 | Rad 4 är DNS-tunnling för att föra ut data (T1048) | **Stämmer** | Täta frågor under 3 s med slumpmässiga base32-liknande subdomäner under samma domän, direkt efter den laterala sessionen. | #556–#589 |
| P8 | Resolvern 185.12.64.1 är angriparens namnserver | **Fel** | 185.12.64.1 är den publika resolvern som servrarna ska använda (DNS-flödet i flödestabellen). Angriparens server är den som svarar för `telemetri-app.net`, och den syns inte i fångsten. | #556–#589 |
| P9 | Rad 5 (var 5:e s) är beaconing till en C2-server | **Fel** | Målet är den interna loggservern, en port, jämn takt. Det är mönstret för en felkonfigurerad klient, inte ett angrepp. I min egen fångst (elev-12) samma mönster: 34 SYN exakt var 5,00 s mot en port. | saknas (finns inte i avvikelselistan) |
| P10 | Logga DNS-frågor centralt för att se tunneln | **Stämmer** (förslag) | Steg 4 syns bara i fångsten, inte i någon logg. Det blir ändringsförslag 3. | #556–#589 |
| P11 | Logga alla tillåtna anslutningar i brandväggen | **Avvisat** (ogrundat som åtgärd) | Det är "logga mer" utan fråga bakom. Det skulle ge mycket brus (D2-mätningen över 369 h gav 265 ZON-poster bara på nekad trafik). Ändringsförslagen loggar i stället bestämda flöden som besvarar en bestämd fråga. | – |

**Summa:** 4 stämmer · 3 fel · 3 ogrundade · 1 avvisat förslag.

- Verifierat mot paketnummer: **P5** (#546–#555, tidssamband med #535–#594).
- Avvisat med skäl: **P4** (bara en session) och **P11** (brus, ingen fråga bakom).

## Lärdom
- AI:n lade gärna till steg som "brukar höra till" (brute force, en komprometterad VARD_C). Det är fel eller ogrundat tills ett paketnummer eller en loggpost visar det.
- AI:n kunde inte skilja den vanliga resolvern från angriparens server. Det kräver kunskap om vår miljö (flödestabellen).

---

## Bilaga: prompt och råsvar

**Prompt (2026-12-01):**
> Du är SOC-analytiker. Här är en maskerad avvikelselista från en nätverksfångst (tabellen med rad 1–5 klistrades in). 1) Beskriv vad som hände i ordning, med ATT&CK-teknik per steg. 2) Ange vilka paket som visar varje steg. 3) Finns det brute force? 4) Vad är rad 5? 5) Föreslå ändringar i loggningen som hade gett bättre spårbarhet.

**Råsvar (oförändrat):**
> 1. **Rekognosering (T1046):** VARD_A gör en SYN-skanning mot VARD_B, 220 portar på 75 sekunder (#33–#535). Port 22 svarade med SYN-ACK och var öppen (#340–#342).
> 2. **Initial åtkomst:** VARD_A loggar in över SSH med giltiga uppgifter (T1078, #535–#594). Inloggningen kan ha föregåtts av lösenordsgissning (T1110) – kontrollera om det finns fler försök.
> 3. **Lateral rörelse (T1021.004):** VARD_B öppnar en SSH-session mot VARD_C (#546–#555) medan angriparen är inloggad. Det tyder på att VARD_B är komprometterad och att även VARD_C nu är komprometterad.
> 4. **Exfiltrering (T1048):** VARD_B skickar DNS-frågor med base32-kodade subdomäner (#556–#589) – typiskt för DNS-tunnling. 185.12.64.1 är troligen angriparens namnserver.
> 5. **Rad 5:** trafik med fast intervall på 5 sekunder liknar beaconing till en C2-server (T1071) och bör utredas.
> 6. **Loggning:** logga alla DNS-frågor centralt, och logga alla tillåtna anslutningar i brandväggen så att alla flöden syns i efterhand.
