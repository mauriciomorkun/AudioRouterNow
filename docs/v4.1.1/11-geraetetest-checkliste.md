# v4.1.1: Geraetetest-Checkliste

Stand: 2026-12-12 (Nachtrag Veroeffentlichung; vorher 2026-12-11, Nachtrag Weg A; Ergebnisse vom 08.12.2026 abends unveraendert)

Nachtrag 12.12.2026: 4.1.1 (Build 13) ist veroeffentlicht 12.12.2026 (Angabe des Entwicklers, Lookup
GB). Die offenen Zeilen (B1, B3 bis B6, C, D2, D3, E5, E9, E10) sind nicht nachgeholt und bleiben
offen; sie sind jetzt Folgepunkte (`../v4.1.2/README.md`, Abschnitt 0). Der UI-Melder kann seit der
Veroeffentlichung pruefen, seine Rueckmeldung steht aus.

Nachtrag 11.12.2026: Build 13 wurde am 08.12.2026 hochgeladen. Der Audio-Melder meldete am 11.12.2026
zu Build 13 eine unveraenderte Absenkung und einen kurzen Ruecksprung auf den Originalpegel beim
Hinzufuegen oder Entfernen eines Paars. Nach `17-analyse-feedback-2-und-plan.md` (Abschnitt 2.3) ist
dieser Ruecksprung die Luecke beim Neuaufbau, in der macOS das Originalsignal wieder direkt ans Geraet
schickt; Build 13 behebt sie nicht. Das Soll von E9 ("kein kurzer lauter Ton") ist deshalb mit Build 13
nicht zu erwarten, sobald der App-Pfad leiser ist als das Original. Entscheidung Weg A (4.1.1 mit
Build 13, Fix als 4.1.2 vorgesehen): `13-appstore-texte.md`, `docs/v4.1.2/README.md`.
Gegenstand: Branch `fix/tahoe-ui-v4.1.1` ab Commit `7ea5075` (Footer-Fix) inkl. CASE-004-B; fuer
Teil E-neu der Test-Build 4.1.1 (13) von `release/4.1.1`.
Ablauf und Reihenfolge der naechsten Session: [`16-uebergabe-naechste-session.md`](16-uebergabe-naechste-session.md).
Voraussetzung fuer E5 bis E10: Komplete Audio 6 MK2 und NI Audio 4 DJ am USB-Bus. Am 07.12.2026
abends war kein Geraet mit VID 6092 angeschlossen (`16`, Schritt 0).
Quellen der Sollwerte: `02-plan-footer-layout.md`, Abschnitt (f); `05-audit-all-skills.md`,
Abschnitt 9; `06-plan-audit-fixes.md`, Verifikation; `09-audit-fixes-independent.md`, Abschnitt 7.

Pruefort vor Release ist der Entwickler-Mac. Der Melder des Tahoe-UI-Bugs ist kein Beta-Tester
und sieht 4.1.1 erst nach Veroeffentlichung im App Store; seine Rueckmeldung ist ein Folgepunkt
nach dem Release, keine Vorbedingung (siehe `10-offene-punkte.md`, Abschnitt 1). Der Push wartet
auf diese Pruefung auf dem Entwickler-Mac und erfolgt nur auf Anweisung. Jede Zeile bekommt ein
Ergebnis (ok, nicht ok, nicht geprueft) und bei Bedarf eine Notiz. Negative Ergebnisse mit
Screenshot belegen.

**Restrisiko:** Am 07.12.2026 auf dem Entwickler-Mac reproduziert (Store 4.1 verschoben) und
behoben (4.1.1 symmetrisch), siehe Teil 0. Der Mac des UI-Melders bleibt ungeprueft; ein "ok"
hier belegt die Behebung auf dem Entwickler-Mac, nicht auf seinem.

---

## 0. Vergleich mit der Store-Version 4.1 (erledigt 07.12.2026)

| Nr. | Pruefung | Erwartung | Ergebnis | Notiz |
|---|---|---|---|---|
| V1 | Store-Version 4.1 auf dem Entwickler-Mac oeffnen, gleiche Geraete und Einstellungen wie beim 4.1.1-Test, Screenshot des Panels | Feststellen, ob 4.1 dort die Verschiebung zeigt (Cards ungleich, Streifen rechts an der Waveform, Footer ueber den Rand) | ok, Fehler reproduziert | 4.1: Cards 55 bis 638 px (Rand 9/47 px), Waveform und Trennlinien enden bei 666 px (dunkler Streifen bis 683), Footer 55 bis 676 px (ca. 311 pt). 4.1.1: Cards 74 bis 657 px (28/28 px), Waveform bis 683 px, Footer 74 bis 656 px. Bilder und Messung: `evidence/geraet-2026-12-07-*` |

