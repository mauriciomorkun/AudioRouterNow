# v4.1.1: Geraetetest-Checkliste

Stand: 2026-12-07
Gegenstand: Branch `fix/tahoe-ui-v4.1.1` ab Commit `f34ecd2` (Footer-Fix) inkl. CASE-004-B.
Quellen der Sollwerte: `02-plan-footer-layout.md`, Abschnitt (f); `05-audit-all-skills.md`,
Abschnitt 9; `06-plan-audit-fixes.md`, Verifikation; `09-audit-fixes-independent.md`, Abschnitt 7.

Der Push des Branches wartet auf diese Pruefung (siehe `10-offene-punkte.md`). Jede Zeile
bekommt ein Ergebnis (ok, nicht ok, nicht geprueft) und bei Bedarf eine Notiz. Negative
Ergebnisse mit Screenshot belegen.

---

## Rahmen

| Feld | Eintrag |
|---|---|
| Datum | |
| Pruefer | (Rolle, z.B. UI-Melder oder Entwickler) |
| Mac, macOS-Version | (Soll fuer UI: Tahoe 26.7.3 beim Melder, dazu der eigene Mac) |
| Build (Version, Build-Nr., Commit) | |
| Bildschirm, Skalierung | (Retina, Panel muss 638 px breit sein) |
| Systemschrift / Textgroesse | |
| Einstellung "Bildlaufleisten einblenden" | (Automatisch / Beim Scrollen / Immer) |

---

## Messmethode

1. Panel oeffnen, Screenshot nur des Panels mit Rand: Shift-Cmd-4, dann Leertaste, Fenster
   anklicken (oder Shift-Cmd-4 und Bereich mit etwas Abstand um das Panel aufziehen).
2. Screenshot in Vorschau oeffnen, Werkzeug "Auswahl", Pixelkoordinaten ablesen (Werkzeuge,
   Informationen einblenden) oder in einem Bildprogramm mit Pixel-Lineal messen.
3. Bezug wie im Screenshot des UI-Melders: linke Panelkante = 47 px. Bei anderem Bildausschnitt
   alle Werte relativ zur linken Panelkante umrechnen (Sollwert minus 47).
4. Retina 2x: 1 pt = 2 px. Panelbreite 320 pt = 638 px sichtbar (47 bis 685 px).

---

## A. Pixelmasse (Bug 1a, Bug 1b)

| Nr. | Element | Soll (Screenshot-Koordinaten) | Soll relativ zur Panelkante | Ist | Ergebnis |
|---|---|---|---|---|---|
| A1 | Panelbreite | 638 px | 638 px | | |
| A2 | Waveform | 47 bis 685 px, kein dunkler Streifen rechts | 0 bis 638 px | | |
| A3 | Titel "AudioRouterNow" | beginnt bei 75 px | 28 px | | |
| A4 | Device-Cards | 75 bis 657 px (je 28 px Rand) | 28 bis 610 px | | |
| A5 | Start/Stop-Knopf, Volume-Slider | 75 bis 657 px | 28 bis 610 px | | |
| A6 | Footer: Launch-Checkbox | beginnt bei 75 px | 28 px | | |
| A7 | Footer: Quit | endet bei 657 px | 610 px | | |
| A8 | Rand links gleich Rand rechts (Cards) | Differenz 0 px (Messtoleranz 2 px, Vorschlag, nicht aus den Audits) | | | |

---

## B. Zustaende

| Nr. | Fall | Erwartung | Ergebnis | Notiz |
|---|---|---|---|---|
| B1 | Idle mit 2 bis 5 Geraeten | Masse wie A, Titel und Icon hell lesbar | | |
| B2 | Aktiv (Routing laeuft), Accordion-Card aufgeklappt | Masse wie A, Volume-Slider symmetrisch | | |
| B3 | 45+ Zeilen (z.B. BlackHole 64ch plus Interface) | Liste scrollt, Panelhoehe gedeckelt, Start/Stop oben erreichbar | | |
| B4 | "Bildlaufleisten: Immer" (oder Maus angeschlossen) | klassischer Scroller sichtbar, Inhalt nicht verschoben, Cards nicht abgeschnitten | | |
| B5 | Tip Jar auf und zu (Support-Pille) | Pille gleich breit, Footer springt nicht | | |
| B6 | Groessere Systemschrift bzw. Bedienungshilfen Textgroesse | Footer zeigt eine Reihe, engere Reihe oder zwei Reihen, nie ueber den Rand | | |

---

## C. Bedienung und Bedienungshilfen

| Nr. | Pruefung | Erwartung | Ergebnis | Notiz |
|---|---|---|---|---|
| C1 | Hover-Bubbles ueber jedem Footer-Element | Bubble erscheint, ueber der Pille korrekt platziert, auch in der Zwei-Reihen-Variante | | |
| C2 | VoiceOver im Footer | Reihenfolge Launch at Login, Support, Lock, Exclusive, Bug, Quit; jedes Element genau einmal | | |
| C3 | VoiceOver auf der Support-Pille | genau eine Ansage ("Support the developer" bzw. "Hide support"), kein verstecktes Wort | | |
| C4 | Tab-Fokus durch das Panel | alle Bedienelemente erreichbar | | |

---

## D. Add-device-Menue (Audit-Fix A, Stand wie 4.1)

| Nr. | Pruefung | Erwartung | Ergebnis | Notiz |
|---|---|---|---|---|
| D1 | Zeile "Add device" (aktiv, mindestens ein Geraet) | Pfeil sichtbar, Text linksbuendig, gestrichelter Rahmen volle Breite | | |
| D2 | Menue mit hinzugefuegten Paaren | hinzugefuegte Paare mit Haken und ausgegraut | | |
| D3 | Alle Paare hinzugefuegt | nur Hinweis "All outputs are added." (deaktiviert) | | |

---

## E. Hoerprobe CASE-004-B (Audio)

| Nr. | Pruefung | Erwartung | Ergebnis | Notiz |
|---|---|---|---|---|
| E1 | Zwei Paare auf derselben Soundkarte (z.B. 1&2 und 5&6), Soundkarte ist Systemausgabe, Systemlautstaerke ca. 30 % | beide Paare gleich laut, keine Abschwaechung des zweiten Paares | | |
| E2 | Paar hinzufuegen und entfernen waehrend Wiedergabe | kein kurzer lauter Spike | | |
| E3 | Lautstaerketasten | alle Paare werden gleichmaessig leiser und lauter | | |
| E4 | Geraet ohne Hauptregler (nur Kanalregler), falls vorhanden | siehe W2 in `10-offene-punkte.md`, Ergebnis dort eintragen | | |

---

## Ergebnis

| Feld | Eintrag |
|---|---|
| Gesamturteil (alle Zeilen ok?) | |
| Abweichungen (Nr., Beschreibung, Screenshot) | |
| Freigabe Push (Nutzerentscheid) | |
