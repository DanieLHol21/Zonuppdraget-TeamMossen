# Beslutsunderlag – Zonuppdraget 

Varje beslut slutar i en klassificerad tillgång, ett krav eller en fråga som ska kunna besvaras i efterhand.

---

## Beslut 1 – Zoner efter tillgångarnas skyddsvärde

**Kontext:** När vi kom in var internnätet platt. En övertagen server nådde alla andra, även kunddatabasen.

**Övervägda alternativ:**
(a) En gemensam zon för alla servrar – enklast att drifta, få regler.
(b) Webb och databas i samma zon – billigt och snabbt för portalen.
(c) En zon per server – mest isolering, men många regler att underhålla.
(d) Zoner efter klassning: DMZ > Server > Data, plus Admin och Logg.

**Valt:** (d). Databasen är klassad Hög på K, R och T och ligger längst in. DMZ når bara Server på tcp/8080 (F8), och bara Server når Data på tcp/5432 (F9). DMZ > Data är nekat.

**Konsekvenser:** Ett intrång i DMZ når inte databasen direkt – angriparen måste först igenom Server-zonen. Fler flöden och regler att underhålla än (a) och (b). (c) hade varit rätt val om servrarna haft mycket olika skyddsvärde inom samma roll.

**Skyddar / krav:** Kunddatabasen (H/H/H). MCFFS 2026:11 3 kap. 11 § (informationsklassning) och 4 kap. 11 § (segment och godkända informationsflöden).

**Källa:** `docs/network/zonmodell.md`, `docs/network/adressplan.md`, klassningen.

**Status:** Beslutat. Server- och Data-zonen är planerade; i labbet är DMZ-servrarna byggda.

---

## Beslut 2 – Default deny i båda riktningarna

**Kontext:** Ett vanligt upplägg är att bara filtrera inkommande trafik och låta utgående vara öppen, "eftersom allt fungerar".

**Övervägda alternativ:**
(a) Bara inkommande filtrering – enklare, inget utgående behov behöver förutses.
(b) policy drop i både in och ut, med uppräknade flöden.

**Valt:** (b). Bara det som står i flödestabellen släpps: t.ex. loggar (F7), DNS bara till Hetzners två resolvrar (F11a), NTP (F11b) och uppdateringar (F11c).

**Konsekvenser:** En övertagen server kan inte öppna en reverse shell eller skicka ut data fritt. DNS låst till två resolvrar försvårar en DNS-tunnel ut (jfr scenariot vecka 8). Varje nytt behov kräver en ny rad i flödestabellen – mer arbete, men varje regel går att spåra.

**Skyddar / krav:** Alla zoner. NIST SP 800-207 (tillit följer inte av plats i nätet), MCFFS 2026:11 4 kap. 11 § (godkända informationsflöden).

**Källa:** `configs/nftables/zon.nft`, `docs/security/brandvagg-linux.md`.

**Status:** Beslutat och verifierat med testskriptet.

---

## Beslut 3 – Två brandväggslager: molnet och värden

**Kontext:** Kunden har drift i molnet, och molnplattformen har en egen brandvägg.

**Övervägda alternativ:**
(a) Bara molnbrandväggen – en central plats för reglerna
(b) Bara nftables på varje server
(c) Båda.

**Valt:** (c). Molnbrandväggen filtrerar bara den publika trafiken (F1 in, F11a–c ut). Trafik i de privata näten (labbnätet och teamnätet) passerar aldrig molnet – flöden som F3, F7 och F13 kan bara filtreras på värden. Molnbrandväggen ligger samtidigt utanför servern, så den finns kvar även om någon får root på servern och ändrar nftable

**Konsekvenser:** Två ställen att hålla lika. En skillnad upptäcktes vid valideringen: molnet släppte in tcp/80 från internet men värden bara från ctf. F1 lades till i nftables, och lagren stämmer nu

**Skyddar / krav:** DMZ-servrarna (R och T Hög). MCFFS 2026:11 4 kap. 11 §

**Källa:** `docs/security/brandvagg-moln.md`, `docs/security/brandvagg-linux.md`.

**Status:** Beslutat. Lagren jämförda med moln brandvägg regel lista och nft list ruleset

---

## Beslut 4 – Jump som enda väg in för administration

**Kontext:** Administratörerna måste kunna nå servrarna utifrån för att förvalta dem.

**Övervägda alternativ:**
(a) SSH öppet från internet på varje server – enkelt, men många dörrar att bevaka.
(b) En gemensam inloggningspunkt (jump) i en egen zon.

**Valt:** (b). Internet når bara jump på tcp/22 med nyckelinloggning (F2). Därifrån förvaltas DMZ (F3), Logg (F4, F5) och Server/Data (F6). DMZ får aldrig nå Admin.

**Konsekvenser:** En väl bevakad dörr i stället för många. Men jump blir en genväg förbi zonerna – den som tar över jump når allt. Det står kvar som risk, och flerfaktorsinloggning rekommenderas som nästa steg.

**Skyddar / krav:** Adminkonton och SSH-nycklar (Admin, K och R Hög). Cybersäkerhetslagen (2025:1506) 2 kap. 3 § åtkomstkontroll.

**Källa:** `docs/network/zonmodell.md` (F2–F6 och avsnittet om begränsning av administrativ SSH-åtkomst)

**Status:** Beslutat. MFA föreslås.

---

## Beslut 5 – Central loggning över TLS med tidssynk

**Kontext:** Kunden ska i efterhand kunna visa vem som gjort vad. Loggarna låg bara lokalt – en angripare med root kunde radera dem.

