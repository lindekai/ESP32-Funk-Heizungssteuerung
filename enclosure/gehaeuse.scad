// Wandgehäuse für die ESP32-Funk-Heizungssteuerung – Endaufbau, verlötet
//
// Zwei Teile: die Haube (Front, Seiten, Trennwand) und die Wandplatte, die
// von hinten in die Haube gesteckt wird. Oben die Hauptkammer mit ESP32,
// OLED und CC1101, unten die belüftete Sensorkammer, thermisch getrennt durch
// eine Doppelwand mit Luftspalt.
//
// Koordinaten: x = Breite, y = Höhe (unten 0), z = Tiefe (Wand 0, Front D).
// Alle Maße in mm. Modulmaße sind Richtwerte – nach dem Nachmessen anpassen.
//
// Export:  openscad -D 'teil="haube"' -o haube.stl gehaeuse.scad
//          openscad -D 'teil="wandplatte"' -o wandplatte.stl gehaeuse.scad

/* [Ausgabe] */
teil = "vorschau"; // [vorschau, geschlossen, explosion, haube, wandplatte]

/* [Gehäuse] */
W = 34;            // Breite
H = 80;            // Höhe
D = 18;            // Tiefe inkl. Wandplatte
wand = 1.6;        // Wandstärke der Haube
platte = 2.0;      // Stärke der Wandplatte
spiel = 0.25;      // Passungsspiel Wandplatte ↔ Haube
r = 4;             // Eckenradius in der Frontansicht
fase = 1.0;        // Abrundung der Frontkante

/* [Kammern] */
sensor_h = 15.4;   // lichte Höhe der Sensorkammer
rippe = 1.2;       // Stärke jeder Trennwand
spalt = 2.0;       // Luftspalt zwischen den Trennwänden

/* [ESP32-DevKit (38 Pins)] */
esp = [28, 55];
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
antenne_l = 13;

/* [BME280] */
bme = [13, 10.5];
bme_abstand = 7;     // Abstand Platine ↔ Wandplatte

/* [Kabel] */
kanal = 6;           // Breite des Kabelkanals in der Sensorkammer
kanal_t = 5.5;       // Tiefe des Kanals ab Wandplatte

$fn = 40;

// ---------------------------------------------------------------------------
// Abgeleitete Maße

trenn_y0 = wand + sensor_h;                    // Unterkante untere Trennwand
haupt_y0 = trenn_y0 + 2 * rippe + spalt;       // Boden der Hauptkammer
haupt_y1 = H - wand;                           // Decke der Hauptkammer
front_z = D - wand;                            // Innenseite der Front
esp_z0 = platte + esp_luft;                    // Rückseite ESP32-Platine
ebene2_z0 = esp_z0 + esp_pcb + esp_bauteile + 0.5;  // vordere Bauteilebene
oled_y1 = haupt_y1 - 0.4;                      // Oberkante OLED-Modul
oled_mitte = [W / 2, oled_y1 - oled[1] / 2];
fenster_mitte = [W / 2, oled_y1 - oled_aktiv_oben];
cc_y1 = oled_y1 - oled[1] - 0.6;
esp_y0 = haupt_y0 + 0.8;
kanal_x0 = W - wand - kanal;

assert(ebene2_z0 + max(oled_glas + 2.0, cc_dicke) <= front_z,
       "Tiefe D reicht nicht für die vordere Bauteilebene");
assert(esp_y0 + esp[1] <= haupt_y1, "Hauptkammer zu niedrig für den ESP32");
assert(cc_y1 - cc[1] - antenne_d >= haupt_y0, "Kein Platz für CC1101 und Antenne");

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

