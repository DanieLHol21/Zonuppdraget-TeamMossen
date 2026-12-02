# Incidentrapport – angrepp mot elev-22, 2026-11-18
 
**Team:** Mössen **Vecka:** 8 
 
## 1. Syfte
 
Rapporten utreder en incident i teamets miljö, från nätverkstrafik till loggposter. Målet är att:
 
- beskriva vad som hände, i tidsordning, där varje påstående kan beläggas med ett paketnummer eller en loggpost
- skilja angreppssteg från felkonfiguration och normalt brus
- peka ut var spårbarheten brister och föreslå konkreta ändringar i logg- eller segmenteringsstrategin
Rapporten är underlag till vecka 9:s beslutsunderlag 
 
## 2. Tidsreferens
 
**Alla tider i rapporten anges i UTC**, format ÅÅÅÅ-MM-DD hh:mm:ss.sss.
 
| Källa | Vad tiden uttrycker | Används? |
|---|---|---|
| Paketfångsten (Wireshark: View > Time Display Format > UTC Date and Time of Day) | När paketet fångades, i UTC | **Ja** – referens för paketbevis |
| Wazuh, fältet full_log | Tiden sshd skrev i loggraden. RFC 5424-format, slutar på +00:00, alltså UTC. | **Ja** – referens för loggbevis |
| Wazuh/Discover, fältet timestamp | När Wazuh **tog emot** posten. Scenariots poster matades in när kontrollera U8.3 kördes, flera dagar efter händelsen. | **Nej** – används bara för att sätta tidsfönstret i Discover (*Last 30 days*) |
| Wireshark, sekunder sedan fångstens start | Relativ tid | **Nej** – räknas om till UTC |
 
Paket- och loggtid stämmer överens: den lyckade inloggningen öppnas i paket 691 kl. 11:16:40.85, och loggraden har 11:16:41.77. Mer om korrelationen finns i korrelation-detektioner.md
 
## 3. Omfattning
 
| | |
|---|---|
| **Huvudincident** | Scenariofångsten för elev-22 (U8.1-scenario.pcap), vald av teamet som huvudincident. De övriga medlemmarnas fångster används för korsgranskning. |
| **Tidsfönster** | 2026-11-18 11:14:22–11:17:26 UTC (762 paket, ca 3 min) |
| **Värdar** | 172.20.1.122 (elev-22, målet), 172.20.1.106 (angriparen), 172.20.1.58 (log), 185.12.64.1 (Hetzners DNS-resolver), samt interna klienter .102, .104, .109 och .114 |
| **Loggkällor** | Wazuh, wazuh-archives-*, posterna för elev-22 |
| **Utanför omfattningen** | Ändringar i den riktiga miljön (det är vecka 9:s beslut), andra värdar än de ovan, tiden före och efter fångsten |
 
## 4. Dokumenten och hur de hänger ihop
 
```
  Scenariofångsten (pcap)              Wazuh (loggposter)
          │                                   │
          ▼                                   │
  Baslinjejämförelse ──► Avvikelselista       │
  (vad är normalt,       (en rad per          │
   brus, felkonfig.)      avvikelse, paketnr) │
                              │               │
                              ▼               ▼
                          Tidslinje ◄── Korrelation & detektioner
                          (steg + ATT&CK,    (loggbevis per steg,
                           paket- och         luckor, larmade D1–D4?)
                           loggbevis)              │
                              │                    │ luckor
                              ▼                    ▼
                         AI-bedömning         Ändringsförslag
                         (varje AI-förslag    (ett per lucka, förankrat
                          dömt mot fångsten)   i zon.nft / zonmodell /
                                               rsyslog)
                                                   │
                                                   ▼
                                          Vecka 9: beslutsunderlag
```
 