## Beleg vom 07.12.2026 (Screenshots, Entwickler-Mac)

Aktiver Zustand, zwei Paare derselben Soundkarte (Ch1-2 und Ch3-4), Systemlautstaerke 31 %, Cards
aufgeklappt, je ein Screenshot von Store 4.1 und Test-Build 4.1.1. Bilder und Messung: `evidence/geraet-2026-12-07-*`. Build-Nummer
und Commit des Test-Builds nicht festgehalten. Als "ok" ist nur eingetragen, was die Bilder oder
die Aussage des Entwicklers tragen; alles andere ist offen.

Messbezug: In den Bildern ist der Panelrand eine 2 px breite Linie (46 bis 47 und 684 bis 685 px),
das Panel ist damit 640 px breit. Raender unten sind ab der aeusseren Kante gemessen (46 und 685);
die Sollwerte (Kante 47, Breite 638) weichen um diese Randlinie ab.

---

## Rahmen

| Feld | Eintrag |
|---|---|
| Datum | 2026-12-07 |
| Pruefer | (Entwickler) |
| Mac, macOS-Version | (Entwickler-Mac; `sw_vers` am 07.12.2026: macOS 26.7.3, Build 25G342, gleiche Version wie beim Melder) |
| Build (Version, Build-Nr., Commit) | Test-Build 4.1.1, Build-Nr. und Commit nicht festgehalten; Vergleich Store 4.1 (Build 11) |
| Bildschirm, Skalierung | Retina 2x (Screenshot 144 dpi), Panel 640 px inkl. Randlinie |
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
| A1 | Panelbreite | 638 px | 638 px | 46 bis 685 px (640 px inkl. 2 px Randlinie) | ok (07.12.2026) |
| A2 | Waveform | 47 bis 685 px, kein dunkler Streifen rechts | 0 bis 638 px | 48 bis 683 px (4.1: endet bei 666) | ok (07.12.2026, aktiv) |
| A3 | Titel "AudioRouterNow" | beginnt bei 75 px | 28 px | Icon-Glyphe ab 77 px, Schrift ab 122 px (4.1: 58 und 103) | ok (07.12.2026, Glyphe mit ca. 2 px Innenabstand) |
| A4 | Device-Cards | 75 bis 657 px (je 28 px Rand) | 28 bis 610 px | 74 bis 657 px, 28/28 px (4.1: 9/47) | ok (07.12.2026, aktiv) |
| A5 | Start/Stop-Knopf, Volume-Slider | 75 bis 657 px | 28 bis 610 px | Knopf-Rahmen 73 bis 658 px (27/27), Volume-Zeile 81 bis 655 px | ok (07.12.2026, aktiv) |
| A6 | Footer: Launch-Checkbox | beginnt bei 75 px | 28 px | 74 px (4.1: 55) | ok (07.12.2026) |
| A7 | Footer: Quit | endet bei 657 px | 610 px | 656 px (4.1: 676) | ok (07.12.2026) |
| A8 | Rand links gleich Rand rechts (Cards) | Differenz 0 px (Messtoleranz 2 px, Vorschlag, nicht aus den Audits) | | 28/28 px | ok (07.12.2026, aktiv) |

---

## B. Zustaende

