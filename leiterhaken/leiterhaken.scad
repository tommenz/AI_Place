// ============================================================
// Leiterhaken - Aufsatz fuer 28-mm-Holzstab
//  * Haken fuer Sprossen Ø 39 mm (Sprossenachse = Y)
//  * Offene Hakenschiene zum Heben eines Kleiderbuegels
// Alle Masse in mm. Parameter anpassen und STL neu rendern.
// ============================================================

/* Parameter */
stab_d        = 28.0;   // Durchmesser Holzstab
spiel         = 0.6;    // Spiel der Aufnahmebohrung
huelsen_aussen= 35.0;
huelsen_laenge= 76.0;
arm_breite    = 42.0;   // Breite in Sprossenrichtung (Y)
arm_dicke     = 12.0;
arm_unten     = 64.0;   // Unterseite Arm (Z)
arm_x_ende    = 97.0;
rippe_x       = 45.0;   // Rippe Uebergang Huelse->Arm
rippe_z       = 52.0;
bohrung_d     = 48.0;   // Hakenbohrung (Sprosse Ø 39 + Spiel)
wand          = 12.0;   // Hakenwandstaerke (radial)
haken_cx      = 85.0;   // Hakenzentrum X
haken_cz      = 38.0;   // Hakenzentrum Z
muendung_hf   = 75.0;   // halber Oeffnungswinkel (Grad)
schraube_d    = 5.0;    // Durchlass 4,5-mm-Holzschraube / M4
schraube_z    = [15, 55];
schiene_x     = [22, 50];   // Buegelschiene: x-Bereich
schiene_b     = 10.0;       // Breite (Y)
schiene_t     = 8.0;        // Tiefe ab Arm-Oberkante

$fn = 96;

ri = bohrung_d / 2;
ro = bohrung_d / 2 + wand;

// Bogenpunktliste
function arc(r, a0, a1, n = 64) =
  [for (i = [0 : n])
    [haken_cx + r * cos(a0 + (a1 - a0) * i / n),
     haken_cz + r * sin(a0 + (a1 - a0) * i / n)]];

// C-Form des Hakens (Muendung zeigt nach +X)
module hakenprofil() {
  linear_extrude(height = arm_breite)
    polygon(concat(arc(ro, muendung_hf, 360 - muendung_hf),
                   arc(ri, 360 - muendung_hf, muendung_hf)));
}

module haken() {
  rotate([90, 0, 0]) hakenprofil();   // Extrusion entlang Y
}

difference() {
  union() {
    // Huelse (Stabaufnahme)
    cylinder(h = huelsen_laenge, d = huelsen_aussen);
    // Arm
    translate([-10, -arm_breite / 2, arm_unten])
      cube([arm_x_ende + 10, arm_breite, arm_dicke]);
    // Rippe (Uebergang Huelse -> Arm)
    translate([0, -arm_breite / 2, 0])
      rotate([90, 0, 0])
        linear_extrude(height = arm_breite)
          polygon([[0, rippe_z], [rippe_x, arm_unten], [0, arm_unten]]);
    // Haken
    translate([0, arm_breite / 2, 0]) haken();
  }
  // Stab-Aufnahme
  translate([0, 0, -1])
    cylinder(h = huelsen_laenge + 2, d = stab_d + spiel);
  // Schrauben quer durch Huelse und Stab
  for (z = schraube_z)
    translate([-19, 0, z]) rotate([0, 90, 0]) cylinder(h = 38, d = schraube_d);
  // Offene Hakenschiene fuer Kleiderbuegel
  translate([schiene_x[0], -arm_breite / 2 - 1, arm_unten + arm_dicke - schiene_t])
    cube([schiene_x[1] - schiene_x[0], arm_breite + 2, schiene_t + 1]);
}
