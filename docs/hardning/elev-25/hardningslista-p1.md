# Härdningslista – Person 1 (SSH och konton)

**Ansvarig:** Philip Kwarteng (Person 1)  
**Server:** `elev-25`  
**Verifieringsskript:** `scripts/verifiera-hardning-p1.sh`

## Härdningsåtgärder

| Person | Åtgärd | Motivering | Effekt | Hur den verifierades | Skript |
| :--- | :--- | :--- | :--- | :--- | :--- |
| Person 1 (Philip) | Inaktivera lösenordsautentisering i SSH (`PasswordAuthentication no`) och kräv publika nycklar (`PubkeyAuthentication yes`) | Förhindrar brute force- och ordlisteattacker mot SSH-tjänsten utan att bryta CTF-serverns nyckelinloggning för `root` från `172.20.1.10`. | Alla SSH-inloggningar kräver giltig SSH-nyckel; lösenordsbaserade försök nekas direkt vid handskakning. | Kontrollerat aktiv konfiguration med `sudo sshd -T \| grep passwordauthentication` samt testat inloggning utan nyckel från jump-servern (`Permission denied (publickey)`). | `scripts/verifiera-hardning-p1.sh` |
| Person 1 (Philip) | Begränsa antal autentiseringsförsök per SSH-anslutning (`MaxAuthTries 3`) och inaktivera `X11Forwarding no` | Minskar attackytan vid nyckelprovning och stänger av grafisk vidarebefordran som inte behövs på en härdad server. | SSH-sessionen kopplas ned efter 3 misslyckade försök och X11-tunnling är blockerad. | Verifierat aktiv SSH-konfiguration med `sudo sshd -T \| grep -E "maxauthtries\|x11forwarding"`. | `scripts/verifiera-hardning-p1.sh` |
| Person 1 (Philip) | Begränsa privilegierad `sudo`-behörighet (`wheel`-gruppen) till enbart administratörskontot (`student`) | Följer principen om minsta möjliga privilegium (Least Privilege) så att inga obehöriga eller komprometterade tjänstekonton kan eskalera rättigheter. | Endast kontot `student` (utöver `root`) kan köra administrativa kommandon via `sudo`. | Kontrollerat medlemmar i `wheel` med `getent group wheel` samt granskat `/etc/sudoers` och `/etc/sudoers.d/`. | `scripts/verifiera-hardning-p1.sh` |
| Person 1 (Philip) | Säkerställ att system- och tjänstekonton har icke-interaktivt skal (`/sbin/nologin` eller `/bin/false`) och att inga okända konton har UID 0 | Förhindrar att tjänstekonton används för interaktiv skalinloggning och säkerställer att `root` är det enda kontot med UID 0. | Endast avsedda användarkonton har ett interaktivt skal; inga dolda superanvändarkonton finns. | Kontrollerat `/etc/passwd` för konton med UID 0 samt konton med giltigt inloggningsskal. | `scripts/verifiera-hardning-p1.sh` |

## Driftnotering kring `root`-åtkomst
`PermitRootLogin` är konfigurerad som `without-password` (nyckelinloggning tillåten) och `root`-kontots `authorized_keys` har inte ändrats, eftersom `ctf`-servern (`172.20.1.10`) autentiserar som `root` med SSH-nyckel för automatiserade kontroller.
