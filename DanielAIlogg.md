## U6.4 logg

Frågade  syntaxet om hur jag kan bättre visualisera json filen rad per rad så att det blir lättare att hitta flaggan

## wazuh hjälp

Frågade om vart man kan hitta saker och hur visualisationer fungerar

## övrigt
Gör en skiss of zonmodellen så att jag kan bättre visualisera varför olika zoner finns
svar en zonskiss med zioner som jag frågat efter
verifierat genom att kolla på vår zonmodell och zoner

## SELinux

Hur fungerar SELinux, DAC och MAC, och hur kan SELinux begränsa processer även när de körs som root?

Felsökning av SELinux relaterade problem med filkontexter och policyer 

Vad gör .te- / .fc-filer i en SELinuxpolicyn och hur fungerar de tillsammans?

## Nftables 27nov

-Vad är connection tracking och established,related/ skillnade mellan drop och reject
förklarade vad skillnaden var och använde bra exempel att skilja mellan drop och reject, samma med established och related
Verifierat genom U4.5 kontrollen som var port 22459 reject och 29520 drop. De nekade testfallen tog ca 3000ms. SSH från jump och DNS (F11a-till) fungerar utan egna regler för svaren

Hur kan jag felsöka och kontrollera att mina nftablesregler faktikst fungerar ?
syntax kontroll med nft -c-f 
verifierat genom nft -c som vissade 2 typos i min branvägg

## Zonmodell

Hjälp med kopplingen av  min brandväggskonfiguration till teamets flödestabell och zonmodell
Svarat vilka regler (D;F) är samma i min vs flödestabellen och vilka saknas helt
verifierat och jämfört med zonmodell.md och gruppmedlems regelverk

Vilka flöden hör till min server och vilka ska filtreras på värden respektive i molnbrandväggen?
svar att molnbrandväggen ser bara den publika trafiken på eth0
verifierat med att kolla på nft list ruleset och moln branvägg regel listan

## Vecka 8 grupparbete

Hur analyserar jag en PCAP med Wireshark (syntax hjälp)?
svarade att försökja scp att ladda ner pcap filen först som inte gick för att jag var på jump
verifierat med att filen kom fram

Kan jag avkoda base 32 i terminalen
svarade med syntax echo ... tr a-z etc. 
verifierat genom att köra en base 32 som gav order fjol

Vad är/ Hur kan jag identifiera DNStunnling
svarat med dns tunell är när dns payload har text eller kod i sig och hur kan man identifiera den genom att dns msg är lång
verifierat genom att köra dns.qry,name.len > xx och såg misstänksam paket

Hjälp med wazuh discover (U8.3)
svar att jag behöver lägga till logg column i wazuh med tiden för att kunna matcha källa och port
verifierat med att bara en av sex stämde på alla tre ip port tid

felkonfiguration vs ett faktiskt angrepp hur kan jag skilja på dem

## Loggninig

Skillnad mellan tcp 514 och 6514 TLS
514 är klartext från vecka 4 som jag har glömt att ta bort och 6514 är TLS från vecka 5 som ersätter 514 från vecka 4
verifierat med kommano som visade 40+ köfiler fwd kern* från 4/11

Hur rensar jag loggkön
ta bort gamla filen i 60-branvägg och radera gamla loggfiler
ej verifierat

## Git
Kan jag flytta filer i file explorer och sen köra git eller måste jag göra file cleanupen med commandos
git add -A tar med flyttar och raderingar 
verifierat med git status

Varför syns inte filerna från main på min branch
svar för att branched skapaded inna fileran lades till i main git pull fungerar inte då
verifierat med ls docs/incident/ efter mergen som visade filerna

## Testscript 26 nov

- Hjälp mig med syntaxet för testscript template för nftables 
Förklarat testscript templaten från studieguiden och att den läser en csv fil rad för rad
verifierad med att köra min egen skript

- Hur felsöker jag Bashscript och verifierar att testerna ger rätt resultat?
ls -l visade att fillen äggdes av root som var rättat med chown och chmod +x
verifiering Efter rättningen visade körningen på elev-22 PASS: 7. Varje tyst resultat bekräftades med en loggrad i journalctl

- Syntax för att skriva resultat från testskriptkörningen med csv
svarat ned ./test.sh testfall.csv elev-22 | tee resultat-elev-22.csv
verifierat genom att köra filen och sen öppnat resultat-elev-22 för att se om det har funkat
