# v4.1.1: Offene Punkte

Stand: 2026-12-07, Nachtrag Vergleich am Entwickler-Mac (vorher 2026-12-06)
Quellen: `04`, `05`, `08`, `09` (Audits), Pruefprotokoll der Historien-Bereinigung (ausserhalb des
Repos). Diese Datei haelt fest, was offen ist und was erledigt wurde.

## Uebersicht

| Nr. | Punkt | Status | Wer |
|---|---|---|---|
| 1 | Verifikation vor Release auf dem Entwickler-Mac: UI und Hoerprobe CASE-004-B | erfolgt 07.12.2026 (Vergleich V1, Teil A, Hoerprobe ohne Auffaelligkeiten); Zustaende B bis D nicht geprueft, siehe 1a | Nutzer |
| 1c | Bestaetigung durch den UI-Melder | erst nach Veroeffentlichung im App Store, keine Vorbedingung | Nutzer, danach UI-Melder |
| 2 | W2 Lautstaerke weiterer Kanalpaare (Geraete ohne Hauptregler) | offen, wartet auf TestFlight | Audio-Melder, danach Entwicklung |
| 3 | Push des Branches | offen, nur auf Anweisung | Nutzer |
| 4 | Nit-Punkte aus den Audits | teils erledigt, Rest bewusst belassen | siehe Tabelle |
| 5 | Marketing-Grenzfaelle in `docs/v4.1/README.md` | Entscheidung offen | Nutzer |
| 6 | CHANGELOG und RELEASE_NOTES | Abschnitte 4.1.1 (12) angelegt, ohne Datum; Datum bei Veroeffentlichung | Release |
| 10 | Upload, Einreichung (Archiv 4.1.1 (12) liegt vor) | offen, nur auf Anweisung | Nutzer |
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

### Belegstellen im Code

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

### Geplanter Fix (noch nicht umgesetzt)

- Faktor 1.0 fuer Slots mit `channelOffset != 0` nur dann, wenn das gefundene
  Lautstaerke-Element das Haupt-Element `kAudioObjectPropertyElementMain` ist. Beim
  Kanal-Fallback bekommen weitere Paare wieder `vol` in Software.
- Dazu muss `VolumeTracker` das gefundene Element nach aussen geben (heute `private`).
- Kommentar `FanOutEngine.swift:1415` als Annahme kennzeichnen ("geraeteweit, sofern das
  Geraet Element 0 exponiert; fuer den Kanal-Fallback nicht belegt").
- Unit-Test fuer beide Faelle (Element 0 und Element 1).

### Testplan

Der Fix wird erst nach dem Beta-Test ueber TestFlight entschieden und umgesetzt. Nur der
Beta-Tester (Audio-Melder, CASE-004-B) hat das passende Geraet. Erst wenn sein Befund
vorliegt, ist klar, ob sein Interface Element 0 hat und ob W2 ihn betrifft.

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
- Die Verifikation auf dem Entwickler-Mac (Abschnitt 1) ist erfolgt. Push nur auf Anweisung des
  Nutzers. Eine Bestaetigung durch den UI-Melder ist vor dem Release nicht moeglich und daher keine
  Bedingung (Restrisiko siehe 1b).
- Nur einzeln per Refspec, vorher als Probelauf:
  `git push --dry-run origin refs/heads/fix/tahoe-ui-v4.1.1:refs/heads/fix/tahoe-ui-v4.1.1`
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

- `CHANGELOG.md`: Abschnitt `[4.1.1 (12)], unreleased` (07.12.2026, `8316a52`), Aussagen nach
  Beleglage (gemessen am Entwickler-Mac im aktiven Zustand, durch Unit-Tests abgedeckt, oder nicht
  am Geraet geprueft), Launch-at-Login-Reset als "Changed", W2 als "Known open point". Bei
  Veroeffentlichung datieren.
- `RELEASE_NOTES.md`: Abschnitt "4.1.1 (Build 12), not yet released" angelegt.
- Versionsbump erledigt auf `release/4.1.1` (`76003b7`), Archiv und Preflight siehe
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
