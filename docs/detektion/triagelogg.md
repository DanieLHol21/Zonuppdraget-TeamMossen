# Triagelogg

Observationer hålls åtskilda från slutsatser. Skriv tider i UTC.

| Tid (UTC) | Larm | Observation (vad syns, med fält och värden) | Slutsats (vad tror vi) | Åtgärd | Skäl till avfärdande (om avfärdat) |
|---|---|---|---|---|---|
| 2026-12-01 20:47 | T1110 brute force mot min server · trigger "minst 5 misslyckade (5710/5712)" · T1110 · elev-12 | 8 träffar 20:47:19–20:47:25: 7 × 5710, 1 × 5712. data.srcip = ctf (172.20.1.10). data.srcuser påhittade (demo…). Ingen 5715/40112/5902 från källan 20:45–21:20. | Planerat test från ctf, inget intrång | Avfärdat enligt playbooks/D1-SSH-bruteforce.md. Ingen ändring i regler eller konton. Triage: Rrezart (elev-12). | `kontrollera U9.3 start` kördes från jump 20:47:16 UTC. Beslutstabellen rad 1: känd källa + planerat test. |