| Nr. | Fall | Erwartung | Ergebnis | Notiz |
|---|---|---|---|---|
| B1 | Idle mit 2 bis 5 Geraeten | Masse wie A, Titel und Icon hell lesbar | | |
| B2 | Aktiv (Routing laeuft), Accordion-Card aufgeklappt | Masse wie A, Volume-Slider symmetrisch | ok | Screenshot 07.12.2026: Masse wie A, Volume-Zeile symmetrisch (81 bis 655 px), Titel und Icon lesbar, Footer in einer Reihe |
| B3 | 45+ Zeilen (z.B. BlackHole 64ch plus Interface) | Liste scrollt, Panelhoehe gedeckelt, Start/Stop oben erreichbar | nicht geprueft | am Entwickler-Mac nur begrenzt moeglich (zu wenige Geraete); Zeilenzahl beim Test notieren |
| B4 | "Bildlaufleisten: Immer" (oder Maus angeschlossen) | klassischer Scroller sichtbar, Inhalt nicht verschoben, Cards nicht abgeschnitten | nicht geprueft | 07.12.2026: Anleitung gegeben, kein Ergebnis gemeldet |
| B5 | Tip Jar auf und zu (Support-Pille) | Pille gleich breit, Footer springt nicht | nicht geprueft | 07.12.2026: Support-Knopf oeffnet; Trinkgeld-Produkte erscheinen im Test-Build nicht (Bundle-ID `...audiorouternow.test`, Trinkgeld-Code seit 4.1 unveraendert). In TestFlight pruefen |
| B6 | Groessere Systemschrift bzw. Bedienungshilfen Textgroesse | Footer zeigt eine Reihe, engere Reihe oder zwei Reihen, nie ueber den Rand | nicht geprueft | |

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
| D1 | Zeile "Add device" (aktiv, mindestens ein Geraet) | Pfeil sichtbar, Text linksbuendig, gestrichelter Rahmen volle Breite | nicht ok gegen Soll, keine Regression | Screenshot 07.12.2026: Pfeil sichtbar, Text mittig, kein Rahmen; in Store 4.1 identisch (nur 19 px versetzt). Ziel von Audit-Fix A (Stand wie 4.1) erreicht, das Soll beschreibt keine der beiden Versionen. Nebenbefund g in `10`, Abschnitt 9 |
| D2 | Menue mit hinzugefuegten Paaren | hinzugefuegte Paare mit Haken und ausgegraut | | |
| D3 | Alle Paare hinzugefuegt | nur Hinweis "All outputs are added." (deaktiviert) | | |

---

## E. Hoerprobe CASE-004-B (Audio)

Einordnung (Nachtrag 07.12.2026, abends): Diese Probe lief am Vormittag mit einem Build vor der
W2-Absicherung und hat den CASE-004-B-Zweig wahrscheinlich nicht beruehrt (siehe E-neu). Sie ist
kein Beleg fuer Build 13. Massgeblich ist Teil E-neu.

07.12.2026, Entwickler-Mac, Paare Ch1-2 und Ch3-4 derselben Soundkarte, Systemlautstaerke 31 %
(laut Screenshot). Aussage des Entwicklers woertlich: "mir ist bei der hörprobe nichts
aufgefallen." Die Einzelschritte E1 bis E3 wurden nicht gemessen oder protokolliert.

| Nr. | Pruefung | Erwartung | Ergebnis | Notiz |
|---|---|---|---|---|
| E1 | Zwei Paare auf derselben Soundkarte (z.B. 1&2 und 5&6), Soundkarte ist Systemausgabe, Systemlautstaerke ca. 30 % | beide Paare gleich laut, keine Abschwaechung des zweiten Paares | laut Entwickler keine Auffaelligkeiten | nicht gemessen oder einzeln protokolliert; Paare Ch1-2 und Ch3-4 statt 1&2 und 5&6 |
| E2 | Paar hinzufuegen und entfernen waehrend Wiedergabe | kein kurzer lauter Spike | nicht protokolliert | in der Gesamtaussage "nichts aufgefallen" nicht als Einzelschritt genannt |
| E3 | Lautstaerketasten | alle Paare werden gleichmaessig leiser und lauter | nicht protokolliert | wie E2 |
| E4 | Geraet ohne Hauptregler (nur Kanalregler), falls vorhanden | siehe W2 in `10-offene-punkte.md`, Ergebnis dort eintragen | kein solches Geraet am Entwickler-Mac (lesende Abfrage 07.12.2026) | |

### E-neu. Hoerprobe Build 13 (W2-Absicherung, Stand 07.12.2026)

Einordnung der Probe vom 07.12.2026 (lesende Geraeteabfrage, `15-plan-w2-kanalregler.md`,
Abschnitt 4): Die Komplete Audio 6 MK2 hat keinen Hardware-Regler. Ist sie die Soundkarte der
Probe gewesen, lief die App im Software-Modus, und der CASE-004-B-Zweig (Faktor 1.0 fuer weitere
Paare) wurde nicht beruehrt. Die Systemlautstaerke 31 % passt zum Wert der MacBook-Pro-Lautsprecher
(0,3125); waren diese Systemausgabe, liefen beide Paare der Soundkarte als Fremdgeraet mit `vol`,
in 4.1 und 4.1.1 gleich. Welche Konstellation es war, ist nicht festgehalten. Der einzige Weg, den
Zweig am Entwickler-Mac zu hoeren, ist ein Geraet mit Hauptregler und mehreren Paaren, hier die
NI Audio 4 DJ (Kanaele 1/2 und 3/4).

