# Hardware-Aufbau

Schritt für Schritt vom Tütchen voller Module zum laufenden Sniffer – auf **einem** Breadboard.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="assets/breadboard-dark.svg">
  <img alt="Breadboard-Aufbau mit ESP32, CC1101, OLED und Temperatursensor" src="assets/breadboard-light.svg">
</picture>

## Stückliste

| Anzahl | Bauteil | Hinweis |
| --- | --- | --- |
| 1 | ESP32-DevKit (WROOM-32, 38 Pins) | Pinlage in der Grafik: DevKitC V4. Klone weichen ab, **Aufdruck auf der Platine gilt** |
| 1 | CC1101-Modul **868 MHz** mit Spiralantenne | wird ohne Stiftleiste geliefert, **Löten nötig** (siehe unten) |
| 1 | OLED 0,96″, 128×64, SSD1306, I²C | Pinfolge GND · VCC · SCL · SDA, Adresse 0x3C (auf der Platine oft „0x78“ = 8-Bit-Schreibweise) |
| 1 | Temperatursensor BME280, I²C | für Phase 4, kann jetzt schon mit auf den Bus (Adresse 0x76 oder 0x77, kein Konflikt mit dem OLED) |
| 1 | Breadboard, 830 Punkte | |
| ~20 | Dupont-Kabel (Stecker–Buchse und Stecker–Stecker) | |
| 1 | Stiftleiste, 8-polig, plus Lötkolben | für den CC1101; Lochabstand vorher prüfen |
| 1 | USB-Netzteil + Micro-USB-Kabel (Daten!) | reine Ladekabel können nicht flashen |

## Warum alle Pins auf einer Seite?

Das 38-Pin-DevKit ist so breit, dass auf einem Breadboard nur vor **einer** Stiftleiste eine Lochreihe frei bleibt. Vor der anderen ist kein Loch mehr erreichbar. Deshalb liegen alle Signale auf der Stiftleiste mit **3V3**. SPI und I²C lassen sich beim ESP32 frei auf GPIOs legen. Die Zuordnung ist so gewählt, dass die Reihenfolge am DevKit der Pinfolge am CC1101 entspricht und die Kabel parallel laufen. Boot-Strapping-Pins (0, 2, 5, 12, 15) bleiben frei.

## Schaltplan

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="assets/schaltplan-dark.svg">
  <img alt="Schaltplan" src="assets/schaltplan-light.svg">
</picture>

| Signal | ESP32 | CC1101 | OLED | Sensor |
| --- | --- | --- | --- | --- |
| 3,3 V | 3V3 | VCC | VCC | VCC / VIN |
| Masse | GND | GND | GND | GND |
| Empfangsdaten | G13 | GDO0 | | |
| Chip-Select | G14 | CSN | | |
| SPI-Takt | G27 | SCK | | |
| SPI MOSI | G26 | MOSI (SI) | | |
| SPI MISO | G25 | MISO (SO) | | |
| optional | G35 | GDO2 | | |
| I²C-Takt | G32 | | SCL | SCL |
| I²C-Daten | G33 | | SDA | SDA |

Alle Pins stehen in [`config.h`](../firmware/vrt240f_sniffer/config.h). Wer anders verdrahtet, ändert sie nur dort.

## CC1101 vorbereiten

Das verbreitete grüne „CC1101 868MHz Module“ kommt ohne Stiftleiste. Unten hat es 8 Signal-Lötaugen, oben 3 für die Antenne.

