// Wandgehäuse für die ESP32-Funk-Heizungssteuerung – Endaufbau, verlötet
//
// Querformat: links die belüftete Sensorkammer, rechts daneben – getrennt
// durch eine Doppelwand mit Luftspalt – die Hauptkammer. Darin hinten der
// ESP32, davor Spiralantenne, OLED und CC1101 nebeneinander.
//
// Zwei Teile: die Haube (Front, Seiten, Trennwand) und die Wandplatte, die
// von hinten in die Haube gesteckt wird.
//
// Koordinaten: x = Breite (links 0), y = Höhe (unten 0), z = Tiefe (Wand 0).
// Alle Maße in mm. Modulmaße sind Richtwerte – nach dem Nachmessen anpassen.
//
// Export:  openscad -D 'teil="haube"' -o stl/haube.stl gehaeuse.scad
//          openscad -D 'teil="wandplatte"' -o stl/wandplatte.stl gehaeuse.scad
//          openscad -D 'teil="tischfuss"' -o stl/tischfuss.stl gehaeuse.scad
//
// Wand oder Tisch: Die Haube ist dieselbe, hinten kommt entweder die
// Wandplatte oder der Tischfuß hinein.

/* [Ausgabe] */
teil = "vorschau"; // [vorschau, geschlossen, explosion, tisch, haube, wandplatte, tischfuss]

/* [Gehäuse] */
H = 32;            // Höhe
D = 18;            // Tiefe inkl. Wandplatte
wand = 1.6;        // Wandstärke der Haube
platte = 2.0;      // Stärke der Wandplatte
spiel = 0.25;      // Passungsspiel Wandplatte ↔ Haube
r = 4;             // Eckenradius in der Frontansicht
fase = 1.0;        // Abrundung der Frontkante

/* [Kammern] */
sensor_b = 14;     // lichte Breite der Sensorkammer
rippe = 1.2;       // Stärke jeder Trennwand
spalt = 2.0;       // Luftspalt zwischen den Trennwänden
haupt_luft = 1.5;  // Luft in der Hauptkammer neben dem ESP32

/* [ESP32-DevKit (38 Pins)] */
esp = [55, 28];      // liegt quer, USB-Buchse links, WROOM-Modul rechts
esp_pcb = 1.6;
esp_bauteile = 3.4;  // WROOM-Modul, USB-Buchse
esp_luft = 3.0;      // gekürzte Stiftleisten und Lötstellen hinter der Platine

/* [OLED 0,96″ 128×64] */
oled = [27.3, 27.8];
oled_glas = 2.4;           // Glas über der Platine, legt die Pfostenlänge fest
oled_loecher = [23.3, 23.8];
oled_loch_d = 2.0;
oled_aktiv = [21.74, 10.86];
oled_aktiv_oben = 12.5;    // Mitte der aktiven Fläche ab Oberkante Modul

/* [CC1101 und Antenne] */
cc = [17, 20];
cc_dicke = 2.2;
antenne_d = 5.5;
antenne_l = 13;            // steht senkrecht neben dem OLED

/* [BME280] */
bme = [10.5, 13];          // hochkant
bme_abstand = 7;           // Abstand Platine ↔ Wandplatte

/* [Tischfuß] */
tisch_winkel = 20;   // Neigung nach hinten
tisch_hub = 8;       // Abstand Unterkante Gehäuse ↔ Tisch (Zuluft, Kabel)
tisch_hinten = 22;   // Fußtiefe hinter dem Gehäuse
fuss_dicke = 2.5;    // Stärke der Bodenplatte

/* [Kabel] */
kabel_b = 4.5;             // Breite des Kabelaustritts unten

$fn = 40;

// ---------------------------------------------------------------------------
// Abgeleitete Maße

