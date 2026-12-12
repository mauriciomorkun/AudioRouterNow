# v4.1.1: Offene Punkte

Stand: 2026-12-12, Nachtrag Veroeffentlichung (vorher: 2026-12-11, Nachtrag Weg A; 2026-12-07 abends, W2-Absicherung in Build 13 und Restrisiken; 2026-12-07, Vergleich am Entwickler-Mac)

**Nachtrag 12.12.2026 (gilt vor allen aelteren Angaben):** 4.1.1 (Build 13) ist veroeffentlicht
12.12.2026 (Angabe des Entwicklers; iTunes-Lookup GB 2026-12-12T09:32:14Z, DE und US zu dem Zeitpunkt
noch 4.1). Der Fall CASE-004-B des Audio-Melders ist darin nicht behoben (`17`). Offen bleiben Push,
Tag, Merge, GitHub Release, Benachrichtigungen, Landing Page und Aufraeumliste; die gepflegte Liste mit
Reihenfolge steht in [`../v4.1.2/README.md`](../v4.1.2/README.md), Abschnitt 0. Chronik:
[`18-release-protokoll.md`](18-release-protokoll.md).

**Nachtrag 11.12.2026:** Hoerprobe Build 13 am 08.12.2026: E6 bis
E8 ok (Aussage des Entwicklers, nicht gemessen). Build 13 am 08.12.2026, 20:19 Uhr hochgeladen. Der
Audio-Melder meldete am 11.12.2026 zu Build 13 unveraendert eine Absenkung und einen kurzen Ruecksprung
auf den Originalpegel beim Hinzufuegen oder Entfernen (`17-analyse-feedback-2-und-plan.md`). Die
fruehere Ursachenangabe zum kurzen lauten Ton war falsch (D3), Ursache ist die Luecke beim Neuaufbau.
Der Entwickler hat **Weg A** beschlossen: 4.1.1 mit unveraendertem Build 13 und ehrlichen Texten
(`13-appstore-texte.md`, Fassung 11.12.2026) zur Review, Einreichung nur auf Anweisung; Fix der Luecke
und Untersuchung der Pegelabsenkung als 4.1.2 vorgesehen (`docs/v4.1.2/README.md`), ohne Zusage.
Reihenfolge fuer die naechste Session: [`16-uebergabe-naechste-session.md`](16-uebergabe-naechste-session.md).
Quellen: `04`, `05`, `08`, `09` (Audits), Pruefprotokoll der Historien-Bereinigung (ausserhalb des
Repos). Diese Datei haelt fest, was offen ist und was erledigt wurde.

## Uebersicht

