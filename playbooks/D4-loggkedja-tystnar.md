Playbook D4 – Loggkedjan tystnar (T1562.001)
Detektion: docs/detektion/D4-loggkedjan-tystnar.md
Författare: Philip Kwarteng (elev-25) | Testad av: Philip Kwarteng (elev-25) | Datum: 2026-11-30
ATT&CK: T1562.001 – Impair Defenses: Disable or Modify Tools
Monitor: D4 - Loggkedjan tystnar (elev-25)
Trigger: 0 träffar (IS BELOW 1) med location innehållande elev-25 under de senaste 10 minuterna, körs varje minut, severity 1
Index: wazuh-alerts-*

När används playbooken: När monitorn löser ut ett larm i Alerting → Alerts.
Vad detektionen betyder: Monitorn larmar när inga händelser från elev-25 har nått wazuh-alerts-* under de senaste 10 minuterna (600 sekunder). Om någon med root-rättigheter stoppar rsyslog för att dölja sina spår bryts loggkedjan direkt. Systemd/journald loggar då lokalt på maskinen (Stopping System Logging Service... och rsyslogd: exiting on signal 15), men den loggposten hinner inte alltid skickas vidare innan tjänsten stängts av. Tröskeln 600 sekunder är satt med marginal över både normal tystnad (uppmätt till max 60 sekunder under 08:05–08:37 den 11 nov med 347 träffar) och maximal köfördröjning vid saveOnShutdown (461 sekunder enligt loggning.md).

1. Förberedelse
1. Kontrollera i Alerting → Monitors att monitorn D4 - Loggkedjan tystnar (elev-25) är Enabled.
2. Kontrollera att övriga loggflöden fungerar: sök utan värdfilter i wazuh-alerts-* (senaste 15 minuterna) för att säkerställa att Wazuh-managern tar emot loggar generellt.
3. Ta reda på om någon planerat underhåll, omstart eller test på elev-25 under passet (t.ex. avsiktligt stopp av rsyslog för verifiering). Skriv ner tid och ansvarig.

2. Detektion och analys
Vad har hänt?
1. Öppna larmet i Alerting → Alerts. Anteckna monitor, starttid (UTC) och severity.
2. Öppna Discover, index wazuh-alerts-*. Sätt tidsfönstret till larmets starttid minus 25 minuter → larmets starttid plus 5 minuter.
3. Sök på sista kända aktivitet från värden:
   location: *elev-25*
4. Lägg till kolumnerna @timestamp, location, rule.id och rule.description. Anteckna exakt tidpunkt för den sista mottagna loggposten och vilken typ av händelse det var.
5. Kontrollera vad som hände precis innan tystnaden: loggade någon in via SSH (rule.id: 5715) eller kördes kommandon med sudo/root (rule.id: 5402) strax före den sista loggposten?
6. Kontrollera om centrala mottagaren eller nätverket är påverkat: sök efter loggar från andra värdar (t.ex. jump-servern eller grannservrar) under samma 10-minutersfönster. Om alla värdar tystnat samtidigt ligger felet centralt i loggservern, inte på elev-25.
7. Anslut till elev-25 via jump-servern (elev-25@jump) och kontrollera tjänstens status:
   systemctl status rsyslog
8. Granska lokala tjänstemeddelanden i journald för att se om tjänsten stoppades manuellt eller kraschade:
   sudo journalctl -u rsyslog -n 30 --no-pager
   Titta efter raderna "Stopping System Logging Service..." och "rsyslogd: exiting on signal 15".
9. Kontrollera köfiler och nätverksanslutning mot loggservern (port 1514/514) om tjänsten fortfarande kör:
   ls -la /var/spool/rsyslog/
   ss -tnp | grep rsyslog

Beslutspunkt – avfärda eller eskalera?
- Observation: rsyslog har stoppats som del av ett dokumenterat planerat test eller underhåll (steg 3 i förberedelsen) -> Beslut: Avfärda. Skriv in testet/underhållet (vem, kommando, tid) i triageloggen som skäl.
- Observation: rsyslog är active (running), men nätverksförbindelsen mot loggservern är nere och loggar buffras lokalt i /var/spool/rsyslog/ -> Beslut: Driftstörning (ej intrång). Notera i triageloggen och åtgärda nätverks-/anslutningsfelet.
- Observation: rsyslog är active (running), ingen köuppbyggnad finns, och tystnaden beror på extremt låg natt-/helgaktivitet -> Beslut: Falsklarm (låg aktivitet). Notera i triageloggen och utvärdera behov av heartbeat.
- Observation: rsyslog är inactive (dead) utan planerat underhåll och journald visar manuellt stopp (signal 15) eller föregående sudo/SSH-aktivitet -> Beslut: Eskalera direkt. Misstänkt sabotage/spårdöljning (T1562.001).