Stand 08.12.2026: **Bestehenskriterium erfuellt (E6, E7, E8).** Zwei Runden mit 4.1.1 (13).
Runde 1 (ab 18:03) zaehlt nicht als Beleg fuer den Zweig: Systemausgabe wahrscheinlich die
MacBook-Lautsprecher. Runde 2: Routing neu gestartet 18:07:32, um 18:08 NI Audio 4 DJ als
Systemausgabe abgefragt, kein Wechsel im Log; gespeicherte Ausgaben: Komplete Audio 6 und
Audio 4 DJ, je Ch1-2 und Ch3-4. Aussage des Entwicklers woertlich: "getestet scheint zu
funktionieren". Detaillierte Schritte und Bestehenskriterium
(E6, E7, E8 ok) in `16-uebergabe-naechste-session.md`, Schritt 1.

Vorbereitung: laufende Test-App beenden (sie laeuft noch aus dem alten Build), dann
"AudioRouterNow 4.1.1 TEST" vom Schreibtisch starten. Im Finder per "Informationen" pruefen:
Version 4.1.1 (13). Leise beginnen. Vorher pruefen, dass beide NI-Geraete am USB-Bus sind
(`16`, Schritt 0).

| Nr. | Pruefung | Erwartung | Ergebnis | Notiz |
|---|---|---|---|---|
| E5 | Komplete Audio 6 als Systemausgabe, Paare Ch1-2 und Ch3-4 aktiv, App-Regler ca. 30 % | beide Paare gleich laut wie mit Build 12 (Software-Modus, durch den Fix unveraendert) | nicht belegt | Runde 1: Gesamtaussage "funktioniert"; Log ohne `software`-Eintrag, Komplete 6 als Systemausgabe nicht nachweisbar |
| E6 | NI Audio 4 DJ als Systemausgabe, Paare Ch1-2 und Ch3-4 aktiv, Systemlautstaerke ca. 30 % | beide Paare gleich laut, Ch3-4 nicht deutlich leiser (prueft CASE-004-B und die Annahme "Element 0 wirkt auf alle Kanaele") | ok (08.12.2026) | Runde 2, Aussage des Entwicklers, nicht gemessen; Systemlautstaerke nicht festgehalten |
| E7 | wie E6, Lautstaerketasten mehrmals auf und ab | beide Paare folgen gleichmaessig | ok (08.12.2026) | wie E6 |
| E8 | wie E6, Stummtaste | beide Paare still | ok (08.12.2026) | wie E6 |
| E9 | wie E6, Paar Ch3-4 entfernen und wieder hinzufuegen waehrend Wiedergabe | kein kurzer lauter Ton | nicht belegt | nur Runde 1, Systemausgabe dabei wahrscheinlich nicht die Audio 4 DJ. Nachtrag 11.12.2026: mit Build 13 nicht zu erwarten (Luecke beim Neuaufbau, `17`, Abschnitt 2.3), Pruefung fuer 4.1.2 als Messung M3 |
| E10 | waehrend des Routings Systemausgabe von der NI Audio 4 DJ auf die Komplete Audio 6 wechseln | kein Sprung nach oben auf irgendeinem Paar | nicht belegt | kein Geraetewechsel im Log; "Lock" war an und haette ihn abgefangen, dafuer Lock vorher ausschalten |
| E11 | Log-Gegenprobe: `/usr/bin/log show --last 10m --predicate 'subsystem == "com.mauriciomorkun.audiorouternow"' --info --debug \| grep -E "volumeControl\|W2:"` | NI Audio 4 DJ: `main`; Komplete Audio 6: `software` | teilweise (08.12.2026) | `volumeControl=main muteElement=0` um 18:07:32; kein `software`-Eintrag. Der Eintrag nennt kein Geraet (MacBook-Lautsprecher melden ebenfalls `main`) |

---

## Ergebnis

| Feld | Eintrag |
|---|---|
| Gesamturteil (alle Zeilen ok?) | nein, nicht alle geprueft: Teil 0, A, B2 ok; D1 Abweichung ohne Regression; B1, B3 bis B6, C, D2, D3 offen; E nur Gesamtaussage mit altem Build; Build 13 (08.12.2026): E6 bis E8 ok, E11 teilweise, E5, E9, E10 nicht belegt |
| Abweichungen (Nr., Beschreibung, Screenshot) | D1 (siehe dort) |
| Vergleich Store-Version 4.1 (V1) durchgefuehrt? | ja, 07.12.2026, Verschiebung in 4.1 reproduziert, in 4.1.1 behoben |
| Freigabe Push (Nutzerentscheid) | |
| Nach Release: Rueckmeldung des UI-Melders (Datum, Ergebnis) | offen (Stand 12.12.2026: veroeffentlicht, Benachrichtigung noch nicht gesendet) |
