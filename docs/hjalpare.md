# Hjälpare

Alla hjälpare skapas under **Settings > Devices & services > Helpers > Create helper**. SQL läggs till som integration.

Entity ID bildas av namnet när hjälparen skapas (å, ä och ö blir a, a och o). Skriv därför namnen exakt som i tabellerna, annars hittar dashboarden och automationerna dem inte.

Ikonen sätts i hjälparens inställningar (kugghjulet **Settings > Icon**). Ett par rader i dashboarden har en egen ikon som går före.

## Mallar (Template)

| Name | Entity ID | Typ | Mall | Ikon |
|:--|:--|:--|:--|:--|
| Spa varmarstatus | `sensor.spa_varmarstatus` | Sensor | [`spa_varmarstatus.j2`](../mallar/spa_varmarstatus.j2) | |
| Spa värmarläge | `sensor.spa_varmarlage` | Sensor | [`spa_varmarlage.j2`](../mallar/spa_varmarlage.j2) | |
| Temperaturstyrning status | `sensor.temperaturstyrning_status` | Sensor | [`temperaturstyrning_status.j2`](../mallar/temperaturstyrning_status.j2) | `mdi:calendar-clock` |
| Spa frostrisk | `sensor.spa_frostrisk` | Sensor | [`spa_frostrisk.j2`](../mallar/spa_frostrisk.j2) | |
| Night Boost Status | `sensor.night_boost_status` | Sensor | [`night_boost_status.j2`](../mallar/night_boost_status.j2) | |
| Utetemperatur | `sensor.utetemperatur` | Sensor | [`utetemperatur.j2`](../mallar/utetemperatur.j2) | |

**Utetemperatur** har också Unit of measurement `°C`, Device class `Temperature` och State class `Measurement`. Byt `weather.forecast_home` mot din väderentitet.

## Statistics

| Fält | Värde |
|:--|:--|
| Name | `Utetemperatur snitt 24h` |
| Entity | `sensor.utetemperatur` |
| Statistic characteristic | Average step |
| Max age | 24 h |
| Keep last sample | på |
| Precision | 1 |

## SQL

Läggs till under **Settings > Devices & services > Add integration > SQL**.

| Fält | Värde |
|:--|:--|
| Name | `Spa varmardata` |
| Database URL | tomt (Home Assistants egen databas) |
| Column | `medel_min_24h` |
| Query | [`sql/spa_varmardata.sql`](../sql/spa_varmardata.sql) |
| Unit of measurement | `min` |
| State class | Measurement |

Övriga kolumner i frågan blir attribut: `antal`, `tid`, `medel`, `langsta`, `kortaste` och `kallt`, var och en med `_24h` och `_96h`, samt `langsta_5`, `senast_start`, `senast_tid`, `kallt_i_rad` och `temp_3h`.

Frågan läser historiken i recorder-databasen. Med standardinställningen sparas 10 dagars historik.

## History stats

End: `{{ now() }}`. Lämna Start tomt.

| Name | Entity | State | Type | Duration |
|:--|:--|:--|:--|:--|
| Cirkulationspump drifttid 24h | `binary_sensor.fjallenspa_circulating_pump` | `on` | Ratio | 1 dag |
| Cirkulationspump drifttid 96h | `binary_sensor.fjallenspa_circulating_pump` | `on` | Ratio | 4 dagar |
| Cirkulationspump starter 24h | `binary_sensor.fjallenspa_circulating_pump` | `on` | Count | 1 dag |
| Cirkulationspump starter 96h | `binary_sensor.fjallenspa_circulating_pump` | `on` | Count | 4 dagar |
| Pump 1 drifttid 24h | `fan.fjallenspa_pump_1` | `on` | Time | 1 dag |
| Pump 1 drifttid 96h | `fan.fjallenspa_pump_1` | `on` | Time | 4 dagar |
| Pump 2 drifttid 24h | `fan.fjallenspa_pump_2` | `on` | Time | 1 dag |
| Pump 2 drifttid 96h | `fan.fjallenspa_pump_2` | `on` | Time | 4 dagar |
| Silent Stream drifttid 24h | `sensor.fjallenspa_blower_state` | `ON` | Time | 1 dag |
| Silent Stream drifttid 96h | `sensor.fjallenspa_blower_state` | `ON` | Time | 4 dagar |

Tillstånd som inte finns i listan skriver du in själv i rutan **Search | Add custom item**. Versalerna måste stämma: `ON` räknas, `On` gör det inte.

Pump 1 och 2 mäts på fläktentiteterna, alltså den tid pumpen har varit begärd. Det stämmer med den verkliga tiden så länge badet inte stänger av pumpen själv.

## Toggle

| Name | Entity ID | Ikon |
|:--|:--|:--|
| Spa service mode | `input_boolean.spa_service_mode` | `mdi:wrench` |
| Temperaturstyrning | `input_boolean.temperaturstyrning` | `mdi:thermostat-auto` |
| Night Boost | `input_boolean.night_boost` | `mdi:weather-night` |

## Number

Display mode: Slider. En ny hjälpare startar på sitt lägsta värde, så ställ in värdena innan du slår på funktionen.

| Name | Entity ID | Min | Max | Steg | Enhet | Ikon |
|:--|:--|--:|--:|--:|:--|:--|
| Temperaturstyrning körningar | `input_number.temperaturstyrning_korningar` | 1 | 10 | 1 | | `mdi:repeat` |
| Temperaturstyrning körtid | `input_number.temperaturstyrning_kortid` | 1 | 5 | 1 | `min` | `mdi:timer-outline` |
| Temperaturstyrning gräns | `input_number.temperaturstyrning_grans` | −30 | 0 | 1 | `°C` | `mdi:thermometer-chevron-down` |
| Night Boost Temp | `input_number.night_boost_temp` | 20 | 40 | 0,5 | `°C` | `mdi:temperature-celsius` |
| Night Boost tidigare börvärde | `input_number.night_boost_tidigare_borvarde` | 0 | 40 | 0,5 | `°C` | `mdi:history` |

**Night Boost tidigare börvärde** sätts av automationen och ska inte ändras för hand. Den har Display mode Input field och syns inte på dashboarden. 0 betyder att ingen boost pågår.

## Date and/or time

| Name | Entity ID | Typ | Ikon |
|:--|:--|:--|:--|
| Temperaturstyrning starttid | `input_datetime.temperaturstyrning_starttid` | Time | `mdi:clock-start` |
| Night Boost Time | `input_datetime.night_boost_time` | Time | `mdi:clock-time-eight` |
| Filter senast sköljt | `input_datetime.filter_senast_skoljt` | Date | `mdi:air-filter` |
| Filter senast rengjort | `input_datetime.filter_senast_rengjort` | Date | `mdi:air-filter` |
| Vatten senast bytt | `input_datetime.vatten_senast_bytt` | Date | `mdi:water-check` |

## Text

| Name | Entity ID | Ikon |
|:--|:--|:--|
| Spa värmarlarm senast | `input_text.spa_varmarlarm_senast` | `mdi:bell-badge-outline` |
| Night Boost senast | `input_text.night_boost_senast` | `mdi:clipboard-check-outline` |

**Spa värmarlarm senast** minns det senaste larmet från [`spa_varmarstatus.yaml`](../automationer/spa_varmarstatus.yaml), så att samma fel inte larmar igen efter kontaktavbrott eller omstart.

**Night Boost senast** fylls i av [`night_boost.yaml`](../automationer/night_boost.yaml) och visar hur den senaste boosten slutade. Max length 100.