1. **Beschriftung lesen:** Die Pinnamen stehen meist auf der **Rückseite**. Üblich ist GND, VCC, GDO0, CSN, SCK, MOSI, MISO, GDO2. Das entspricht genau der Reihenfolge im Breadboard-Plan. Gilt aber nur, wenn es so aufgedruckt ist; sonst **nach Aufdruck** verdrahten, nicht nach Position.
2. **Lochabstand prüfen:** Eine 8-polige Stiftleiste daneben halten. Passen alle Stifte gleichzeitig, ist es 2,54 mm. Manche Varianten haben **2,0 mm**: dann eine 2,0-mm-Leiste nehmen oder kurze Litzen anlöten.
3. **Stiftleiste einlöten**, Stifte zur Rückseite. Auf dem Breadboard kommen dann Buchse–Stecker-Kabel darauf.
4. **Antenne einlöten:** den geraden Draht der Spiralfeder in das Loch **ANT** (meist das mittlere der drei, die äußeren sind GND). Die Feder steht senkrecht vom Modul weg und berührt nichts.

## Aufbau

1. **ESP32 einsetzen:** quer über die Mittelrinne, die **3V3-Stiftleiste in Reihe b**, die andere in Reihe j. Davor bleibt Reihe *a* frei. Das ist die Anschlussreihe, ein Loch pro Pin.
2. **Versorgung:** Von Reihe *a* am 3V3-Pin zur +Schiene und vom GND-Pin (zwischen 13 und 12) zur −Schiene.
3. **CC1101:** Mit Stecker–Buchse-Kabeln von Reihe *a* zum Modul, Reihenfolge laut Tabelle und Aufdruck. VCC und GND kommen von den Schienen. **VCC an 3,3 V, niemals an 5 V.** Ohne eingelötete Antenne ist die Reichweite minimal.
4. **I²C-Verteiler:** G32 (SCL) und G33 (SDA) haben nur je ein freies Loch. Von dort je ein Kabel zu einer freien Spalte rechts neben dem ESP32 führen. Jede Spalte (a–e) ist dann ein kleiner Verteiler, aus dem OLED und Sensor abgreifen.
5. **OLED und Sensor:** VCC/GND von den Schienen, SCL/SDA aus den Verteilerspalten. Die meisten Breakout-Boards haben die Pull-up-Widerstände schon drauf.
6. **Sichtprüfung:** Vor dem Einstecken des USB-Kabels jede Leitung einmal mit der Tabelle abgleichen. Vor allem VCC/GND prüfen und dass nichts am 5V-Pin hängt.

## Inbetriebnahme

Sketch [`vrt240f_sniffer.ino`](../firmware/vrt240f_sniffer/vrt240f_sniffer.ino) in der Arduino IDE öffnen, Board **ESP32 Dev Module** wählen, hochladen, seriellen Monitor mit **115200 Baud** öffnen. Details im [README](../README.md#schnellstart).

| Beobachtung | Bedeutung |
| --- | --- |
| Kein Port in der Arduino IDE | anderes Kabel probieren (Datenkabel); je nach Board einen Treiber für den USB-Chip (CP2102 oder CH340, Aufdruck neben der USB-Buchse) installieren |
| Upload: „Failed to connect“ | beim „Connecting…“ die BOOT-Taste gedrückt halten, Datenkabel statt Ladekabel nutzen |
| `FEHLER: CC1101 antwortet nicht` | SPI-Verdrahtung (G14/G27/G26/G25) oder Versorgung prüfen |
| OLED bleibt dunkel | SDA/SCL vertauscht oder falsche Adresse, mit einem I²C-Scanner prüfen |
| RSSI-Balken springt ständig voll | Bandbreite zu groß oder Störquelle in der Nähe, `bw 135` probieren |
| `Pufferüberläufe` steigen | sehr viel Rauschen an GDO0, Bandbreite verkleinern |
| Keine Rahmen beim Drehen am Thermostat | Frequenz variieren (`f 868.25` … `f 868.40`), Thermostat näher heranlegen |

## Gehäuse

Für den verlöteten Endaufbau nach dem Prototyp: Gehäuse im Querformat mit 80 × 32 × 18 mm, wahlweise mit Wandplatte oder Tischfuß, Sensorkammer links, thermisch vom ESP32 getrennt. Entwurf, OpenSCAD-Modell und STL-Dateien in [`enclosure/`](../enclosure/).