**Övervägda alternativ:**
(a) Behålla lokala loggar.
(b) Central loggning i klartext på tcp/514 (lösningen vi använde i vecka 4).
(c) Central loggning över TLS på tcp/6514.

**Valt:** (c). rsyslog skickar system-, autentiserings-, brandväggs- och auditloggar över TLS till loggservern (F7), i RFC 5424-format med tidszon. Kön ligger på disk om loggservern inte svarar. Klockorna synkas med NTP.

**Konsekvenser:** Kräver CA-certifikat och en diskstödd kö. Det gamla klartextmålet på 514 låg kvar på en server och blockerades av den egna ut-kedjan – kön växte från 4/11. Det upptäcktes och togs bort.

**Skyddar / krav:** Frågan "vem gjorde vad?". MCFFS 2026:11 4 kap. 21 § (logga, skydda och spara), 23 § (korrekt tid) och 25 § (kryptering av säkerhetsloggar vid överföring).

**Källa:** `docs/logging/loggning.md`, `docs/logging/loggurval.md`, `configs/rsyslog/`.

**Status:** Beslutat och verifierat (U5.1, U5.2).

---

## Beslut 6 – Loggarna i en egen zon som bara tar emot

**Kontext:** Loggarna ska vara bevis – även mot en administratör eller en angripare som tagit över en server.

**Övervägda alternativ:**
(a) Loggservern i Admin-zonen – enklare att förvalta.
(b) En egen Logg-zon som tar emot men aldrig ansluter tillbaka.

**Valt:** (b). Logg tar bara emot loggar på tcp/6514 (F7) och förvaltning från jump (F4, F5). Logg > andra zoner är nekat, klartextportarna 514 och 80 ska stängas och Wazuh-indexeraren (tcp/9200) nås bara inom zonen.

**Konsekvenser:** En övertagen server kan skicka loggar men inte ändra dem som redan finns. Förvaltning via F4 är begränsad till utsedda administratörer – inte alla admins.

**Skyddar / krav:** Loggarna (R Hög). MCFFS 2026:11 4 kap. 21 § (loggarna ska skyddas).

**Källa:** `docs/network/zonmodell.md`, `docs/logging/loggskydd.md`.

**Status:** Beslutat. Att 514 och 80 är stängda på loggservern står som öppen fråga i zonmodellen.

---

## Beslut 7 – Detektioner som bygger på uppmätt normaltrafik

**Kontext:** Ett larm som går hela tiden ignoreras, och ett larm som aldrig går missar angreppet. Kunden har 24 timmar på sig för en tidig varning vid en betydande incident.

**Övervägda alternativ:**
(a) En fast volymtröskel, t.ex. X misslyckade inloggningar per adress.
(b) Villkor valda efter mätning av normaltrafiken.

**Valt:** (b). Mätningen för D1 (11/11, 32 minuter) gav 48 träffar från fem adresser, med skurar på 8–12 försök. En volymtröskel hade larmat på alla fem – volym skiljer inte test från normaltrafik. D1 larmar därför på Wazuh-regel 5712 per källadress, körs varje minut och tittar på de senaste fem minuterna.

**Konsekvenser:** Ett falsklarm syntes i normaltrafiken (10.40.3.75). Mätfönstret var kort, så dygnssiffran är en uppskattning. Larmet kommer inom några minuter – långt inom 24-timmarsfristen.

**Skyddar / krav:** Servrarna i DMZ. MCFFS 2026:11 4 kap. 22 § (loggarna ska analyseras). Cybersäkerhetslagen 2 kap. 5–8 §§ (tidig varning inom 24 h, incidentanmälan inom 72 h).

**Källa:** `docs/detektion/D1-sshBruteForce.md`, `docs/network/Trafiksbaslinje.md`, `playbooks/`.



---

## Beslut 8 – Ändring ur incidentrapporten (vecka 8)

Fyll i från `docs/incident/andringsforslag.md` och `korrelation-detektioner.md`.

**Kontext:** I huvudfallet (elev-25) loggade angriparen in på en server och gick sju sekunder senare vidare med SSH till en annan intern server (tidslinjen steg 3, paket #546–#555). Steget syns i fångsten men ger ingen loggpost, eftersom tillåten utgående trafik inte loggas.

**Övervägda alternativ:**
(a) Tillåta SSH mellan servrarna och börja logga alla tillåtna anslutningar – ger spårbarhet utan att ändra driften.
(b) Förbjuda SSH ut från servrarna och logga försöken.

**Valt:** (b). Ut-kedjan har ingen regel för tcp/22 från servrarna, så försöket stoppas av `policy drop` och loggas som `ZON-UT-DROP`. D2b (minst en `ZON-UT-DROP` med SYN) larmar då.

**Konsekvenser:** Administration sker bara via jump. I gengäld stoppas lateral rörelse över SSH, och försöket ger ett larm medan angriparen fortfarande är inne. (a) hade gett mycket brus – bara nekad trafik gav 265 poster på 369 timmar – och hade varit rätt val om servrarna behövt administrera varandra.

**Skyddar / krav:** Servrarna i DMZ och vidare in mot kunddatabasen (Hög). MCFFS 2026:11 4 kap. 11 § (bara godkända informationsflöden) och 21 § (försök till obehörig åtkomst ska loggas).

**Källa:** `docs/incident/tidslinje.md` (steg 3), `docs/incident/andringsforslag.md` (Ä2), `docs/incident/korrelation-detektioner.md` (D2b larmar i drift: 65 träffar och 11 larm 11–17/11).

**Status:** Föreslaget för alla servrar. Redan infört på elev-12: testfallet `Team-nek-ut` (10.40.6.3:22) → tyst (testskriptet 2/12).
