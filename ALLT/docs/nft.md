## Chain in

| Ordning | Regel | Flöde | Vad den gör | Varför |
|---|---|---|---|---|
| 1 | `tcp dport 22459 reject with tcp reset` | U4.5 | avisar all på tcp/2459 med ett RST paket | porten är förbjuden vi ger en snabb nej så att ingen hänger |
| 2 | `ip saddr 172.20.1.10 tcp dport 29520 accept` | U4.5 | släpper in anslutningar på tcp/29520 från ctf servern | Interna porten ska bara nås från ctf servern |
| 3 | `tcp dport 29520 drop` | U4.5 | tyst, droppar alla anslutningar som inte är fron ctf servern | så att andra inte ens ser att porten finns |
| 4 | `ct state established,related accept` | grundregel | släpper in paket som redan är "established" till en anslutning eller paket som tillhör den | branväggen kommer ihåg anslutninaar som har släppts in och svaren på dem släppn in/ut automatiskt såd et räcker med en regel per flöde |
| 5 | `ct state invalid drop` | grundregel | droppar paket som inte tillhör någon giltig anslutning | såna paket har ingen legitim syfte |
| 6 | `iifname "lo" accept` | grundregel | släpper in trafik som servern skickar till sig själv | interna tränster pratar med varandra hela tiden via loopback och skulle sluta funka utan regeln |
| 7 | `ip saddr 172.20.1.2 tcp dport 22 accept` | F3 (D1) | släpper in tcp/22 (ssh) men bara från jump servern | enligt (F3) är jump den enda amdins väg in |
| 8 | `ip saddr 172.20.1.10 tcp dport 22 accept` | F13a (D2) | släpper in tcp/22 (ssh) från ctf | ctf servern loggar in på servern för att kontrollera ctfer |
| 9 | `ip saddr 172.20.1.10 tcp dport 80 accept` | F13b (U7.2) | tcp/80 från ctf över labnättet | webbkontroll för U7.2 |
| 10 | `ip saddr 172.20.1.10 tcp dport 7522 accept` | F13c (U7.3) | släpper iun zonvakt från ctf på tcp/7522 | kontroll för zonvakt U7.3 |
| 11 | `iifname "eth0" tcp dport 80 accept` | F1 | släpper in all trafik på tcp/80 om det kommer från eth0 | Personer från webb ska nå webbplatsen, alla andra i labb eller teamnättet inte når port 80 denna vägen |
| 12 | `limit rate 10/minute … log prefix "ZON-IN-DROP "` | loggning | skriver en rad i loggen med perficet zonindrop för alla paket som inte kom in, max 10/min |  |
| – | `policy drop` | allt annat | tyst kastar allt som inte matchat någpon regel ovan | enligt zero trust bara det som står i flödestabellen tillåts |

## Chain ut

| Ordning | Regel | Flöde | Vad den gör | Varför |
|---|---|---|---|---|
| 1 | `ct state established,related accept` | grundregel | släpper ut paket som redan är "established" till en anslutning eller paket som tillhör den | branväggen kommer ihåg anslutninaar som har släppts in och svaren på dem släppn in/ut automatiskt såd et räcker med en regel per flöde |
| 2 | `ct state invalid drop` | grundregel | droppar paket som inte tillhör någon giltig anslutning | såna paket har ingen legitim syfte |
| 3 | `iifname "lo" accept` | grundregel | släpper ut trafik som servern skickar till sig själv | interna tjänster pratar med varandra hela tiden via loopback och skulle sluta funka utan regeln |
| 4 | `ip daddr { 185.12.64.1, 185.12.64.2 } … th dport 53 accept` | F11a (D3) | släpper ut DNS med båda udp och tcp till Hetzners resolvers | dns behövs för uppdateringar, specifik DNS service används så att servern inte kan prata DNS med vem som helts |
| 5 | `udp dport 123 accept` | F11b (D4) | släpper NTP enligt f11b | tid sync. är viktigt för loggarnas tidstämplar t.ex |
| 6 | `ip daddr 172.20.1.58 tcp dport 6514 accept` | F7 (D5) | släpper ut tcp/6514 till loggservern | centralt loggning via TLS |
| 8 | `tcp dport 443 accept` | F11c (D7) | släpper ut tcp/443 | säkerhetsuppdatering via dnf |
| 12 | `limit rate 10/minute … log prefix "ZON-IN-DROP "` | loggning | skriver en rad i loggen med perficet zonindrop för alla paket som inte kom in, max 10/min |  |
| – | `policy drop` | allt annat | tyst kastar allt som inte matchat någpon regel ovan | enligt zero trust bara det som står i flödestabellen tillåts |

## Frågor

**Varför står reglerna i den ordning de gör?** ordningen spelar roll eftersom nft läses uppifrån och t.ex med regeln `tcp dport 22459 reject with tcp reset` där vi vill att den droppas behövs den vara oven ct established regeln 

**Vad gör `ct state established,related` och `invalid`?** Brandväggen kommer ihåg anslutningar den har släppt in/ut


**Vad är skillnaden mellan `reject` och `drop`?**  drop kasta paketet tyst med ingen svar till avsändaren, reject skickar tillaka ett nej

**Ändringar sedan valideringen:**
koppal regler till flödestabellen