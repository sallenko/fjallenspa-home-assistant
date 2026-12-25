# Fjällenspa – Home Assistant för spabad med Gecko in.touch 2

*Home Assistant dashboard, alerts and automations for a Gecko in.touch 2 hot tub (Svenska Bad Vancouver). Documentation in Swedish.*

![Dashboard, övre delen](dashboard-1.png)

![Dashboard, nedre delen](dashboard-2.png)

## Om projektet

Jag köpte nyligen ett spabad till stugan i fjällen. Eftersom jag inte är på plats hela tiden ville jag kunna följa badet på distans via Home Assistant och få veta direkt om något går fel. Därför byggde jag den här dashboarden, med funktionerna som beskrivs nedan.

Dashboard, statusar, larm och automationer för ett spabad från Svenska Bad, modell Vancouver, med styrsystem från Gecko (in.ye-5, in.k800 och in.touch 2). Allt bygger på [Gecko-integrationen](https://github.com/gazoodle/gecko-home-assistant) och Home Assistants egna hjälpare.

Det mesta fungerar med andra bad som har Gecko in.ye och in.touch 2, men gränsvärdena är anpassade efter ett enda bad. Se [Gränsvärden](#gränsvärden).

> Inte kopplat till Svenska Bad eller Gecko Alliance. Använd på egen risk. Automationerna kompletterar badets eget frostskydd (Smart Winter Mode) men ersätter det inte.

## Grundfunktioner

Dashboarden har tre kolumner på datorn, grupperade efter vad korten används till: läget nu och styrning, värme, samt pumpar och underhåll. Varje kolumn löper fritt nedåt så att det inte blir glapp mellan korten, och nederkanten är rak. På mobilen visas kolumnerna efter varandra i samma ordning, med smala marginaler så att korten fyller skärmen.

| Kort | Visar |
|:--|:--|
| Bild | vattentemperatur, börvärde, utetemperatur, klocka, värmarläge och frostrisk, samt status när något är fel |
| Temperatur senaste 24h | vattentemperatur och börvärde i en graf |
| Kontroller | slå på och av pump 1, pump 2, Silent Stream, vattenfall, belysning och Spa service mode |
| Temperatur | aktuell temperatur, värmarläge, status, faktiskt börvärde, Watercare och Economy mode |
| InTouch2 Status | felkoder, RF-kanal, RF-signal och kontakt med badet |
| Pump Runtime History | när pumparna gick det senaste dygnet |
| Driftstatus | om värmaren, cirkulationspumpen, ozongeneratorn och frostskyddet är på, och frostrisken |
| Underhåll & vattenstatus | hur många dagar som är kvar tills filtret ska sköljas (7 dagar) och rengöras (30 dagar) och vattnet bytas (90 dagar) |

## Ytterligare funktioner som jag ville ha med

Det här är funktionerna som badet inte har själv, och som var skälet till att dashboarden byggdes.

### Drifttid värmare: se felet innan vattnet blir kallt

Kortet räknar värmarens körningar dygn för dygn och varnar när de blir för korta. I december 2026 började värmaren i badet gå allt kortare tid per gång. Badet visade ingen felkod, och vattnet blev bara långsamt kallare:

| Dygn | Värmarens körningar | Medeltid per körning |
|:--|--:|--:|
| 11–16 december (normalt) | 7–10 | 13–15 min |
| 17 december | 15 | 6,7 min |
| 18 december | 26 | 3,9 min |
| 19 december | 48 | 1,9 min |
| 20 december | 44 | 0,9 min |

Värmaren startade allt oftare men stängdes av efter några sekunder. Med statusen i det här repot hade felet synts samma dag som det började, i stället för när vattnet redan var för kallt.

Statusen säger inte varför värmaren går för kort tid. Vanliga orsaker är för lågt flöde, till exempel ett igensatt filter eller för låg vattennivå, eller en trasig givare. Det avgörs på plats eller av en tekniker.

### Drifttid pumpar: får badet tillräckligt med filtrering?

Manualen för Vancouver rekommenderar 6 timmars filtrering per dygn. Kortet visar hur stor del av dygnet cirkulationspumpen har gått, de senaste 24 och 96 timmarna: grönt från 25 %, gult 20–25 % och rött under 20 %.

Kortet visar också hur många gånger cirkulationspumpen har startat. Det är en tidig varningssignal. När värmaren började krångla startade pumpen ungefär 60 gånger per dygn i stället för 30, eftersom den startar varje gång värmaren försöker.

Längst ner står hur länge pump 1, pump 2 och Silent Stream har gått. Där syns om temperaturstyrningen faktiskt har kört pumparna, och hur mycket badet har använts.

### Temperaturstyrning: kör pumparna när det är kallt ute

Massagepumparna går bara när någon badar, så vattnet i deras rör står still. Vid sträng kyla kör temperaturstyrningen pump 1 och, 1 minut efter att den har stannat, pump 2 när dygnssnittet ute är under gränsen. Körningarna fördelas jämnt över dygnet från starttiden. Gräns (−30 till 0 °C), starttid, antal körningar (1–10 per dygn) och körtid (1–5 min per pump) ställs in i dashboarden. Saknas utetemperaturen körs pumparna ändå.

Den kompletterar badets eget frostskydd, Smart Winter Mode, som utgår från temperaturen vid styrboxen och inte från utetemperaturen.

### Night Boost

Höjer börvärdet till Boost Temp vid starttiden (hjälparna Night Boost Temp och Night Boost Time), i högst 2 timmar. Sedan sätts börvärdet tillbaka till det du hade innan. Har någon ändrat börvärdet under boosten, till exempel på panelen, lämnas det orört. Boosten hoppar över natten om Boost Temp inte är högre än börvärdet, om badet inte är anslutet eller om Spa service mode är på.

Du får en notis när boosten är klar, inte hann nå temperaturen, avbröts eller hoppades över. Status visar Av, Väntar till 23:00, Boost Temp för låg eller Höjer till X °C, och Senast visar hur den senaste boosten slutade, till exempel "25/12 klar 23:47". Börvärdet som ska återställas sparas i en hjälpare, så boosten avslutas rätt även om Home Assistant startas om under tiden. Stänger du av Night Boost eller slår på Spa service mode under en boost avbryts den och börvärdet återställs.

### Spa service mode: ett läge för skötsel

En brytare i Home Assistant, inte i badet. När du rengör filtret eller byter vatten pausar den larmen, temperaturstyrningen och Night Boost, och statusen visar "–". Du slipper då en rad larm medan du arbetar, och allt startar igen när du stänger av den.

### Status

`sensor.spa_varmarstatus` visar om något är fel:

| Status | Visas när |
|:--|:--|
| 🔴 Cirkulationspumpen står still | pumpen har inte startat på 3 timmar |
| 🔴 Värmaren går för kort tid | de 5 senaste körningarna var under 8 minuter |
| 🔴 Vattnet är för kallt | minst 1 °C under börvärdet i 4 timmar och inte varmare än för 3 timmar sedan |
| 🟢 Allt fungerar | inget av ovanstående |
| – | service mode, ingen kontakt eller värden saknas |

"Värmaren går för kort tid" blir grön först när en körning når 8 minuter. Den påverkas alltså inte av att börvärdet ändras.

`sensor.spa_varmarlage` visar vad värmaren gör just nu: **Värmer**, **Vill värma, men är av** eller **Vilar**.

### Larm

| Händelse | Larm |
|:--|:--|
| Värmaren går för kort tid eller vattnet är för kallt | vanligt larm |
| Cirkulationspumpen står still | kritiskt larm, hörs även i tyst läge |
| Status blir grön igen efter ett fel | "fungerar igen" |
| Vatten under 20 °C | vanligt larm |
| Vatten under 10 °C | kritiskt larm |
| Badet tappar kontakten, eller kontakten är tillbaka | vanligt larm |
| RF-signal under 30 %, eller över 40 % igen | vanligt larm |
| Utetemperaturen saknas i 4 timmar | vanligt larm |

Samma fel larmar inte igen efter kontaktavbrott eller omstart. Faller väderprognosen bort laddas den om automatiskt var 15:e minut. Kritiska larm på iPhone kräver att **Critical Alerts** är påslaget för Home Assistant i telefonens inställningar.

### Gränsvärden

Gränserna bygger på en normal vecka i december för ett enda bad, med börvärde 32 °C. Kontrollera dem mot ditt eget bad.

| Gräns | Värde | Ändras i |
|:--|:--|:--|
| Normal värmarkörning | minst 8 min | `mallar/spa_varmarstatus.j2` (`480` sekunder) och dashboarden |
| Rekommenderad filtrering | 6 h/dygn (25 %) | dashboarden |
| Gult för filtrering | 20–25 % | dashboarden |
| Vattnet för kallt | 1 °C under börvärdet i 4 h | `mallar/spa_varmarstatus.j2` |
| Cirkulationspumpen står still | 3 h | `mallar/spa_varmarstatus.j2` |

## Krav

**Från HACS:**
- [Gecko](https://github.com/gazoodle/gecko-home-assistant)
- [layout-card](https://github.com/thomasloven/lovelace-layout-card)
- [card-mod](https://github.com/thomasloven/lovelace-card-mod)
- [apexcharts-card](https://github.com/RomRider/apexcharts-card)

**Inbyggt i Home Assistant:**
- SQL, History stats, Template och Statistics, för hjälparna
- Met.no eller annan väderintegration, för utetemperaturen
- Time & Date, för klockan på bilden (`sensor.time`)
- Mobile App, för notiser
- Recorder, som är påslaget från början. SQL-frågan och diagrammen läser dess historik.

Allt skapas som hjälpare i gränssnittet, och inget behöver läggas i `configuration.yaml`. Testat med Home Assistant 2026.3.

`notify.notify` skickar till alla telefoner som har Home Assistant-appen inloggad. Vill du att larmen bara ska gå till en telefon byter du till `notify.mobile_app_<telefonens namn>` i automationerna.

## Installation

1. **Byt namn på entiteterna.** Gecko-integrationen döper entiteterna efter badets namn. Här heter badet `fjallenspa`, till exempel `sensor.fjallenspa_current_temperature`. Sök och ersätt `fjallenspa` med ditt bads namn i alla filer. Byt också `weather.forecast_home` mot din väderentitet.
2. **Skapa hjälparna.** Följ [`docs/hjalpare.md`](docs/hjalpare.md).
3. **Skapa automationerna.** För varje fil i [`automationer/`](automationer/): gå till **Settings > Automations & scenes > Create automation > Create new automation > ⋮ > Edit in YAML**, klistra in och tryck **Save**.
4. **Lägg till dashboarden.** Skapa en ny dashboard, öppna **Edit dashboard > ⋮ > Raw configuration editor** och klistra in [`dashboard/fjallenspa-dashboard.yaml`](dashboard/fjallenspa-dashboard.yaml).
5. **Lägg in en bild.** Bildkortet visar `/local/spa.jpg`, alltså `config/www/spa.jpg`. Ingen bild följer med.

## Anpassa till ditt bad

Repot är byggt för ett bad med två pumpar, Silent Stream och vattenfall. Har ditt bad något annat:

| Ditt bad | Ändra |
|:--|:--|
| Annat namn i Gecko-integrationen | sök och ersätt `fjallenspa` i alla filer |
| Bara en pump | ta bort Pump 2 i Kontroller, i tabellen i Drifttid pumpar och i Pump Runtime History, ta bort hjälparna för pump 2, och ta bort stegen från `delay` och nedåt i [`spa_pumpschema_temperaturstyrning.yaml`](automationer/spa_pumpschema_temperaturstyrning.yaml) |
| Ingen Silent Stream eller blåsmaskin | ta bort raden i Kontroller, i Drifttid pumpar och i Pump Runtime History, och de två hjälparna |
| Inget vattenfall | ta bort raden i Kontroller |
| Annan rekommenderad filtrering | ändra `from: 20` och `from: 25` i mätarna och texten i Drifttid pumpar |
| Annan normal körtid för värmaren | ändra `480` (sekunder) i [`spa_varmarstatus.j2`](mallar/spa_varmarstatus.j2), `'y': 8` och texten "8 min" i dashboarden |
| Annan väderintegration | byt `weather.forecast_home` i mallen Utetemperatur och i Met.no-automationen |

Gränsvärdena är i °C. Använder du Fahrenheit behöver alla temperaturgränser räknas om.

## Om Gecko-integrationen

Det här är inte uppenbart och var svårt att hitta:

- **Fläktentiteterna** för pump 1, pump 2, Silent Stream och vattenfall visar vad som är begärt, inte vad pumpen gör. Det verkliga läget finns i `sensor.fjallenspa_pump_1_state`, `_pump_2_state` (`OFF`, `LOW`, `HIGH`), `_blower_state` och `_waterfall_state` (`OFF`, `ON`).
- **"Heating" i klimatentiteten** betyder att vattnet är under börvärdet, inte att värmaren går. Använd `binary_sensor.fjallenspa_heating`.
- **Circulating Pump** betyder att pumpen får ström, inte att vattnet faktiskt flödar. Ett igensatt filter syns inte här.
- **Vattenfallet** följer cirkulationspumpen och går när den går.
- **Cirkulationspumpen** går både under filtercyklerna och när badet behöver värmas. Andelen i Drifttid pumpar är alltså filtrering plus värmning.
- **Badets påminnelser** för att skölja och rengöra filtret och byta vatten räknar inte ner på alla bad. Därför har dashboarden egna datum.
- **Smart Winter Mode** är badets eget frostskydd. Risken anges som `NO`, `LO`, `MED`, `HI` eller `EXTREME`. Enligt Gecko styrs den av temperaturen vid styrboxen, inte av utetemperaturen, så den kan vara hög vid plusgrader. Hur ofta pumparna körs vid varje nivå varierar mellan tillverkare och är inte bekräftat för det här badet.
- **Faktiskt börvärde** (`real_target_temperature`) kan skilja sig från det inställda, till exempel i economy-läge. Statusarna jämför med det faktiska.
- **Historiken** sparas 10 dagar med standardinställningen. Diagrammen och SQL-frågan kan inte visa mer än så.

## Felsökning

| Problem | Orsak och lösning |
|:--|:--|
| "Unknown entity" i en automation | Hjälparen saknas eller har ett annat Entity ID. Kontrollera Entity ID under **Settings > Devices & services > Entities**. |
| Silent Stream eller en pump visar alltid 0 | History stats skiljer på stora och små bokstäver. `ON` räknas, `On` gör det inte. Kontrollera det verkliga värdet under **Developer tools > States**. |
| "SQL query invalid" när SQL-sensorn skapas | Kontrollera att `fjallenspa` är utbytt i frågan. Frågan i repot är testad med SQLite 3.39–3.53. Äldre versioner klarar inte alla fönsterfunktioner. |
| Status visar "–" | Ingen kontakt med badet, inga nya värden på 15 minuter, Spa service mode är på, eller så ger SQL-sensorn inga värden. |
| Drifttid värmare visar bara "–" i tabellen | `sensor.spa_varmardata` saknas eller ger inga värden. Sök på "sql" under **Settings > System > Logs**. |
| Diagrammen är tomma eller korta | De bygger på historiken och fylls på under 10 dygn efter installationen. |
| Temperaturstyrningen kör aldrig | Nya reglage startar på lägsta värde, så gränsen står på −30 °C. Ställ in gräns, starttid och körtid. |
| Kritiska larm hörs inte i tyst läge | Slå på **Critical Alerts** för Home Assistant i telefonens inställningar under Notifications. |
| Samma fel larmar inte igen | Det är meningen. Hjälparen Spa värmarlarm senast minns det senaste larmet. |
| Korten ser trasiga ut eller texter hamnar fel | card-mod, layout-card eller apexcharts-card saknas eller är inte laddade. |

## Mappstruktur

```
fjallenspa-home-assistant/
├── README.md
├── LICENSE
├── dashboard-1.png
├── dashboard-2.png
├── dashboard/
│   └── fjallenspa-dashboard.yaml
├── automationer/
│   ├── spa_varmarstatus.yaml
│   ├── spa_temperature_alerts.yaml
│   ├── spa_pumpschema_temperaturstyrning.yaml
│   ├── night_boost.yaml
│   ├── spa_service_mode_toggle.yaml
│   ├── spa_systemstatus_ej_connected.yaml
│   ├── spa_systemstatus_aterstalld.yaml
│   ├── spa_rf_signal_lag.yaml
│   ├── spa_rf_signal_aterstalld.yaml
│   ├── larm_vaderprognos_saknas.yaml
│   └── met_no_ladda_om.yaml
├── mallar/
│   ├── spa_varmarstatus.j2
│   ├── spa_varmarlage.j2
│   ├── temperaturstyrning_status.j2
│   ├── spa_frostrisk.j2
│   ├── night_boost_status.j2
│   └── utetemperatur.j2
├── sql/
│   └── spa_varmardata.sql
└── docs/
    └── hjalpare.md
```

## Licens

MIT, se [LICENSE](LICENSE).