| Nr. | Punkt | Status | Wer |
|---|---|---|---|
| 1 | Verifikation vor Release auf dem Entwickler-Mac: UI und Hoerprobe CASE-004-B | UI teilweise erfolgt 07.12.2026 (Vergleich V1, Teil A); Hoerprobe vom Vormittag mit einem Build vor der W2-Absicherung, CASE-004-B-Zweig wahrscheinlich nicht beruehrt; Hoerprobe Build 13 am 08.12.2026: E6 bis E8 ok, E5, E9, E10 nicht belegt (`11`); Zustaende B bis D nicht geprueft, siehe 1a | Nutzer |
| 1d | Komplete Audio 6 MK2 nicht am USB-Bus (lesend geprueft 07.12.2026, 16:23, und 08.12.2026, 06:00) | erledigt 08.12.2026 abends (`16`, Verlauf: beide NI-Geraete am USB, Angabe ohne ioreg-Protokoll; `11`, E-neu: Komplete Audio 6 unter den gespeicherten Ausgaben der Hoerprobe), Ursache des Ausfalls offen; Zusammenhang mit der App nicht belegt | Nutzer |
| 1c | Bestaetigung durch den UI-Melder | seit Veroeffentlichung (12.12.2026) moeglich, Benachrichtigung offen (Entwickler sendet) | Nutzer, danach UI-Melder |
| 2 | W2 Lautstaerke weiterer Kanalpaare (Geraete ohne Hauptregler) | im Code abgesichert (Build 13, `4b8d7e2`), durch Unit-Tests belegt, am Geraet nicht geprueft (kein passendes Geraet vorhanden). Welcher Zweig beim Audio-Melder greift, ist offen (`17`, Abschnitte 2.2 und 4.2: ein Hauptregler seines Geraets wurde nie geprueft); im Software-Modus aendert Build 13 nichts am Pegel | Entwickler, 4.1.2 (`docs/v4.1.2/README.md`) |
| 3 | Push des Branches | offen, nur auf Anweisung | Nutzer |
| 4 | Nit-Punkte aus den Audits | teils erledigt, Rest bewusst belassen | siehe Tabelle |
| 5 | Marketing-Grenzfaelle in `docs/v4.1/README.md` | Entscheidung offen | Nutzer |
| 6 | CHANGELOG und RELEASE_NOTES | Abschnitte 4.1.1 (13) datiert auf 2026-12-12 (released) | erledigt |
| 10 | Upload, Einreichung (Archiv 4.1.1 (13) "11.44", das Archiv mit Build 12 "10.53" ist ueberholt) | Upload Build 13 erledigt 08.12.2026, 20:19 Uhr; eingereicht nach Weg A und veroeffentlicht 12.12.2026 (Datum der Einreichung nicht im Repo belegt); ob Build 12 hochgeladen wurde, ist unbekannt (bei der Build-Auswahl nicht waehlen) | Nutzer |
| 7 | Aufraeumliste lokaler Altdaten | offen, erst nach Push | Nutzer |
| 8 | Gepushte Altlasten | bekannt, nicht angefasst | Nutzer |
| 9 | Nebenbefunde an den Device-Cards, vorgemerkt fuer 4.2 | festgehalten fuer 4.2, ausser Punkt d (englische Labels, in 4.1.1 umgesetzt) | Entwicklung (4.2) |

---

## 1. Verifikation vor Release (Entwickler-Mac)

Neue Tatsache (07.12.2026, Angabe des Entwicklers): Der Melder des Tahoe-UI-Bugs ist kein
Beta-Tester. Er sieht die Aenderungen erst, wenn 4.1.1 im App Store veroeffentlicht ist. Sein
Geraetetest kann deshalb keine Vorbedingung fuer Push oder Release sein. Die frueheren Aussagen
"Push erst nach dem Geraetetest beim Melder" sind damit ersetzt.

Checkliste mit Sollwerten und Ergebnisfeldern: [`11-geraetetest-checkliste.md`](11-geraetetest-checkliste.md).
Pruefort vor Release: der Entwickler-Mac (macOS 26.7.3 laut `sw_vers` am 07.12.2026, also dieselbe
Version wie beim Melder). Sollwerte bei 638 px Panelbreite: Waveform 47 bis 685 px, Cards 75 bis
657 px. Gemessen am 07.12.2026 (Test-Build 4.1.1, aktiver Zustand, Bildpixel mit Randlinie, siehe
1a): Waveform 48 bis 683 px, Cards 74 bis 657 px. Weiter zu pruefen: Zustaende, Bedienungshilfen,
Add-device-Menue; Hoerprobe CASE-004-B nur als Gesamtaussage belegt.

### 1a. Was belegt ist (07.12.2026)

Vergleich auf dem Entwickler-Mac, gleicher Mac und gleiches Geraet, aktiver Zustand (zwei Paare
derselben Soundkarte, Ch1-2 und Ch3-4, Systemlautstaerke 31 %, Cards aufgeklappt). Bilder ohne
Metadaten und Messung: `evidence/geraet-2026-12-07-store-4.1.png`,
`evidence/geraet-2026-12-07-test-4.1.1.png`, `evidence/geraet-2026-12-07-messung.txt`.