trenn_x0 = wand + sensor_b;                    // linke Trennwand
haupt_x0 = trenn_x0 + 2 * rippe + spalt;       // Beginn der Hauptkammer
W = haupt_x0 + esp[0] + 2 * haupt_luft + wand; // Gesamtbreite
front_z = D - wand;                            // Innenseite der Front
esp_z0 = platte + esp_luft;                    // Rückseite ESP32-Platine
ebene2_z0 = esp_z0 + esp_pcb + esp_bauteile + 0.5;  // vordere Bauteilebene
esp_x0 = haupt_x0 + haupt_luft;
antenne_x = haupt_x0 + 0.6;                    // linke Kante der Antenne
oled_x0 = antenne_x + antenne_d + 0.6;
oled_mitte = [oled_x0 + oled[0] / 2, H / 2];
oled_y1 = oled_mitte[1] + oled[1] / 2;
fenster_mitte = [oled_mitte[0], oled_y1 - oled_aktiv_oben];
cc_x0 = oled_x0 + oled[0] + 0.6;
kabel_x = esp_x0 + 4;                          // 5V und GND liegen am USB-Ende

echo(str("Außenmaße: ", W, " × ", H, " × ", D, " mm"));

assert(ebene2_z0 + max(oled_glas + 2.0, cc_dicke) <= front_z,
       "Tiefe D reicht nicht für die vordere Bauteilebene");
assert(max(esp[1], oled[1], cc[1], antenne_l) <= H - 2 * wand - 0.6,
       "Höhe H reicht nicht für die Bauteile");
assert(cc_x0 + cc[0] <= W - wand - 0.5, "Hauptkammer zu schmal für die vordere Ebene");
assert(bme[0] <= sensor_b - 2, "Sensorkammer zu schmal für den BME280");

// ---------------------------------------------------------------------------
// Hilfsformen

module rr(w, h, rad) {
  translate([rad, rad]) offset(r = rad) square([w - 2 * rad, h - 2 * rad]);
}

module aussen() {
  hull() {
    linear_extrude(D - fase) rr(W, H, r);
    translate([fase, fase, D - fase]) linear_extrude(fase) rr(W - 2 * fase, H - 2 * fase, r - fase);
  }
}

// Schlitz entlang z durch Decke oder Boden
module schlitz_z(x, y, breite = 1.6) {
  translate([x - breite / 2, y, 4]) cube([breite, wand + 2, D - 8]);
}

// ---------------------------------------------------------------------------
// Haube

