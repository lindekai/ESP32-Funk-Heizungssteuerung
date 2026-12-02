# Gehäuse

Gehäuse für den **verlöteten Endaufbau**, wahlweise für Wand oder Tisch – erst bauen, wenn der Prototyp auf dem Breadboard läuft. Entwurf, Maße noch vorläufig.

<img alt="Gehäuse geschlossen" src="bilder/gehaeuse.png" width="420"> <img alt="Explosionsansicht" src="bilder/explosion.png" width="420">

**Außenmaße: 80 × 32 × 18 mm** (B × H × T), quer an der Wand, an der Stelle des alten VRT 240f. Als Tischgerät mit Fuß: etwa 80 × 44 × 42 mm.

## Idee

Auf dem Breadboard brauchen Dupont-Stecker und Kabelbögen viel Platz. Im Endaufbau werden die Module direkt verdrahtet. Dann rückt alles auf **zwei Ebenen** zusammen. Der ESP32 liegt quer, seine Breite von 28 mm bestimmt die Höhe des Gehäuses:

| Bereich | Inhalt |
| --- | --- |
| Hauptkammer, hinten | ESP32-DevKit quer auf zwei Auflagen, USB-Ende links, WROOM-Modul rechts. Stiftleisten auf ~3 mm gekürzt, Drähte direkt angelötet |
| Hauptkammer, vorn | von links: Spiralantenne (senkrecht), OLED hinter dem Fenster, CC1101 |
| Sensorkammer, links | BME280 hochkant, eigene Lüftungsschlitze |

<img alt="Innenansicht" src="bilder/innen.png" width="560">

Rechts neben dem CC1101 bleiben etwa 6 mm frei. Dort sitzt die WLAN-Antenne des WROOM-Moduls, die so nicht verdeckt wird.

## Thermische Trennung

Der ESP32 erwärmt sich im WLAN-Betrieb spürbar, der BME280 zusätzlich ein wenig selbst. Deshalb:

- **Sensorkammer links**, abgetrennt durch eine **Doppelwand mit 2 mm Luftspalt**. Das warme WROOM-Modul liegt am anderen Ende.
- **Zwei getrennte Luftwege:** Die Hauptkammer saugt unten an und gibt die Wärme oben direkt über dem WROOM-Modul ab. Die Sensorkammer saugt Raumluft von unten an und gibt sie links und vorn ab.
- Die vier Sensorleitungen gehen durch eine kleine Aussparung in der Doppelwand. Diese **mit Heißkleber abdichten**, sonst zieht warme Luft in die Sensorkammer.
- Ein kleiner Rest-Offset bleibt trotzdem. Er wird mit einem Offset in der Firmware korrigiert (kommt mit Phase 4).

## Wand oder Tisch

Die Haube ist für beide Varianten dieselbe. Hinten kommt entweder die **Wandplatte** oder der **Tischfuß** hinein, beide rasten gleich ein.

<img alt="Tischvariante" src="bilder/tisch.png" width="420"> <img alt="Tischvariante von der Seite" src="bilder/tisch-seite.png" width="380">

- **Neigung 20° nach hinten**, damit das Display von oben gut ablesbar ist (`tisch_winkel`).
- **8 mm Abstand zum Tisch** (`tisch_hub`): Die Zuluftschlitze unten bleiben frei, und das Kabel passt darunter durch.
- Das Kabel läuft durch einen **Tunnel in der Stütze** nach hinten heraus.
- Am Tisch misst der Sensor die Luft in Tischhöhe. Für die Regelung ist eine Position an der Innenwand in ~1,5 m Höhe besser; auf dem Tisch nicht neben Heizkörper, Fenster oder Sonne stellen.

## Stromversorgung

Die Micro-USB-Buchse des ESP32 ist im Gehäuse nicht zugänglich. Updates kommen später per WLAN (OTA). Die Versorgung läuft über ein dünnes USB-Kabel, dessen Adern direkt an **5V** und **GND** des DevKits gelötet werden (beide am USB-Ende). Das Kabel tritt unten links aus der Hauptkammer aus; die Aussparung ist zur Wand hin offen.

## Teile

| Datei | Inhalt |
| --- | --- |
| [`gehaeuse.scad`](gehaeuse.scad) | parametrisches OpenSCAD-Modell, alle Maße oben im Abschnitt „Parameter“ |
| [`stl/haube.stl`](stl/haube.stl) | Haube, liegt zum Drucken mit der Front nach unten |
| [`stl/wandplatte.stl`](stl/wandplatte.stl) | Wandplatte mit zwei Senkbohrungen für 3-mm-Schrauben |
| [`stl/tischfuss.stl`](stl/tischfuss.stl) | Tischfuß statt Wandplatte, liegt zum Drucken auf der Bodenplatte |

Neu erzeugen:

```bash
openscad -D 'teil="haube"' -o stl/haube.stl gehaeuse.scad
openscad -D 'teil="wandplatte"' -o stl/wandplatte.stl gehaeuse.scad
openscad -D 'teil="tischfuss"' -o stl/tischfuss.stl gehaeuse.scad
```

Weitere Ansichten: `teil="vorschau"` (Bauteile sichtbar), `"geschlossen"`, `"explosion"`, `"tisch"`. Die Breite ergibt sich aus den Modulmaßen; OpenSCAD gibt die Außenmaße beim Rendern aus.

**Druck:** PETG oder PLA, 0,2 mm Schicht. Haube mit der Front nach unten, keine Stützen nötig. Beim Tischfuß hängt die geneigte Platte 20° über, das geht ebenfalls ohne Stützen. Kein Metall und keine metallhaltigen Filamente, sie dämpfen 868 MHz.

## Vor dem Druck nachmessen

Die Modulmaße sind Richtwerte. Mit dem Messschieber prüfen und oben im Modell eintragen:

| Parameter | Richtwert | Was messen |
| --- | --- | --- |
| `esp` | 55 × 28 | Platine des DevKits |
| `oled`, `oled_loecher` | 27,3 × 27,8 / 23,3 × 23,8 | Platine und Abstand der Befestigungslöcher |
| `oled_aktiv_oben` | 12,5 | Oberkante Modul bis Mitte des leuchtenden Bereichs |
| `oled_glas` | 2,4 | Höhe des Glases über der Platine |
| `cc`, `cc_dicke` | 17 × 20, 2,2 | CC1101-Platine samt Bauteilen |
| `antenne_d`, `antenne_l` | 5,5 / 13 | Spiralantenne ohne geraden Draht |
| `bme` | 10,5 × 13 | BME280-Platine (hochkant) |

Die Asserts im Modell melden, wenn die Bauteile nicht mehr in das Gehäuse passen.

## Noch offen

- **Antenne:** Die Spiralantenne liegt 4 mm vor der Masse des ESP32. Das kann die Reichweite etwas mindern. Nach dem Einbau mit dem Sniffer prüfen, ob der RSSI deutlich schlechter ist als auf dem Breadboard.
- **Taster:** Bisher gibt es keinen, bedient wird über Apple Home. Ein kleiner Taster an der Unterseite (Display wecken) ließe sich ergänzen.
- **Noch kleiner:** Mit einem kleineren Board (z. B. XIAO ESP32-C3, 21 × 17,5 mm) wären etwa 60 × 32 mm drin. Das braucht aber einen anderen Mikrocontroller und eine angepasste Firmware.
