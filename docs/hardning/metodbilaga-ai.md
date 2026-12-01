## Vecka 8 – Incidentutredning (Rrezart Binaku, elev-12)

### AI-regeln och hur jag följde den
- Inga hela fångster, interna adresser eller värdnamn delades med AI.
- Adresser maskerades först med skriptet `~/maska` (byter 172.20.x.x mot MIN_SERVER/VARD_A …). Kopplingen sparas i `~/maska.map` på servern och delas inte.
- Flaggdata (kodade DNS-subdomäner, flaggor) togs bort ur underlaget.

### Milstolpe 8 – AI-domar på huvudfallet (elev-25)
- Underlag: `avvikelselista-Philip.md`, maskerad. Prompt, råsvar och domar finns i `docs/incident/ai-forslag-dom.md`.
- Resultat: 11 påståenden – 4 stämmer, 3 fel, 3 ogrundade, 1 avvisat förslag.
- **Verifierat mot paketnummer:** lateral SSH (#546–#555) – startar under sessionen #535–#594.
- **Avvisat med skäl:** brute force (T1110) – bara en SSH-session från källan. "Logga alla tillåtna anslutningar" – brus utan fråga bakom.
- **Så säkrade jag domarna:** AI-svaret behandlades som förslag, inte som facit. Varje dom bygger på paketnumren i avvikelselistan och tidslinjen, och det som fångsten inte kan avgöra är märkt *ogrundat*.

### Egna fall vecka 8 (min fångst, elev-12)

| Moment | AI:s förslag | Min kontroll | Dom |
|---|---|---|---|
| Hämta fångsten | Kör tshark där fångsten ligger | `which tshark`: saknas på jump, finns på servern. scp från servern stoppas (ingen SSH ut) → kopierade från jump | Delvis fel – kolla verktyg och brandvägg först |
| Hypoteser | VARD_A angripare, VARD_B felkonfiguration, VARD_G lateral | Paket 87, 537, 546 och 34 SYN à 5,00 s | Stämmer |
| Brute force | Kanske finns T1110 | `conv tcp.port==22`: bara en session från VARD_A | **Fel** |
| testfall.csv | "F11b-id stämmer inte med zon.nft" | `testfall.md`: F11a = DNS udp, F11b = DNS tcp | **Fel** – AI såg inte hela repot |
| Radnummer | "F11d ligger på rad 26" | Jämförde med `sudo cat` | Ogrundat – AI gissade |
| Checkpoint-manus | "Jag har jämfört min fångst med de andras" | Jag hade bara fyllt i min kolumn | **Fel** – säg bara det jag gjort |
| Tyst vs avvisad | EPERM = egen ut-kedja = tyst | Testskriptet 13/13, `Lo-avvisad` = avvisad | Stämmer |
| 443 ut | Begränsa till fasta speglar | 6 × 200, `dnf makecache`, `F11d-nek443` tyst | Stämmer |

### Lärdomar
- AI lägger gärna till steg som "brukar höra till". Ta bara med det som har ett paketnummer eller en loggpost.
- AI ser inte hela repot eller vår miljö. Kontrollera mot filen (`sudo cat`) och flödestabellen.
- Fel = fångsten säger emot · ogrundat = fångsten kan inte avgöra.