module haube() {
  difference() {
    union() {
      difference() {
        aussen();
        translate([wand, wand, -1]) linear_extrude(front_z + 1) rr(W - 2 * wand, H - 2 * wand, r - wand);
      }
      // Doppelwand zwischen Sensor- und Hauptkammer
      for (x = [trenn_x0, trenn_x0 + rippe + spalt])
        translate([x, wand, platte + spiel]) cube([rippe, H - 2 * wand, front_z - platte - spiel]);
      // OLED-Pfosten mit Zapfen
      for (dx = [-1, 1], dy = [-1, 1])
        translate([oled_mitte[0] + dx * oled_loecher[0] / 2, oled_mitte[1] + dy * oled_loecher[1] / 2, 0]) {
          translate([0, 0, front_z - oled_glas]) cylinder(d = 3.6, h = oled_glas);
          translate([0, 0, front_z - oled_glas - 1.4]) cylinder(d = oled_loch_d - 0.3, h = 1.4);
        }
      // Eckwinkel für den CC1101
      for (sx = [0, 1], sy = [0, 1])
        translate([cc_x0 + (sx ? cc[0] : 0), H / 2 + (sy ? 1 : -1) * cc[1] / 2, front_z - cc_dicke - 0.2])
          mirror([sx ? 0 : 1, 0, 0]) mirror([0, sy ? 0 : 1, 0])
            difference() {
              translate([-2, -2, 0]) cube([3.2, 3.2, cc_dicke + 0.2]);
              translate([-2.2, -2.2, -1]) cube([2.2, 2.2, cc_dicke + 3]);
            }
    }
    // OLED-Fenster mit Fase nach außen
    hull() {
      translate([fenster_mitte[0] - oled_aktiv[0] / 2 - 0.8, fenster_mitte[1] - oled_aktiv[1] / 2 - 0.8, front_z - 0.01])
        cube([oled_aktiv[0] + 1.6, oled_aktiv[1] + 1.6, 0.01]);
      translate([fenster_mitte[0] - oled_aktiv[0] / 2 - 2, fenster_mitte[1] - oled_aktiv[1] / 2 - 2, D])
        cube([oled_aktiv[0] + 4, oled_aktiv[1] + 4, 0.01]);
    }
    // Hauptkammer: Zuluft unten, Abluft oben (über dem warmen WROOM-Modul)
    for (x = [haupt_x0 + 30 : 4 : W - wand - 4]) {
      schlitz_z(x, -1);
      schlitz_z(x, H - wand - 1);
    }
    // Sensorkammer: Zuluft unten, Abluft links und vorn
    for (x = [wand + 3 : 3.5 : trenn_x0 - 2]) schlitz_z(x, -1);
    for (y = [7 : 3.5 : H - 7]) translate([-1, y, 5]) cube([wand + 2, 1.6, D - 9]);
    for (x = [wand + 3.5 : 3 : trenn_x0 - 3]) translate([x, 6, front_z - 1]) cube([1.4, H - 12, wand + 2]);
    // Durchführung der Sensorleitungen durch beide Trennwände (mit Heißkleber abdichten)
    translate([trenn_x0 - 1, H / 2 - 2.5, platte + spiel - 0.01]) cube([2 * rippe + spalt + 2, 5, 2.5]);
    // Kabelaustritt unten am USB-Ende des ESP32, zur Wand hin offen
    translate([kabel_x - kabel_b / 2, -1, -1]) cube([kabel_b, wand + 2, platte + 4.5]);
    // Rastnuten für die Wandplatte (oben und unten)
    for (y = [wand - 0.7, H - wand - 0.01], x = [W * 0.45, W * 0.8])
      translate([x - 3.5, y, 0.4]) cube([7, 0.71, platte - 0.2]);
  }
}

// ---------------------------------------------------------------------------
// Wandplatte

module senkloch(x, y) {
  translate([x, y, -1]) cylinder(d = 3.4, h = platte + 2);
  translate([x, y, platte - 1.7]) cylinder(d1 = 3.4, d2 = 6.8, h = 1.71);
}

module wandplatte(loecher = true) {
  pw = W - 2 * wand - 2 * spiel;
  ph = H - 2 * wand - 2 * spiel;
  schraube = [esp_x0 + esp[0] / 2, H / 2];
  difference() {
    union() {
      translate([wand + spiel, wand + spiel, 0]) linear_extrude(platte) rr(pw, ph, r - wand - spiel);
      // Auflagen für den ESP32 (Mitte der Platine, wo keine Stiftleisten sind)
      for (x = [esp_x0 + 8, esp_x0 + esp[0] - 18])
        translate([x, H / 2 - 4, platte - 0.01]) cube([10, 8, esp_luft + 0.01]);
      // Halter für den BME280
      translate([wand + sensor_b / 2 - 1.5, H / 2 - 1.5, platte - 0.01]) cube([3, 3, bme_abstand]);
      // Rastnasen
      for (y = [wand + spiel - 0.5, H - wand - spiel], x = [W * 0.45, W * 0.8])
        translate([x - 3, y, 0.5]) cube([6, 0.5, platte - 0.5]);
    }
    if (loecher) {
      senkloch(schraube[0], schraube[1]);
      senkloch(wand + sensor_b / 2, wand + 4.2);
    }
  }
}

// ---------------------------------------------------------------------------
// Tischfuß: ersetzt die Wandplatte. Koordinaten hier: y = oben, Tisch bei y = 0.

// legt das Gehäuse geneigt auf den Fuß
module tisch_lage() {
  translate([0, tisch_hub, 0]) rotate([-tisch_winkel, 0, 0]) children();
}