// Schlitz entlang z durch eine waagerechte Wand (Decke oder Boden)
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
      for (y = [trenn_y0, trenn_y0 + rippe + spalt])
        translate([wand, y, platte + spiel]) cube([W - 2 * wand, rippe, front_z - platte - spiel]);
      // Kabelkanal in der Sensorkammer (zur Kammer hin geschlossen)
      translate([kanal_x0 - rippe, wand, platte + spiel]) cube([rippe, sensor_h, kanal_t - spiel]);
      translate([kanal_x0 - rippe, wand, platte + kanal_t]) cube([kanal + rippe, sensor_h, rippe]);
      // OLED-Pfosten mit Zapfen
      for (dx = [-1, 1], dy = [-1, 1])
        translate([oled_mitte[0] + dx * oled_loecher[0] / 2, oled_mitte[1] + dy * oled_loecher[1] / 2, 0]) {
          translate([0, 0, front_z - oled_glas]) cylinder(d = 3.6, h = oled_glas);
          translate([0, 0, front_z - oled_glas - 1.4]) cylinder(d = oled_loch_d - 0.3, h = 1.4);
        }
      // Eckwinkel für den CC1101
      for (sx = [0, 1], sy = [0, 1])
        translate([W / 2 + (sx ? 1 : -1) * cc[0] / 2, cc_y1 - (sy ? cc[1] : 0), front_z - cc_dicke - 0.2])
          mirror([sx ? 0 : 1, 0, 0]) mirror([0, sy ? 1 : 0, 0])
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
    // Abluft oben (Hauptkammer)
    for (i = [-2:2]) schlitz_z(W / 2 + i * 4.5, H - wand - 1);
    // Zuluft seitlich unten in der Hauptkammer
    for (x = [-1, W - wand - 1], y = [haupt_y0 + 3, haupt_y0 + 6.5])
      translate([x, y, 5]) cube([wand + 2, 1.6, D - 9]);
    // Sensorkammer: Zuluft unten, Abluft vorn und links
    for (x = [6 : 4 : kanal_x0 - 4]) schlitz_z(x, -1);
    for (i = [0:3]) translate([5, wand + 3 + i * 3, front_z - 1]) cube([kanal_x0 - 7, 1.4, wand + 2]);
    for (y = [wand + 4, wand + 8.5]) translate([-1, y, 5]) cube([wand + 2, 1.6, D - 9]);
    // Durchführung der Sensorleitungen durch beide Trennwände (mit Heißkleber abdichten)
    translate([6, trenn_y0 - 1, platte + spiel - 0.01]) cube([5, 2 * rippe + spalt + 2, 2.5]);
    // Kabelkanal durch die Trennwände und Austritt unten
    translate([kanal_x0, trenn_y0 - 1, platte - 0.01]) cube([kanal, 2 * rippe + spalt + 2, kanal_t]);
    translate([kanal_x0 + 0.6, -1, -1]) cube([kanal - 1.2, wand + 2, platte + kanal_t]);
    // Rastnuten für die Wandplatte
    for (x = [wand - 0.7, W - wand - 0.01], y = [H / 2 - 20, H / 2 + 14])
      translate([x, y - 0.5, 0.4]) cube([0.71, 7, platte - 0.2]);
  }
}

// ---------------------------------------------------------------------------
// Wandplatte

module senkloch(x, y) {
  translate([x, y, -1]) cylinder(d = 3.4, h = platte + 2);
  translate([x, y, platte - 1.7]) cylinder(d1 = 3.4, d2 = 6.8, h = 1.71);
}

module wandplatte() {
  pw = W - 2 * wand - 2 * spiel;
  ph = H - 2 * wand - 2 * spiel;
  difference() {
    union() {
      translate([wand + spiel, wand + spiel, 0]) linear_extrude(platte) rr(pw, ph, r - wand - spiel);
      // Auflage für den ESP32 (mittig, wo keine Stiftleisten sind)
      translate([W / 2 - 4, esp_y0 + 6, platte - 0.01]) cube([8, esp[1] - 12, esp_luft + 0.01]);
      // Halter für den BME280
      translate([wand + 4, wand + 5, platte - 0.01]) cube([3, 3, bme_abstand]);
      // Rastnasen
      for (x = [wand + spiel - 0.5, W - wand - spiel], y = [H / 2 - 20, H / 2 + 14])
        translate([x, y, 0.5]) cube([0.5, 6, platte - 0.5]);
    }
    senkloch(W / 2, esp_y0 + 3);
    senkloch(W / 2, haupt_y1 - 4);
  }
}

// ---------------------------------------------------------------------------
// Bauteile als Platzhalter (nur Vorschau)

module bauteile() {
  // ESP32
  color("#1D2329") translate([(W - esp[0]) / 2, esp_y0, esp_z0]) cube([esp[0], esp[1], esp_pcb]);
  color("#B7BDC4") translate([(W - 18) / 2, esp_y0 + esp[1] - 25.5, esp_z0 + esp_pcb]) cube([18, 25.5, 3.1]);
  // OLED
  color("#1E3A5F") translate([oled_mitte[0] - oled[0] / 2, oled_mitte[1] - oled[1] / 2, front_z - oled_glas - 1.2])
    cube([oled[0], oled[1], 1.2]);
  color("#05080B") translate([oled_mitte[0] - 13.3, oled_y1 - 4.5 - 19, front_z - oled_glas])
    cube([26.6, 19, oled_glas - 0.05]);
  // CC1101
  color("#1F5E4B") translate([W / 2 - cc[0] / 2, cc_y1 - cc[1], front_z - cc_dicke - 0.2]) cube([cc[0], cc[1], cc_dicke]);
  // Spiralantenne, quer unter dem CC1101
  color("#C98A3A") translate([W / 2 - antenne_l / 2, cc_y1 - cc[1] - antenne_d / 2 - 0.3, front_z - antenne_d / 2 - 0.5])
    rotate([0, 90, 0]) cylinder(d = antenne_d, h = antenne_l);
  // BME280
  color("#3B2F7A") translate([wand + 3, wand + 3, platte + bme_abstand]) cube([bme[0], bme[1], 1.6]);
}

// ---------------------------------------------------------------------------

if (teil == "haube") {
  // Druckorientierung: Front nach unten
  translate([0, H, D]) rotate([180, 0, 0]) haube();
} else if (teil == "wandplatte") {
  wandplatte();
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
