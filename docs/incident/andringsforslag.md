# Ändringsförslag – luckor i tidslinjen

Tidsreferens: UTC ur fångsten. Huvudfall: elev-25.

**Ansvarig (Person 4):** Rrezart Binaku (elev-12)
**Bygger på:** `tidslinje.md` (steg 1–4), `avvikelselista-Philip.md`, `korrelation-detektioner.md` och `ai-forslag-dom.md`.

En lucka = steget syns i fångsten men inte i loggarna. Varje förslag säger vilken källa som saknades, varför, och vad som ska ändras: källa, nivå, mottagare och detektion – eller att flödet förbjuds och försöken loggas.

Loggbevis i korrelationstabellen: saknas än (Person 3). Luckorna bygger på avvikelselistan, tidslinjen och vad vår loggning fångar.

## Översikt

| Nr | Steg i tidslinjen | Paket | Källa som behövts | Varför den saknades | Förslag |
|---|---|---|---|---|---|
| Ä1 | 1 – Portskanning (T1046) | #33–#535 | Brandväggslogg för nekade SYN på VARD_B | Inga ZON-IN-DROP-poster för scenariot. Loggregeln har gräns 10/min, alltså för grov nivå för en snabb skanning. | Förbjud SSH utom från jump, logga per källa |
| Ä2 | 3 – Lateral SSH (T1021) | #546–#555 | Logg för utgående SSH från VARD_B | Tillåten och utgående trafik loggas inte. Flödet borde inte ha varit tillåtet. | Förbjud SSH ut från servrar och logga försöken |
| Ä3 | 4 – DNS-tunnel (T1048) | #556–#589 | Logg över DNS-frågor (namn, källa, tid) | DNS-frågor loggas inte alls. Flödet till resolvern är tillåtet, så brandväggen ser inget avvikande. | Lokal resolver med frågelogg till loggservern + detektion |

## Ä1 – Portskanningen (steg 1)
- **Observation:** 220 SYN från VARD_A mot VARD_B på 75 s (#33–#535). Ingen loggpost i korrelationstabellen.
- **Varför luckan finns:** loggregeln `ZON-IN-DROP` har `limit rate 10/minute`, så de flesta försöken loggas inte. Dessutom visar steg 2 (SSH-sessionen #535–#594) att VARD_A släpptes in till port 22.
- **Förslag:**
  1. *Segmentering:* SSH in till servrar bara från jump (flöde F3), på alla servrar i teamet, inte bara på elev-12. Då hade VARD_A aldrig nått port 22 och steg 2 hade stoppats.
  2. *Loggning:* höj gränsen för `ZON-IN-DROP` till 60/min **per källadress** (`limit rate over` i en meter) så att en skanning syns men en enskild källa inte kan fylla loggen.
  3. *Detektion:* D2 2a (T1046, ≥ 3 ZON-IN-DROP på 5 min) finns redan och hade då larmat.
- **Hade gett underlag för:** tidslinjen steg 1 (loggpost med källa och tid) och ett larm före inloggningen i steg 2.
- **Krav:** MCFFS 2026:11 4 kap. 21 § – försök till obehörig åtkomst ska alltid loggas.
- **Verifiering:** testfall som skannar ett par stängda portar från en tillåten källa → poster `ZON-IN-DROP` i Wazuh och larm från T1046-monitorn.

## Ä2 – Lateral SSH (steg 3)
- **Observation:** VARD_B öppnar SSH mot VARD_C 7 s in i angriparens session (#546–#555).
- **Varför luckan finns:** utgående trafik som tillåts loggas inte, och SSH ut från servern var tillåten. Servrar har inget skäl att öppna SSH mot varandra – det står inte i flödestabellen.
- **Förslag:**
  1. *Segmentering:* ut-kedjan har `policy drop` och **ingen** regel för tcp/22 ut från servrarna. Så är det redan på elev-12, där SSH ut är stängt. Det ska gälla alla servrar.
  2. *Loggning:* försöket fångas av `ZON-UT-DROP`, som redan skickas till loggservern över TLS.
  3. *Detektion:* D2 2b (≥ 1 ZON-UT-DROP med SYN) hade larmat vid #546, kl 11:09:46.
- **Hade gett underlag för:** tidslinjen steg 3 – loggpost med källa, mål, port och tid, och ett larm medan angriparen fortfarande var inne.
- **Krav:** MCFFS 2026:11 4 kap. 11 § – bara godkända informationsflöden mellan segment.
- **Verifiering:** testfall "SSH ut från servern till en annan server" = **tyst** i `testfall.csv` och en `ZON-UT-DROP`-post i Wazuh.

## Ä3 – DNS-tunneln (steg 4)
- **Observation:** täta DNS-frågor med kodade subdomäner från VARD_B mot resolvern (#556–#589).
- **Varför luckan finns:** DNS-frågor loggas inte. Flödet till resolvern är tillåtet (DNS-flödet i flödestabellen), så varken segmenteringen eller brandväggsloggen ser något avvikande. Det går inte att lösa med en brandväggsregel.
- **Förslag:**
  1. *Källa:* en lokal cachande resolver (t.ex. `unbound`) på servrarna med `log-queries: yes`. Servern frågar bara den lokala resolvern, och den frågar 185.12.64.1/.2.
  2. *Mottagare:* frågeloggen skickas med rsyslog över TLS 6514 till loggservern, som de andra loggarna.
  3. *Detektion:* ny monitor (T1048): ≥ 10 frågor från samma server mot samma domän med olika subdomäner på 1 minut. Mät bruset i normaltrafiken innan tröskeln bestäms.
- **Hade gett underlag för:** tidslinjen steg 4 – vilka namn som frågades, när och från vilken server, och ett larm.
- **Konsekvens:** fler loggrader och en tjänst till på varje server. Lagringstiden måste stå i loggstrategin.
- **Krav:** MCFFS 2026:11 4 kap. 21 § (säkerhetshändelser) och 22 § (loggarna ska analyseras).

## Till beslutsunderlaget (vecka 9)
- Ä2 är billigast och redan bevisad på elev-12, så den bör införas först.
- Ä3 kräver mest arbete och ska vägas mot budgeten. Det passar frågan "om budgeten halveras".
