# Härdningsrapport – Systemhärdning och verifiering

**System:** `elev-25`  
**Målgrupp:** Driftpersonal och systemförvaltning  
**Syfte:** Detta dokument sammanfattar genomförda härdningsåtgärder på servern, varför de har införts, vilken effekt de ger i drift samt hur varje åtgärd kan verifieras på nytt med omkörbara skript.

---

## 1. Driftförutsättningar och undantag

Vid all drift och vidareutveckling av servern gäller följande begränsningar:
- **Administrativ SSH-åtkomst (`root`):** `PermitRootLogin` med SSH-nyckel (`without-password`) samt `root`-kontots auktoriserade nyckel från kontrollservern (`172.20.1.10`) **får inte tas bort eller blockeras**, då automatiserade drift- och verifieringskontroller kräver denna anslutning.
- **Krypterad loggvidarebefordran:** Utgående TLS-trafik mot loggservern (`172.20.1.58:6514`) måste alltid tillåtas i brandväggen för att central loggning i Wazuh inte ska brytas.

---

## 2. Sammanställd tabell över härdningsåtgärder

| Person | Åtgärd | Motivering | Effekt | Hur den verifierades | Skript |
| :--- | :--- | :--- | :--- | :--- | :--- |
| Person 1 (Philip) | Inaktivera lösenordsautentisering i SSH (`PasswordAuthentication no`) och kräv publika nycklar (`PubkeyAuthentication yes`) | Förhindrar brute force- och ordlisteattacker mot SSH-tjänsten utan att bryta kontrollserverns nyckelinloggning för `root` från `172.20.1.10`. | Alla SSH-inloggningar kräver giltig SSH-nyckel; lösenordsbaserade försök nekas direkt vid handskakning. | Kontrollerat aktiv konfiguration med `sudo sshd -T` samt testat anslutning utan nyckel från jump-servern (`Permission denied (publickey)`). | `scripts/verifiera-hardning-p1.sh` |
| Person 1 (Philip) | Begränsa antal autentiseringsförsök per SSH-anslutning (`MaxAuthTries 3`) och inaktivera `X11Forwarding no` | Minskar attackytan vid nyckelprovning och stänger av grafisk vidarebefordran som inte behövs på en härdad server. | SSH-sessionen kopplas ned efter 3 misslyckade försök och X11-tunnling är blockerad. | Verifierat aktiv SSH-konfiguration med `sudo sshd -T \| grep -E "maxauthtries\|x11forwarding"`. | `scripts/verifiera-hardning-p1.sh` |
| Person 1 (Philip) | Begränsa privilegierad `sudo`-behörighet (`wheel`-gruppen) till enbart administratörskontot (`student`) | Följer principen om minsta möjliga privilegium (Least Privilege) så att inga obehöriga konton kan eskalera rättigheter. | Endast kontot `student` (utöver `root`) kan köra administrativa kommandon via `sudo`. | Kontrollerat medlemmar i `wheel` med `getent group wheel` samt granskat `/etc/sudoers` och `/etc/sudoers.d/`. | `scripts/verifiera-hardning-p1.sh` |
| Person 1 (Philip) | Säkerställ att system- och tjänstekonton har icke-interaktivt skal (`/sbin/nologin` eller `/bin/false`) och att inga okända konton har UID 0 | Förhindrar att tjänstekonton används för interaktiv skalinloggning och säkerställer att `root` är det enda kontot med UID 0. | Endast avsedda användarkonton har ett interaktivt skal; inga dolda superanvändarkonton finns. | Kontrollerat `/etc/passwd` för konton med UID 0 samt konton med giltigt inloggningsskal. | `scripts/verifiera-hardning-p1.sh` |
| *Person 2* | *Inväntar leverans från Person 2 (minst 2 rader)* | – | – | – | `scripts/verifiera-hardning-p2.sh` |
| *Person 3* | *Inväntar leverans från Person 3 (minst 2 rader)* | – | – | – | `scripts/verifiera-hardning-p3.sh` |
| *Person 4* | *Inväntar leverans från Person 4 (minst 2 rader)* | – | – | – | `scripts/verifiera-hardning-p4.sh` |

---

## 3. Omkörbar verifiering för driftpersonal

Samtliga verifieringsskript i `scripts/` är skrivna för att vara **idempotenta (skrivskyddade)** – de läser enbart serverns aktuella konfiguration och gör inga förändringar i systemet. Vid godkänd kontroll returnerar respektive skript avslutningskod `0`.

För att verifiera hela härdningen efter en omstart eller driftändring, kör följande kommandon på servern:

```bash
bash scripts/verifiera-hardning-p1.sh
# Lägg till anrop för p2, p3 och p4 när dessa är incheckade:
# bash scripts/verifiera-hardning-p2.sh
# bash scripts/verifiera-hardning-p3.sh
# bash scripts/verifiera-hardning-p4.sh
