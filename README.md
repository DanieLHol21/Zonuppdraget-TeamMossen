# Zonuppdraget – Team 6 Mössen
 
Leveransen för Zonuppdraget (ITSX26, hösten 2026). När vi kom in var kundens internnät platt och loggarna låg bara lokalt. Nu är nätet uppdelat i zoner efter tillgångarnas skyddsvärde, allt som inte står i flödestabellen nekas i två brandväggslager, och loggarna skickas krypterat till en central loggserver där Wazuh larmar.
 
## Läsanvisning
 
Ska du ta över miljön? Börja med zonmodellen och flödestabellen – allt annat bygger på dem. Läs sedan regelverket och testprotokollen, och sist loggstrategin och playbookarna. Beslutsunderlaget förklarar varför vi valde som vi gjorde.
 
## Innehållsförteckning
 
| Del | Vad den visar | Var |
| --- | --- | --- |
| Adressplan | Subnät per zon, storlek och tillväxtmarginal | [docs/network/adressplan.md](docs/network/adressplan.md) |
| Tillgångsförteckning och klassning | Tillgångarna och deras K/R/T | [docs/project/tillgangsforteckning.md](docs/project/tillgangsforteckning.md), [docs/security/klassicifiering.md](docs/security/klassicifiering.md) |
| Zonmodell med flödestabell | Zonerna och varje tillåtet flöde (F1–F13) | [docs/network/zonmodell.md](docs/network/zonmodell.md) |
| Regelverk med spårbarhetslista | nftables-regler med flödes-id, molnbrandväggens regler | [configs/nftables/](configs/nftables/), [docs/security/](docs/security/) |
| Testprotokoll med verifieringsskript | Tillåtna och nekade testfall med förväntat och faktiskt utfall | [docs/testresultat/](docs/testresultat/), [scripts/](scripts/) |
| Loggstrategi med skyddsbeskrivning | Vad som loggas, varför, och hur loggkedjan skyddas | [docs/logging/](docs/logging/), [configs/rsyslog/](configs/rsyslog/) |
| Detektioner och playbooks | D1–D4 och hur larmen hanteras | [docs/detektion/](docs/detektion/), [playbooks/](playbooks/) |
| Härdningsrapport | SELinux, egen policy för zonvakt, verifiering efter omstart | [docs/hardning/](docs/hardning/) |
| Incidentrapport | Utredd incident med tidslinje (vecka 8) | [docs/incident/incidentrapport.md](docs/incident/incidentrapport.md) |
| Beslutsunderlag | Beslut, alternativ och motivering (ADR) | [docs/beslutsunderlag.md](docs/beslutsunderlag.md) |
| Metodbilaga för AI-stöd | Prompter, råsvar och hur varje påstående dömdes | [docs/hardning/metodbilaga-ai.md](docs/hardning/metodbilaga-ai.md) |
 
## Mappstruktur
 
```
configs/     konfiguration som ligger på servrarna (nftables, rsyslog, SELinux)
docs/        all dokumentation, sorterad per område
playbooks/   hur larmen hanteras, steg för steg
scripts/     testskript och verifieringsskript
diagrams/    zonskiss
```
 
## Teamet
 
| Namn | Server |
| --- | --- |
| Daniel | elev-22 |
| Emma | elev-37 |
| Philip | elev-25 |
| Rrezart | elev-12 |
 
Vem som har gjort vad syns i brancherna, commit-historiken och de namngivna avsnitten i dokumentationen. Varje del arbetades fram i en egen branch och slogs ihop till `main` via en pull request som en annan i teamet granskade. Så här ser du varje persons bidrag:
 
```
git shortlog -sn                      # antal commits per person
git log --author="Namn" --oneline     # en persons egna commits
git log --author="Namn" --name-only   # vilka filer personen har ändrat
```
