## U6.4 logg

frågade ai syntaxet om hur jag kan bättre visualisera json filen rad per rad så att det blir lättare att hitta flaggan

## wazuh hjälp

frågade om vart man kan hitta saker och hur visualisationer fungerar 

Datum (ungefärligt)

Fråga till AI

AI:s svar / förslag

Verifiering

14/11/2026

Vad är skillnaden mellan DAC och MAC, och varför kan SELinux begränsa root?

AI förklarade skillnaden mellan traditionella Linux-rättigheter och SELinux policy. DAC använder användare, grupper och filrättigheter medan MAC använder policy och kontexter för att begränsa processer.

Kontrollerades mot kursmaterialet om SELinux. Skillnaden mellan DAC och MAC studerades med instuderingsfrågor.

14/11/2026

Vad är skillnaden mellan Enforcing, Permissive och Disabled?

AI förklarade att Enforcing tillämpar policyn, Permissive loggar avvikelser men tillåter dem och Disabled innebär att SELinux inte är aktivt.

Verifierades genom att studera SELinux-lägena och använda getenforce för att kontrollera det aktuella läget.

19/11/2026

Varför får Apache 403 när SELinux är aktiverat, trots att Linux filrättigheter verkar tillåta åtkomst?

AI förklarade att filerna kan ha fel SELinux-kontext och att Apache behöver rätt typ, exempelvis httpd_sys_content_t, för att få åtkomst enligt SELinux policy.

Kontrollerades genom att undersöka filkontexter med ls -Z och studera användningen av semanage fcontext och restorecon.

19/11/2026

Vad gör .te och .fc i en SELinux-policy för Zonvakt?

AI förklarade att .te definierar typer, domäner och tillåtna regler medan .fc kopplar filvägar till SELinux-kontexter.

Kontrollerades mot kursens SELinux-material och policyfilerna i övningen.

20/11/2026

Vad betyder type filter hook input priority filter; policy drop; i nftables?

AI förklarade att kedjan är en filterkedja kopplad till INPUT-hooken, att priority bestämmer dess relativa ordning vid hooken och att DROP är standardpolicy för trafik som inte tillåts.

Kontrollerades genom att läsa nftables-konfigurationen och jämföra den med kursens nätverks- och brandväggsmaterial.

20/11/2026

Vad betyder ct state established,related accept och varför används den?

AI förklarade att conntrack håller reda på anslutningarnas tillstånd och att regeln tillåter paket som tillhör etablerade eller relaterade anslutningar.

Kontrollerades genom att studera regeln i nftables-konfigurationen och dess placering i kedjan.

26/11/2026

Hur ska mina nftables-regler kopplas till teamets flow table?

AI hjälpte till att identifiera möjliga kopplingar mellan D-reglerna och F-flödena, exempelvis SSH från jump, DNS, NTP, HTTPS och TLS-loggning. AI påpekade att kopplingarna måste verifieras mot serverns faktiska zon och adresser.

Jämfördes mot docs/network/zonmodell.md och den egna nftables-konfigurationen. Kopplingarna behöver verifieras innan slutlig ändring av reglerna.

26/11/2026

Hur ska U4.5 hanteras när dokumentationen anger 29510 men porten som används är 29520?

AI identifierade skillnaden mellan dokumenterad port och intern port och föreslog att dokumentation och regler skulle granskas mot övningens krav innan ändringar görs.

Portarna jämfördes med den egna nftables-konfigurationen. Dokumentationen behöver korrigeras och testas mot övningens förväntade beteende.

26/11/2026

Varför fungerar inte loggning till TCP 514 och vad bör kontrolleras?

AI föreslog att rsyslog-konfigurationen, den gamla forwarding-destinationen och brandväggens regler skulle undersökas. Teamets flow table anger TLS-loggning över TCP 6514.

Ska verifieras genom att undersöka rsyslog-konfigurationen, köstatus och om loggar når den centrala loggservern.

26/11/2026

Hur ska ett testscript för nftables verifiera att reglerna fungerar?

AI förklarade att ett testscript bör skicka faktisk nätverkstrafik och verifiera både tillåtna och nekade anslutningar, jämföra förväntat resultat med faktiskt resultat och dokumentera utfallet.

Den tidigare testmetoden granskades mot lärarens feedback. En ny testmetod ska utformas med Week 4-materialet som grund.

28/11/2026

Hur hämtar jag en PCAP-fil från jump-servern till min egen VM?

AI förklarade hur scp används för att kopiera filen direkt från jump-servern till den lokala VM:n och att filen först ska hämtas till jump-servern med kursens CTF-kommando.

Verifieras genom att köra ls -lh på jump-servern och därefter kontrollera att filen finns på den egna VM:n efter kopiering.