| Element (Bildpixel, Panelrand aussen 46 und 685) | Store 4.1 | Test 4.1.1 |
|---|---|---|
| Device-Cards | 55 bis 638 px, Rand 9/47 px | 74 bis 657 px, Rand 28/28 px |
| Start/Stop-Knopf, Volume-Zeile, Titel | 19 px nach links versetzt | symmetrisch |
| Waveform und Trennlinien | enden bei 666 px, dunkler Streifen bis 683 | 48 bis 683 px |
| Footer (Checkbox bis Quit) | 55 bis 676 px, ca. 311 pt | 74 bis 656 px, ca. 291,5 pt |

Das passt zur gemessenen Ursache (Footer meldet ueber 292 pt, Root-Container ca. 339 pt,
zentriert in 320 pt, Versatz 9,5 pt = 19 px). Weitere sichtbare Unterschiede sind durch Code
erklaert (Waveform als geschlossene Flaeche durch `lineWidth: step + 1.0`, englische
Kartenstatistik, engere Footer-Abstaende) oder Momentzustand (Puls des Statuspunkts, CBs-Zaehler,
Pegel). Launch at Login ist in 4.1 aus und im Test-Build an: Zustand, nicht Code
(`EngineController` ist im Diff nicht geaendert).

Hoerprobe CASE-004-B: laut Entwickler keine Auffaelligkeiten (woertlich: "mir ist bei der
hörprobe nichts aufgefallen."). Gleichlautheit der Paare, Folgen der Systemlautstaerke, Spike beim
Hinzufuegen und Entfernen und Lautstaerketasten wurden nicht einzeln gemessen oder protokolliert.

Nicht geprueft: Idle, 45+ Zeilen, Bildlaufleisten "Immer", Tip Jar, groessere Schrift,
Hover-Bubbles, VoiceOver, Tab-Fokus, Inhalt des Add-device-Menues (Checkliste B1, B3 bis B6, C, D2,
D3). Build-Nummer und Commit des Test-Builds sind nicht festgehalten.

### 1b. Restrisiko (ehrlich benannt)

Ueberholt (07.12.2026): Die fruehere Aussage, die Verschiebung sei auf dem Entwickler-Mac nie am
echten Panel reproduziert worden, gilt nicht mehr. Die Store-Version 4.1 zeigt sie dort (Cards-Rand
9/47 px), der Test-Build 4.1.1 auf demselben Mac mit demselben Geraet nicht (28/28 px). Bug 1b ist
damit auf dem Entwickler-Mac reproduziert und behoben.

Verbleibendes Restrisiko: Der Mac des UI-Melders ist weiter ungeprueft. Seine Geraeteliste und
Einstellungen (Bildlaufleisten, Textgroesse, Skalierung, Maus) koennen abweichen; dafuer sprechen
die Varianten der Nachbildung (`evidence/measurements.txt`), am echten Panel ist nur der aktive
Zustand mit Standardschrift belegt. Bestaetigung beim Melder siehe 1c.

### 1c. Bestaetigung durch den Melder (nach Release)

Folgepunkt nach Veroeffentlichung von 4.1.1: UI-Melder benachrichtigen und nachfragen, ob die
Darstellung auf seinem Mac stimmt (am besten mit Screenshot des Panels). Erst dann gilt Bug 1b auf
seinem Geraet als bestaetigt. Faellt die Rueckmeldung negativ aus, wird das ein Folge-Update.

---

## 2. W2: Lautstaerke auf weiteren Kanalpaaren bei Geraeten mit Lautstaerke nur pro Kanal

### Worum es geht (einfach erklaert)

Seit dem Fix fuer CASE-004-B bekommt jedes Kanalpaar auf dem Standard-Ausgabegeraet den
Faktor 1.0, wenn das Geraet eine eigene Hardware-Lautstaerke hat. Die App verlaesst sich
dann darauf, dass die Hardware die Lautstaerke fuer das ganze Geraet regelt, also fuer
jedes Paar. Das stimmt, wenn das Geraet einen Hauptregler hat (Element 0,
`kAudioObjectPropertyElementMain`).

Manche Geraete haben aber keinen Hauptregler, sondern nur Regler pro Kanal. Dann sucht die
App ersatzweise den Regler von Kanal 1 und stellt Kanal 1 und 2 ein. Die Kanaele 3/4,
5/6 usw. werden von der Hardware dann vermutlich nicht leiser. Trotzdem bekommen diese
Paare in Software den Faktor 1.0, also gar keine Abschwaechung.

### Belegstellen im Code (Stand Build 12, vor der Absicherung)

| Stelle | Inhalt |
|---|---|
| `v4/AudioRouterKit/Sources/AudioRouterKit/FanOutEngine.swift:1442` | `computeSlotAppliesVol`: Faktor 1.0 fuer jeden Slot mit `uid == defaultOutputUID`, `channelOffset` wird ignoriert |
| `v4/AudioRouterKit/Sources/AudioRouterKit/FanOutEngine.swift:1415` | Kommentar: `kAudioDevicePropertyVolumeScalar` sei der "GERAETEWEITE" Pegel. Gilt nur fuer Element 0, nicht belegt fuer den Kanal-Fallback |
| `v4/AudioRouterKit/Sources/AudioRouterKit/VolumeTracker.swift:297-313` | `findVolumeElement`: erst Element 0, sonst Element 1 |
| `v4/AudioRouterKit/Sources/AudioRouterKit/VolumeTracker.swift:468-471` | Schreiben: bei Element 1 zusaetzlich Element 2, weitere Kanaele nicht |

### Fehlerszenario

1. Ein Audio-Interface hat Lautstaerke nur pro Kanal (kein Element 0).
2. Es ist das Standard-Ausgabegeraet, Paar 1/2 und Paar 3/4 (oder hoeher) sind aktiv.
3. Systemlautstaerke 20 %: Paar 1/2 wird von der Hardware leiser gestellt.
4. Paar 3/4 bekommt Faktor 1.0 und keine Hardware-Abschwaechung: es spielt voll.

Das ist die laute Fehlerrichtung (zu laut statt zu leise). Am Geraet ungeprueft, daher eine
Annahme.

### Umsetzung (Build 13, 07.12.2026)

Freigabe des Entwicklers: "vorher absichern". Plan und Fallliste: `15-plan-w2-kanalregler.md`.
Commit `4b8d7e2`.

Neue Regel: Ein Paar des Standardgeraets bekommt den Software-Faktor 1.0 nur, wenn die Hardware
die Lautstaerke fuer genau seine Kanaele nachweislich regelt. Im Zweifel daempft die App.

| Geraet | Paar 1/2 | Paar 3/4 und hoeher |
|---|---|---|
| Hauptregler (Element 0) | Hardware (1.0) | Hardware (1.0), unveraendert |
| nur Kanalregler, Kanal 2 einstellbar | Hardware (1.0) | Software (`vol`) |
| nur Kanalregler, Kanal 2 nicht einstellbar | Software (`vol`), Kanal 1 dadurch leiser | Software (`vol`) |
| kein Regler | Software (`vol`), unveraendert | Software (`vol`), unveraendert |
| Tracker-Geraet passt nicht zum Standardgeraet | Software (`vol`) | Software (`vol`) |

Dazu: Mute wird ohne Element-0-Mute auf Kanal 1 gelesen und verfolgt; ein Kanal-Mute stummt damit
alle Paare. Slots mit ungeradem Offset oder Mono werden ueber die tatsaechlich beschriebenen
Kanaele geprueft. Keine Aenderung im IOProc. Tests: `VolumeControlChannelsTests` (22 Faelle),
Mutationsprobe (alte Regel eingebaut, Tests fallen um).

Was nicht absicherbar ist:
- Die Lautstaerketasten wirken bei Kanalreglern auf das bevorzugte Kanal-Layout des Geraets
  (`AudioToolbox/AudioHardwareService.h`, `kAudioHardwareServiceDeviceProperty_VirtualMainVolume`).
  Regelt das Layout auch Kanal 3/4, bekommt dieses Paar Hardware und Software, ist also leiser
  als Paar 1/2. Bewusst akzeptiert (zu leise statt zu laut).
- Liegt das bevorzugte Stereopaar nicht auf 1/2, bewegen die Tasten Kanal 1 eventuell nicht.
  Das war schon vorher so und ist kein Fall von "zu laut".
- Dass Element 0 wirklich alle Kanaele regelt, bleibt die Annahme aus CASE-004-B.
- Der Zweig fuer Kanalregler ist nur durch Unit-Tests belegt. Am Entwickler-Mac hat kein Geraet
  nur Kanalregler (lesende Abfrage, `15`, Abschnitt 4).

Groesse der doppelten Daempfung (am Code nachvollzogen): Die App multipliziert die Samples linear
mit `vol`. Daempft die Hardware ein hoeheres Paar zusaetzlich, ist es um 20·log10(vol) leiser als
Paar 1/2: ca. 10 dB bei 30 %, ca. 20 dB bei 10 % Systemlautstaerke, darunter mehr. Das ist
dieselbe Groessenordnung wie der Fehler aus CASE-004-B selbst, nur auf Geraeten mit Kanalreglern
und in der leisen Richtung.

### Restrisiken Build 13 (Audit vom 07.12.2026, am Code nachvollzogen)

| Nr. | Restrisiko | Fehlerrichtung |
|---|---|---|
| R-A | Dass Element 0 alle Kanaele regelt, ist ungemessen (Annahme aus CASE-004-B) | waere sie falsch: hoehere Paare ungedaempft (laut); Hoerprobe E6 prueft das |
| R-B | Als Hauptregler zaehlt Element 0, sobald es vorhanden ist (`AudioObjectHasProperty` in `findVolumeElement`), Einstellbarkeit ungeprueft | wie R-A |
| R-C | Die Reglerart wird nur beim Wechsel des Standardgeraets bestimmt (`VolumeTracker.updateDevice`), nicht bei jedem Neuaufbau | alter Zustand bleibt, falls ein Geraet seine Regler aendert |
| R-D | Abweichende Geraete-ID beim Neuaufbau: alle Default-Paare bekommen `vol`, bei Hardware-Regler also `vol²` bis zum naechsten Neuaufbau | leise, Umfang wie CASE-004-B |
| R-E | Aufrufstelle in `FanOutEngine` (Snapshot, ID-Vergleich, Kanalzahl) und das Lesen des Mute auf Kanal 1 sind ungetestet | ungeprueft |
| R-F | Mute-Test schwach: `testMuteSilencesAllPairsInEveryMode` prueft nur `vol = 0` in `slotTargetSV` | ungeprueft |

Fuer 4.2 im lokalen `BACKLOG.md` vorgemerkt (Abschnitt "Restrisiken W2 aus 4.1.1").

### Testplan

Die Absicherung ist umgesetzt, ohne den TestFlight-Befund abzuwarten (Entscheidung des
Entwicklers). Der Beta-Tester (Audio-Melder, CASE-004-B) bleibt der einzige mit dem gemeldeten
Geraet; sein Befund zeigt, welcher Zweig dort greift. Hoerprobe am Entwickler-Mac: `11`, E5 bis E11.

Checkliste fuer den Tester:

- [ ] Geraet nennen lassen (Hersteller, Modell, Firmware, Anschluss).
- [ ] Optional: Ausgabe von Audio-MIDI-Setup, Reiter "Ausgang" (zeigt, ob es einen
      Hauptregler oder nur Kanalregler gibt).
- [ ] Systemlautstaerke 20 %: Paar 1/2 gegen Paar 3/4 und hoeher, gleich laut?
- [ ] Systemlautstaerke 50 %: derselbe Vergleich.
- [ ] Systemlautstaerke 100 %: derselbe Vergleich.
- [ ] Lautstaerketasten der Tastatur: werden alle Paare gleichmaessig leiser und lauter?
- [ ] Ergebnis mit Datum und Build-Nummer in der lokalen Fallakte festhalten.

---

## 3. Push-Entscheidung

- Die Branches `fix/tahoe-ui-v4.1.1` und `release/4.1.1` sind lokal, `origin/main` steht auf `82999c3`.
  `release/4.1.1` enthaelt `fix/tahoe-ui-v4.1.1` vollstaendig.
- Die UI-Verifikation auf dem Entwickler-Mac (Abschnitt 1) ist teilweise erfolgt, die Hoerprobe
  Build 13 ist mit E6 bis E8 bestanden (08.12.2026). Push nur auf Anweisung des Nutzers, nach der Freigabe durch Apple (`16`,
  Schritt 6). Eine Bestaetigung durch den UI-Melder ist vor dem Release nicht moeglich und daher keine
  Bedingung (Restrisiko siehe 1b).
- Nur einzeln per Refspec, vorher als Probelauf. Massgeblich ist seit dem Release `release/4.1.1`:
  nur dieser Branch enthaelt `29130cb` (Archiv Build 13, Vorschlag fuer den Tag `v4.1.1`) und alle
  Doku-Commits (geprueft 12.12.2026 mit `git branch --contains 29130cb`):
  `git push --dry-run origin refs/heads/release/4.1.1:refs/heads/release/4.1.1`
  Fassung vom 07.12.2026 (Verlauf, nur noch optional, da in `release/4.1.1` enthalten):
  `git push --dry-run origin refs/heads/fix/tahoe-ui-v4.1.1:refs/heads/fix/tahoe-ui-v4.1.1`
  Gleiche Angabe wie `../v4.1.2/README.md`, A2.
- Nie `--all`, `--mirror`, `--tags`, `--force`, `--follow-tags`. Die lokalen Tags v3.4.0 und
  v3.4.2 weichen von GitHub ab; `--all` wuerde weitere lokale Branches veroeffentlichen.
- `fix/case-004-multi-pair-offset` ist im Branch enthalten und muss nicht separat gepusht werden.

---

## 4. Nit-Punkte aus den Audits (Stand)

| Punkt | Quelle | Status |
|---|---|---|
| N1 Tests der Support-Pille teils tautologisch, App-Code selbst nicht getestet | `09` | bewusst belassen (Begruendung `EngineController`) |
| N2 "0 Warnungen" ungenau, Clean-Build zeigt vorbestehende Warnung `FanOutEngine.swift:514` | `09` | bekannt, nicht Teil von v4.1.1 |
| N3 Veraltete Aussage "noch nicht gepusht" in `docs/v4.1/README.md` | `09`, `05` CR6 | erledigt (07.12.2026), durch `git ls-remote` und `git merge-base --is-ancestor` belegt |
| N4 Pseudonym schwach (Vorname in Branchname, Kommentaren, Nachrichten) | `09` | erledigt: Branch umbenannt, Historie und Kommentare bereinigt (06./07.12.2026, `b85c87d`); Melder-Kuerzel aus Initialen am 07.12.2026 auch in der ungepushten Historie durch "UI-Melder" und "Audio-Melder" ersetzt, Kuerzel weiterer Kontakte (Abschnitt 8) ebenso (`12-melder-rollenbezeichnungen.md`, zweite Ersetzung) |
| N5 `.serena/` ungetrackt, nicht ignoriert | `09` | offen, Nutzerentscheid (Eintrag in `.gitignore`); bis dahin nur benannte Dateien adden |
| N6 Kommentar `DeviceCardView.swift:399-401` laenger als noetig | `09` | kosmetisch, belassen |
| N7 Neue Dateien beim Commit mitnehmen | `09` | erledigt, `PanelLayout.swift` und `PanelLayoutTests.swift` in `7ea5075` |
| CR9 "widerlegt" ohne Messung in `v4/ARCHITECTURE.md` | `05` | erledigt (07.12.2026), als Nutzermeldung plus offene Hoerprobe formuliert, W2 verlinkt |
| Selbst-Audit N1 bis N8 (Paddings, doppelte Messung, Nachbildung in Tests u.a.) | `04` | bewusst belassen, Begruendung in `04` |
| Offen-Liste 1 bis 4 der Selbst-Pruefung 2 (Namen in Audio-Code, Historie, Branchname, README) | `08` | erledigt durch Historien-Bereinigung, `b85c87d` und N3 |

---

## 5. Marketing-Grenzfaelle in `docs/v4.1/README.md` (Nutzerentscheid)

Projektregel: keine Kampagnen-Details in oeffentlichen Dateien. Die folgenden Stellen wurden NICHT
geaendert, nur festgehalten:

- Tracking-Ereignisliste im Abschnitt "Landing Page E1-E8 Redesign" (ca. :225).
- Pfad `docs/marketing/video-v2/...` im Abschnitt "Erklaervideo auf Full HD 1080p" (ca. :234).
- Zeile "Buffer-Kampagne: 11 Posts ..." (ca. :209, schon committet und gepusht in `f7cb494`).

Optionen: kuerzen, in eine gitignorierte Datei verschieben oder belassen. Der fruehere Marketing-Block wurde
bereits entfernt (Audit-Fix B, `07-audit-fixes-log.md`).

---

## 6. CHANGELOG und RELEASE_NOTES

- `CHANGELOG.md`: Abschnitt `[4.1.1 (13)], unreleased` (zuerst 12 in `8316a52`, auf 13 in
  `29130cb`), Aussagen nach Beleglage, Launch-at-Login-Reset als "Changed". Der fruehere Satz
  "Not changed in this update" zu W2 war nach dem Fix falsch und ist ersetzt (Fixed-Eintrag plus
  "Known limits"). Die fruehere Aussage, die Ursache des kurzen lauten Tons sei beseitigt, war falsch (D3 in `17`)
  und ist am 11.12.2026 durch "Known issues" ersetzt.
  Am 12.12.2026 datiert (`[4.1.1 (13)], 2026-12-12`, Status "released 2026-12-12").
- `RELEASE_NOTES.md`: Abschnitt "4.1.1 (Build 13), December 12, 2026" (vorher "not yet released").
- Versionsbump erledigt auf `release/4.1.1` (`76003b7` auf 12, `a8dff91` auf 13), Archiv und Preflight siehe
  `14-release-vorbereitung.md`.

---

## 7. Aufraeumliste fuer lokale Altdaten

Erst NACH erfolgreichem Push und einigen stabilen Tagen. Betrifft nur lokale Daten (nie gepusht),
die noch Klarnamen enthalten. Reihenfolge laut Pruefprotokoll der Historien-Bereinigung:

1. Push ausfuehren, danach `git ls-remote origin` pruefen.
2. `git reflog expire --expire=now --expire-unreachable=now --all` und `git gc --prune=now`;
   danach darf das alte Spitzen-Objekt nicht mehr auffindbar sein.
3. Leeren Ordner `.git/refs/arn-rewrite` entfernen.
4. Arbeitsordner der Bereinigung ausserhalb des Repos loeschen (Backup-Bundle, Kopien,
   Suchbegriffe, Regeln, Funde).
5. `v4/AudioRouterKit/.build` loeschen (wird neu gebaut).
6. Ueber die Patchdateien der Zwischenstaende (liegen ausserhalb des Repos) entscheiden:
   behalten mit `chmod 600` oder loeschen.
7. Time Machine: Sicherungen mit dem alten Repo-Stand (01. bis 07.12.2026) bewusst akzeptieren
   oder gezielt loeschen.
8. Optional `.serena/` in `.gitignore` (siehe N5).

---

## 8. Gepushte Altlasten (bekannt, nicht angefasst)

Diese Daten sind bereits auf GitHub und wurden bewusst nicht veraendert (ein Umschreiben waere ein
Force-Push und nur per Nutzerentscheid moeglich):

- Der oeffentliche Forums-Handle des Forenkontakts (kein Klarname) in mehreren gepushten Diffs und Commit-Nachrichten.
- Der Handle eines Kontakts auf X (X-Kontakt) in gepushter Doku.
- Der Vorname eines Support-Kontakts in `docs/v4.1/13-doc-inventory.md` (Commit `189b6d8`, entfernt in `b237cf0`).

---

## 9. Nebenbefunde an den Device-Cards (vorgemerkt fuer 4.2)

Bei der Sichtpruefung am 07.12.2026 fielen Punkte auf, die nicht zu 4.1.1 gehoeren. Sie sind mit
Fundstelle, Loesungsrichtung, offener Entscheidung und Akzeptanzkriterium im lokalen `BACKLOG.md`
(gitignoriert) festgehalten, Abschnitt "Nebenbefunde aus 4.1.1 an den Device-Cards". Alle Punkte
bestehen auch auf `origin/main`, 4.1.1 hat sie nicht eingefuehrt.

| Punkt | Fundstelle (Branch) | Kurz |
|---|---|---|
| a) Pegelbalken | `FanOutEngine.swift:1002-1026`, `EngineController.swift:772-779` | Quelle mal Systemlautstaerke mal Gain je Ausgabe (Solo inklusive); bei gleichen Gains auf allen Cards gleich. Kein Fehler, Produktentscheidung offen |
| b) "Latenz" | `DeviceLatency.swift:22-29`, `DeviceCardView.swift:258` | ohne IO-Puffer, aber mit Safety-Offset; Kommentar `:25` "gerundet" stimmt nicht |
| c) Kanalchips | `DeviceCardView.swift:184-209` | "C"/"LFE" bei Ch3-4, Pegelzeilen sagen L/R |
| d) Sprache | `DeviceCardView.swift:258`, `:260` | **In 4.1.1 umgesetzt (07.12.2026):** jetzt "Latency" und "Buffer"; keine weiteren deutschen UI-Texte in `v4/` gefunden |
| e) Debugzaehler | `MenuBarView.swift:207-211` | "CBs" fuer Nutzer sichtbar |
| f) Kontrast | `MenuBarView.swift:210`, `DeviceCardView.swift:237`, `:269`, `:433` | `.tertiary` bei 9 bis 10 pt, geschaetzt ca. 2,4 bis 2,5:1 (nicht nachgemessen), WCAG AA 4,5:1 |
| Randnotiz | `RoutingControls.swift:393` | Exclusive-Symbol `speaker.slash.circle.fill` liest sich wie "stumm" |
| g) Add-device-Zeile | `DeviceCardView.swift:388-402` | Vergleich 07.12.2026: in 4.1 und 4.1.1 mittig, ohne gestrichelten Rahmen; das eigene Label (Spacer, Rahmen) wird mit `.menuStyle(.borderlessButton)` auf Tahoe offenbar nicht gezeichnet (Annahme). Identisch mit 4.1, keine Regression; Checklisten-Soll D1 trifft auf keine Version zu |

Hinweis zum Test-Build (07.12.2026): Launch at Login war im Test-Build eingeschaltet. Vor dem
Release in Systemeinstellungen, Anmeldeobjekte, pruefen, dass kein Test-Build als Anmeldeobjekt
eingetragen bleibt (ungeprueft, ob das der Fall ist).
