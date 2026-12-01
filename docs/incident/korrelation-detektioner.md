# Vecka 6 – Korrelation mot detektioner
## D1 – SSH brute force (T1110)

Loggbevis:

Index: wazuh-alerts-*
Sökning: rule.id:5712 AND location:*elev-22*
Antal träffar: 4.
CTF-servern (172.20.1.10): 3 träffar.
Normaltrafik (10.40.3.75): 1 träff.
Brute force-händelserna genererade alerts i U6.2 brute force-monitorn.

### Resultat: LARMAT

Brute force-detektionen fungerade. CTF-testet upptäcktes, men även genererad normaltrafik utlöste ett larm. Det finns därför risk för falsklarm.

## D2 – Brandväggsdrops (T1046/T1571)
### D2a – Inkommande trafik (T1046)

Loggbevis:

Index: wazuh-archives-*.
Sökning efter ZON-IN-DROP på elev-12.
Antal träffar under 11–17 november 2026: 44.
Alerting → Alerts visar 7 alerts.
Triggerkrav: minst 3 träffar inom 5 minuter, severity 3.

### Resultat: LARMAT

### D2b – Utgående trafik (T1571)

Loggbevis:

Index: wazuh-archives-*.
Sökning efter ZON-UT-DROP med SYN på elev-12.
Antal träffar under 11–17 november 2026: 65.
Alerting → Alerts visar 11 alerts.
Triggerkrav: minst 1 SYN-träff inom 5 minuter, severity 2.

### Resultat: LARMAT

Slutsats D2: Både inkommande och utgående brandväggsdrops genererade larm. Inga helt missade detektioner har konstaterats.

## D3 – Ny användare (T1136)

Loggbevis:

Index: wazuh-alerts-*.
Sökning: rule.id:5902 AND location:*elev-22*.
Antal träffar under 11–17 november: 2.
Regel 5901 gav ytterligare 2 träffar.
Inga motsvarande alerts hittades i Alerting → Alerts vid sökning på 5902, D3 eller T1136.

En separat händelse den 19 november 2026 kl. 13:56:48 visar att användaren testmod registrerades:

UID: 1001.
GID: 1001.
Hemkatalog: /home/testmod.
Skal: /bin/bash.
Regel: 5902, nivå 8.

Kontroll i Alerting → Alerts den 19 november gav inte heller något motsvarande larm.

### Resultat: MISSADE (preliminärt)

Slutsats D3: Wazuh registrerade användarskapande händelser, men något motsvarande larm kunde inte hittas i Alerting. Den separat verifierade händelsen den 19 november visar att regel 5902 registrerade ett faktiskt användarskapande utan att något motsvarande larm hittades. Händelsen ligger dock utanför perioden 11–17 november.

## D4 – Loggkedjan tystnar (T1562.001)

Loggbevis:

Monitor: D4 – Loggkedjan tystnar (elev-25).
Index: wazuh-alerts-*.
Alerting → Alerts visar 17 alerts.
Severity: 1.
Ett larm är fortfarande aktivt.
Det aktiva larmet startade 1 december 2026 kl. 17:48.
Discover visar 0 träffar för location:*elev-25* under tidsintervallet 17:00–18:00 den 1 december.
Regel 5715 visar 110 SSH-träffar.
Regel 5402 visar 219 sudo-träffar under den tidigare undersökta perioden.

### Resultat: LARMAT

Slutsats D4: Detektionen har genererat larm när loggflödet från elev-25 uteblivit. Discover visar inga mottagna loggar under den undersökta timmen. Orsaken till avbrottet är ännu inte fastställd. Det aktiva larmet behöver undersökas vidare.

Observera att D4-kontrollen avser den 1 december 2026 och därmed ligger utanför perioden 11–17 november.

Sammanfattning
Detektion	Resultat
D1 – SSH brute force	LARMAT
D2a – Inkommande brandväggsdrops	LARMAT
D2b – Utgående brandväggsdrops	LARMAT
D3 – Ny användare	MISSADE (preliminärt)
D4 – Loggkedjan tystnar	LARMAT

Samlad slutsats: D1, D2a, D2b och D4 har genererat larm. D3 har registrerat händelser i Wazuh, men motsvarande alerts har inte kunnat hittas. Resultaten för D3 och D4 innehåller även kompletterande kontroller utanför perioden 11–17 november 2026.