# Gehäuse

Wandgehäuse für den **verlöteten Endaufbau** – erst bauen, wenn der Prototyp auf dem Breadboard läuft. Entwurf, Maße noch vorläufig.

<img alt="Gehäuse geschlossen" src="bilder/gehaeuse.png" width="420"> <img alt="Explosionsansicht" src="bilder/explosion.png" width="420">

**Außenmaße: 34 × 80 × 18 mm** (B × H × T), hochkant an der Wand, an der Stelle des alten VRT 240f.

## Idee

Auf dem Breadboard brauchen Dupont-Stecker und Kabelbögen viel Platz. Im Endaufbau werden die Module direkt verdrahtet. Dann rückt alles auf **zwei Ebenen** zusammen, und die Grundfläche des ESP32 bestimmt die Größe:

| Ebene | Inhalt |
| --- | --- |
| hinten | ESP32-DevKit auf einer Auflage, Stiftleisten auf ~3 mm gekürzt, Drähte direkt angelötet |
| vorn | OLED oben hinter dem Fenster, darunter der CC1101, darunter quer die Spiralantenne |
| unten, abgetrennt | BME280 in einer eigenen Sensorkammer |

<img alt="Innenansicht" src="bilder/innen.png" width="300">

## Thermische Trennung

Der ESP32 erwärmt sich im WLAN-Betrieb spürbar, der BME280 zusätzlich ein wenig selbst. Deshalb:

- **Sensorkammer unten**, abgetrennt durch eine **Doppelwand mit 2 mm Luftspalt**. Warme Luft steigt nach oben, also vom Sensor weg.
- **Zwei getrennte Luftwege:** Die Hauptkammer saugt seitlich unten an und gibt die Wärme oben ab. Die Sensorkammer saugt Raumluft von unten an und gibt sie vorn und links ab.
- Die vier Sensorleitungen gehen durch eine kleine Aussparung in der Doppelwand. Diese **mit Heißkleber abdichten**, sonst zieht warme Luft in die Sensorkammer.
- Ein kleiner Rest-Offset bleibt trotzdem. Er wird mit einem Offset in der Firmware korrigiert (kommt mit Phase 4).

## Stromversorgung

Die Micro-USB-Buchse des ESP32 ist im Gehäuse nicht zugänglich. Updates kommen später per WLAN (OTA). Die Versorgung läuft über ein dünnes USB-Kabel, dessen Adern direkt an **5V** und **GND** des DevKits gelötet werden. Das Kabel läuft in einem geschlossenen Kanal rechts durch die Sensorkammer und tritt unten aus.

## Teile

| Datei | Inhalt |
| --- | --- |
| [`gehaeuse.scad`](gehaeuse.scad) | parametrisches OpenSCAD-Modell, alle Maße oben im Abschnitt „Parameter“ |
| [`stl/haube.stl`](stl/haube.stl) | Haube, liegt zum Drucken mit der Front nach unten |
| [`stl/wandplatte.stl`](stl/wandplatte.stl) | Wandplatte mit zwei Senkbohrungen für 3-mm-Schrauben |

Neu erzeugen:

```bash
openscad -D 'teil="haube"' -o stl/haube.stl gehaeuse.scad
openscad -D 'teil="wandplatte"' -o stl/wandplatte.stl gehaeuse.scad
```

Weitere Ansichten: `teil="vorschau"` (Bauteile sichtbar), `"geschlossen"`, `"explosion"`.

**Druck:** PETG oder PLA, 0,2 mm Schicht, keine Stützen nötig (Haube mit der Front nach unten). Kein Metall und keine metallhaltigen Filamente, sie dämpfen 868 MHz.

## Vor dem Druck nachmessen

Die Modulmaße sind Richtwerte. Mit dem Messschieber prüfen und oben im Modell eintragen:

| Parameter | Richtwert | Was messen |
| --- | --- | --- |
| `esp` | 28 × 55 | Platine des DevKits |
| `oled`, `oled_loecher` | 27,3 × 27,8 / 23,3 × 23,8 | Platine und Abstand der Befestigungslöcher |
| `oled_aktiv_oben` | 12,5 | Oberkante Modul bis Mitte des leuchtenden Bereichs |
| `oled_glas` | 2,4 | Höhe des Glases über der Platine |
| `cc`, `cc_dicke` | 17 × 20, 2,2 | CC1101-Platine samt Bauteilen |
| `antenne_d`, `antenne_l` | 5,5 / 13 | Spiralantenne ohne geraden Draht |
| `bme` | 13 × 10,5 | BME280-Platine |

Die Asserts im Modell melden, wenn die Bauteile nicht mehr in das Gehäuse passen.

## Noch offen

- **Antenne:** Sie liegt 4 mm vor der Masse des ESP32. Das kann die Reichweite etwas mindern. Nach dem Einbau mit dem Sniffer prüfen, ob der RSSI deutlich schlechter ist als auf dem Breadboard.
- **Taster:** Bisher gibt es keinen, bedient wird über Apple Home. Ein kleiner Taster an der Unterseite (Display wecken) ließe sich ergänzen.
- **Noch kleiner:** Mit einem kleineren Board (z. B. XIAO ESP32-C3, 21 × 17,5 mm) wären etwa 34 × 60 mm drin. Das braucht aber einen anderen Mikrocontroller und eine angepasste Firmware.