module tischfuss() {
  vorn = D * cos(tisch_winkel) + 3;
  difference() {
    union() {
      tisch_lage() wandplatte(loecher = false);
      // Bodenplatte unter dem ganzen Gerät
      translate([3, 0, -tisch_hinten]) cube([W - 6, fuss_dicke, tisch_hinten + vorn]);
      // Stütze hinten: verbindet Rückseite der Platte mit der Bodenplatte
      hull() {
        translate([8, 0, -tisch_hinten]) cube([W - 16, fuss_dicke, tisch_hinten - 6]);
        tisch_lage() translate([8, 2, -4]) cube([W - 16, 20, 4]);
      }
    }
    // Kabeltunnel nach hinten
    translate([kabel_x - 3, fuss_dicke - 0.01, -tisch_hinten - 1]) cube([6, 5, tisch_hinten + 3]);
  }
}

// ---------------------------------------------------------------------------
// Bauteile als Platzhalter (nur Vorschau)

module bauteile() {
  // ESP32, WROOM-Modul am rechten Ende
  color("#1D2329") translate([esp_x0, (H - esp[1]) / 2, esp_z0]) cube([esp[0], esp[1], esp_pcb]);
  color("#B7BDC4") translate([esp_x0 + esp[0] - 25.5, (H - 18) / 2, esp_z0 + esp_pcb]) cube([25.5, 18, 3.1]);
  // OLED
  color("#1E3A5F") translate([oled_x0, oled_mitte[1] - oled[1] / 2, front_z - oled_glas - 1.2]) cube([oled[0], oled[1], 1.2]);
  color("#05080B") translate([oled_x0 + 0.35, oled_y1 - 4.5 - 19, front_z - oled_glas]) cube([26.6, 19, oled_glas - 0.05]);
  // Spiralantenne, senkrecht links neben dem OLED
  color("#C98A3A") translate([antenne_x + antenne_d / 2, (H - antenne_l) / 2, front_z - antenne_d / 2 - 0.5])
    rotate([-90, 0, 0]) cylinder(d = antenne_d, h = antenne_l);
  // CC1101
  color("#1F5E4B") translate([cc_x0, (H - cc[1]) / 2, front_z - cc_dicke - 0.2]) cube([cc[0], cc[1], cc_dicke]);
  // BME280, hochkant in der Sensorkammer
  color("#3B2F7A") translate([wand + (sensor_b - bme[0]) / 2, (H - bme[1]) / 2, platte + bme_abstand]) cube([bme[0], bme[1], 1.6]);
}

// ---------------------------------------------------------------------------

if (teil == "haube") {
  // Druckorientierung: Front nach unten
  translate([0, H, D]) rotate([180, 0, 0]) haube();
} else if (teil == "wandplatte") {
  wandplatte();
} else if (teil == "tischfuss") {
  // Druckorientierung: Bodenplatte unten
  rotate([90, 0, 0]) tischfuss();
} else if (teil == "tisch") {
  // gedreht, damit z wie in der OpenSCAD-Ansicht nach oben zeigt
  rotate([90, 0, 0]) {
    color("#D8D3CA") tischfuss();
    tisch_lage() {
      color("#05080B") translate([fenster_mitte[0] - 13, fenster_mitte[1] - 7, front_z - 0.6]) cube([26, 14, 0.5]);
      color("#EEEBE5") haube();
    }
  }
} else if (teil == "geschlossen") {
  color("#D8D3CA") wandplatte();
  color("#05080B") translate([fenster_mitte[0] - 13, fenster_mitte[1] - 7, front_z - 0.6]) cube([26, 14, 0.5]);
  color("#EEEBE5") haube();
} else if (teil == "explosion") {
  color("#D8D3CA") wandplatte();
  translate([0, 0, 18]) bauteile();
  translate([0, 0, 42]) color("#EEEBE5", 0.9) haube();
} else {
  color("#D8D3CA") wandplatte();
  bauteile();
  color("#EEEBE5", 0.35) haube();
}