Eskalera till: [KONTROLLERA: rollen för triage i teamet och den som äger servern]. Underlag: larmets starttid (UTC), tidpunkt för sista loggposten i wazuh-alerts-*, utdata från systemctl status rsyslog och journalctl -u rsyslog samt eventuella föregående SSH-/sudo-händelser.

3. Begränsning, utrotning och återställning (vid eskalering)
Ha en andra SSH-session öppen mot elev-25 innan du ändrar brandvägg, konton eller loggtjänster.
1. Säkra lokala spår innan något skrivs över. Exportera lokala journald-loggar och säkerhetsloggar till en skyddad fil:
   sudo journalctl -n 200 --no-pager > /tmp/incident_journal_$(date -u +%Y%m%dT%H%M%SZ).txt
2. Se vem som loggat in och vilka som är aktiva på elev-25 just nu:
   who
   last -n 20
   sudo grep 'Accepted' /var/log/secure | tail -20
3. Se vilka root-kommandon som kördes precis innan rsyslog stoppades (auditregeln har nyckeln rootkommando):
   sudo ausearch -k rootkommando -i | tail -30
4. Kontrollera om obehöriga konton lagts till eller ändrats:
   getent passwd | tail -5
5. Begränsa åtkomsten i brandväggen om obehörig aktivitet bekräftas: säkerställ att SSH endast tillåts från jump-servern (172.20.1.2) och kontrollera reglerna med:
   sudo nft list chain inet zon in
   Ändra inga regler utan att stämma av mot flödestabellen först. Lås eventuellt komprometterat konto med sudo passwd -l <konto> efter samråd i teamet. [KONTROLLERA: teamets rutin för kontolåsning]
6. Utrotning: Kontrollera att rsyslog-konfigurationen (/etc/rsyslog.conf och /etc/rsyslog.d/*) inte har manipulerats för att filtrera bort loggar eller peka om destinationen, samt ta bort eventuella obehöriga cron-jobb eller SSH-nycklar.
7. Återställning: Starta upp loggtjänsten igen:
   sudo systemctl start rsyslog
   Verifiera att tjänsten kör felfritt:
   systemctl status rsyslog
8. Verifiera återställningen i Wazuh: gå till Discover (wazuh-alerts-*) och bekräfta att buffrade samt nya händelser från location: *elev-25* åter kommer in, och kontrollera under Alerting → Alerts att monitorn återgår till 0 aktiva alerts (tar ca 1 minut efter att första loggen mottagits).

4. Efterarbete
1. Skriv en post i docs/detektion/triagelogg.md med tid (UTC), larm, monitor, ATT&CK-id (T1562.001), observation (vad du såg i Wazuh och journalctl med exakta fält och värden), slutsats (vad du bedömer att det betyder), beslut och skäl. Håll observation och slutsats i skilda fält.
2. Stäng larmet: Acknowledge i Alerting → Alerts om larmet fortfarande står som Active efter att loggflödet återställts.
3. Vid falsklarm: dokumentera i docs/detektion/D4-loggkedjan-tystnar.md vad som bör justeras. Om falsklarm uppstår nattetid på grund av låg aktivitet bör en lokal heartbeat-logg (t.ex. logger "heartbeat" via cron var 5:e minut) införas i stället för att höja tröskeln över 600 sekunder. Ändra inte monitorn utan att mäta bruset igen.

Gränsfall (ska inte leda till åtgärd)
- En normal köfördröjning vid saveOnShutdown på upp till 461 sekunder (7 min 41 sek) täcks av 10-minuterströskeln och ska inte utlösa larm.
- Planerade tester där sudo systemctl stop rsyslog körs för att verifiera monitorn ska dokumenteras i förväg och avfärdas med granskbart skäl i triageloggen.
- Tysta perioder nattetid eller under helger då elev-25 saknar användaraktivitet kan utlösa larmet trots att rsyslog kör normalt; ska hanteras med heartbeat snarare än att sänka känsligheten.

Korstest
Låt en teamkamrat följa playbooken på ett nytt larm (kör sudo systemctl stop rsyslog på elev-25 och vänta 10 minuter tills larmet löser ut). Anteckna var de fastnade och rätta playbooken. Namn och datum: [FYLL I]