| Del | Fil | Ansvarig | Svarar på frågan |
|---|---|---|---|
| Baslinjejämförelse | baslinjejamforelse.md| Person 2 | Vad är normalt, vad kan inte avgöras, vad är brus och vad är felkonfiguration? |
| Avvikelselista (huvudfall) | avvikelselista-ele-22.md | Daniel (elev-22) | Vad avviker, och i vilka paket? Övriga medlemmars listor avvikelselista-<namn>.md används för korsgranskning. |
| Tidslinje | tidslinje.md | Person 1 + 3 | I vilken ordning hände det, och vilket paket- och loggbevis finns per steg? |
| Korrelation och detektioner | korrelation-detektioner.md | Person 3 | Finns stegen i loggen? Var är luckorna? Larmade D1–D4? |
| AI-förslag med dom | ai-forslag-dom.md | Person 4 | Vilka AI-förslag stämde, var fel eller var ogrundade? |
| Ändringsförslag | andringsforslag.md | Person 4 | Vilken konkret ändring hade täckt varje lucka? |
| Metodbilaga AI | hardning/metodbilaga-ai.md | Person 4 | Hur användes AI (prompt, råsvar, rättelser)? |
 
**Kedjan i ord:** baslinjejämförelsen avgör vad som är normalt, och resten blir rader i avvikelselistan. Raderna grupperas i angreppssteg i tidslinjen, där varje steg får ett paketbevis och ett loggbevis, eller markeras som lucka. Luckorna från korrelationen blir ändringsförslag. AI bedömningen visar hur vi prövade AI:ns förslag mot samma bevis
 
## 5. Bevisprincip
 
- Varje påstående pekar på **ett paketnummer eller en loggpost**. Ett steg utan bevis är en **hypotes** och markeras som sådan.
- **Fel** betyder att fångsten motsäger förslaget. **Ogrundat** betyder att fångsten inte avgör saken.
- **Kan inte avgöras** används när baslinjen inte räcker.

## 6. Sammanfattning av incidenten
 
<!-- TODO (Person 1, när tidslinjen är klar): 4–6 meningar om vad som hände, i tidsordning, med ATT&CK-id och hänvisning till tidslinjen. -->
 
Fylls i när tidslinjen och korrelationen är klara.
 
## 7. Luckor och ändringsförslag

En lucka betyder att steget syns i fångsten men inte i loggarna. Paketbevisen finns i `tidslinje.md`.

### Luckor (Person 3)

Steg 1 – Portskanning (T1046)
Ingen verifierad Wazuh-logg eller alert för de 220 portförsöken från 172.20.1.106 mot 172.20.1.122.

Steg 2 – Lösenordsgissning och lyckad SSH-inloggning (T1110/T1078)
SSH-loggen bekräftar lyckad inloggning kl. 11:16:41.77 med användaren student från 172.20.1.106. Däremot saknas verifierat loggbevis för de 15 föregående anslutningsförsöken.

Steg 3 – DNS-exfiltration (T1048)
DNS-frågorna syns i paketfångsten (#702–#734), men motsvarande DNS-frågeloggar har inte kunnat verifieras i Wazuh.

Övrig brist: Paketfångsten visar att loggklienten från 172.20.1.122 försöker nå loggservern på fel port 1514 var femte sekund (#5–#761). Försöken får RST-svar. Detta innebär att loggöverföringen inte fungerar som avsett och försvårar spårbarheten.

Viktigt: D1–D4:s detektionsresultat kommer från andra tester och värdar. De kan därför inte användas som bevis för att huvudincidentens steg larmades eller missades.

### Ändringsförslag (Person 4)

Ett förslag per steg som saknar loggbevis. Hela förslagen, med krav och verifiering, finns i `andringsforslag.md`.

| Steg i tidslinjen | Ändringsförslag | Vad det hade gett |
|---|---|---|
| Steg 1 – portskanning (T1046) | **Ä1:** SSH in bara från jump på alla servrar, och logga nekade paket per källadress | En loggpost per försök och ett larm från D2a innan inloggningen i steg 2 |
| Steg 3 – lateral rörelse (T1021) | **Ä2:** Förbjud SSH ut från servrarna och logga försöken som `ZON-UT-DROP` (Beslut 8 i beslutsunderlaget) | Steget stoppas, och D2b larmar medan angriparen fortfarande är inne |
| Steg 4 – exfiltrering via DNS (T1048) | **Ä3:** Lokal resolver med frågelogg som skickas till loggservern över TLS, och en detektion på många unika subdomäner mot samma domän | Vilka namn som frågades, när och från vilken server – och ett larm |

Ä2 är billigast och redan infört på en server. Ä3 kräver mest arbete och vägs mot budgeten i beslutsunderlaget.

 
