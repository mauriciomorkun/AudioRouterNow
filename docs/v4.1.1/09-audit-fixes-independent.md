# v4.1.1: Unabhaengiger Audit der Audit-Fixes (Befunde A bis D)

Stand: 2026-12-04
Gegenstand: uncommitteter Arbeitsbaum auf `fix/tahoe-ui-v4.1.1` (HEAD `ae472c5`), Runde laut
`06-plan-audit-fixes.md`, `07-audit-fixes-log.md`, Selbst-Pruefung `08-self-audit-2.md`.
Alles am Code und im Git selbst nachgeprueft; nichts im Repo geaendert ausser dieser Datei.
Kein `git add`, kein Commit, Index leer (`git diff --cached`: leer).

## 1. Urteil

| Umfang | Urteil |
|---|---|
| Diese Aenderungsrunde (A bis D) | **Freigabe mit Auflagen** (W1 Personendaten in `02`, N1 bis N5) |
| Gesamtbranch `fix/tahoe-ui-v4.1.1` | **Nicht freigeben vor Geraetepruefung**: Bug 1b am Geraet unbestaetigt, CASE-004-B-Fix mit offener Annahme (W2), Hoerprobe offen |

## 2. Selbst ausgefuehrte Pruefungen

Hinweis: `xcodebuild` braucht `DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer`
(aktives Verzeichnis ist CommandLineTools; ohne die Variable scheitert auch `swift test` mit
`fatalError` beim Testlauf). Abgeleitete Daten nur im Scratchpad.

| Pruefung | Ergebnis |
|---|---|
| `swift test` (v4/AudioRouterKit) | 81 swift-testing in 13 Suites bestanden, 133 XCTest, 0 Fehler |
| `xcodebuild clean build` Debug, ohne Signierung | BUILD SUCCEEDED |
| `xcodebuild test` | TEST SUCCEEDED, 81 swift-testing in 13 Suites plus 133 XCTest |
| Warnungen im Clean-Build | **1 Swift-Warnung**: `FanOutEngine.swift:514` "variable 'allOutputs' was never mutated" (seit `3dc3cfa`, 06.10.2026, also vorbestehend, nicht aus dieser Runde). Dazu der Werkzeughinweis `appintentsmetadataprocessor` |
| L1 bis L3 unveraendert | HEAD per `git archive` in den Scratchpad, `L3-cumulative-L1-L2-L3.patch` (liegt außerhalb des Repos) angewandt, Diff gegen Arbeitsbaum: `MenuBarView.swift`, `project.pbxproj` 0 Unterschiede; `RoutingControls.swift` nur Support-Pille; `PanelLayout.swift` nur Zusatz `WidthReservingStack` (keine entfernte Zeile); `DeviceCardView.swift` nur `AddDeviceRow`; `PanelLayoutTests.swift` nur Kopfzeile und Support-Slot der Nachbildung ersetzt |

## 3. Befunde

### Kritisch

Keine.

### Wichtig

**W1 Personendaten in `docs/v4.1.1/02-plan-footer-layout.md:120`.** Dort stehen Vor- und Nachnamen
zweier Support-Faelle (Klarnamen, inzwischen ersetzt durch Verweis auf `docs/support/`). Datei ungetrackt, nicht ignoriert,
landet beim naechsten Doku-Commit im Repo. Die Selbst-Pruefung meldet "Doku: 0 Treffer", hat aber
nur nach den Namen der beiden v4.1.1-Melder gesucht. Fix: "Faelle aus `docs/support/` (UI-Ueberlauf)"
oder Rollenbezeichnung.

**W2 (Gesamtbranch, nicht diese Runde) `FanOutEngine.swift:1441` (`computeSlotAppliesVol`).** Gefunden
vom Skill `code-review`, von mir am Code bestaetigt: `VolumeTracker.findVolumeElement`
(`VolumeTracker.swift:300-311`) faellt auf Element 1 zurueck, wenn Element 0 keinen `VolumeScalar` hat.
Dann wirkt der Hardware-Pegel moeglicherweise nur auf Kanal 1/2, das zweite Paar bekaeme trotzdem
Faktor 1.0. Szenario: Interface nur mit Kanal-Volumes, Paar 5/6 spielt bei 20 % Systemlautstaerke
voll (laute Fehlerrichtung). Ungeprueft am Geraet. Fix: Faktor 1.0 fuer `channelOffset != 0` nur,
wenn das gefundene Element `kAudioObjectPropertyElementMain` ist; Kommentar :1415 ("GERAETEWEITE")
als Annahme kennzeichnen (Projektregel "Doku-Zusagen nur belegt").

### Nit

- **N1 Tests D teils tautologisch.** `PanelLayoutTests.swift:167` (`closed == open`) gilt per
  Konstruktion, da beide Zustaende dieselbe Reserve tragen. Aussagekraeftig sind :170 (gleich der
  breitesten Variante) und Test 4 (echter `FooterArrangement`). Test 3 (:182-192) wiederholt Test 1
  mit anderem Wort. Grundsaetzlich prueft keine der Pruefungen `RoutingControls.swift` selbst:
  vergaesse die App `supportPillContent(open: true)` in der Reserve, blieben alle Tests gruen.
  Akzeptabel (Begruendung `EngineController`), aber kein Beleg fuer den App-Code.
- **N2 "0 Warnungen" in `07`/`08` ungenau**: nur inkrementell gemessen; Clean-Build zeigt die
  vorbestehende Warnung `FanOutEngine.swift:514`.
- **N3 `docs/v4.1/README.md`, Zusatz "Push-Status" (ca. :251)**: "noch nicht gepusht" ist falsch,
  `git branch -r --contains 82999c3` zeigt `origin/main`, `main == origin/main`. Vor dem Commit
  korrigieren oder streichen. Dazu Grenzfall Marketing: Tracking-Ereignisliste, Hero-Text und der
  Pfad `docs/marketing/video-v2/...` stehen im Zusatz; vorbestehend und schon committet ist
  "Buffer-Kampagne: 11 Posts eingereiht ..." (:209, Commit `f7cb494`). Nach CLAUDE.md
  ("keine Kampagnen-Details in ... oeffentlichen Dateien") pruefen.
- **N4 Pseudonym schwach**: `00-overview.md:48, :86, :92`, Branchname und mehrere
  Code-Kommentare (`WaveformGeometry.swift:121`, `WaveHeaderView.swift:272`) nennen den Vornamen.
  Nur Vornamen, kein Datenschutzverstoss im engeren Sinn, aber die Ersetzung verschleiert nichts.
- **N5 `.serena/` ungetrackt und nicht ignoriert**: Gefahr eines versehentlichen `git add -A`.
  `.gitignore` ergaenzen (Nutzerentscheid).
- **N6 Kommentar `DeviceCardView.swift:399-401`**: verweist auf einen Modifier, der nicht da ist,
  und auf ein Doku-Dokument; eine Zeile genuegt. Kosmetisch.
- **N7 Commit-Hinweis**: `PanelLayout.swift` und `PanelLayoutTests.swift` sind ungetrackt, werden aber
  von `MenuBarView.swift`, `RoutingControls.swift` und `project.pbxproj` gebraucht. Beim Commit
  ausdruecklich mit aufnehmen, sonst bricht der Build.

## 4. Pruefpunkte im Einzelnen

### A Add-device-Menue

- `git diff v4.1 -- v4/AudioRouterNow4/UI/DeviceCardView.swift`: genau +3 Kommentarzeilen, sonst
  identisch mit `v4.1` (auch die in L1 entfernte `.frame(maxWidth: .infinity)` an
  `DeviceSelectionRow` entspricht `v4.1`). Bestaetigt.
- `git show d093f30`: alle Zeilen zurueckgenommen. Eigenstaendig Sinnvolles ging nicht verloren:
  Die Linksbuendigkeit kommt in `v4.1` ueber `Spacer()`, die Begruendung in `d093f30`
  ("Spacer wird ignoriert") ist nirgends belegt. `.menuIndicator(.hidden)` widersprach V2.
- V2 im Code erfuellt: deaktivierter `Toggle(..., isOn: .constant(true)).disabled(true)` (Haken,
  ausgegraut, :378-379), `Button(AddDeviceMenuModel.allAddedNotice).disabled(true)` (:366-367),
  Text "All outputs are added." (`AddDeviceMenuModel.swift:150`), kein `menuIndicator` (Systemstandard,
  Pfeil sichtbar; am Geraet zu bestaetigen).
- Breite: `Spacer()` ist flexibel und meldet keine Idealbreite ueber dem Vorschlag; `AddDeviceRow`
  liegt im gepolsterten Listenbereich innerhalb `PanelColumn`. Keine Regression der Panel-Breite
  ableitbar. Stand `v4.1`, dort am Geraet abgenommen.

### D Support-Pille

- `WidthReservingStack` (`PanelLayout.swift:129-151`): ZStack mit versteckter Reserve, sichtbarer
  Inhalt mittig darueber. Korrekt: `.hidden()` behaelt das Layout, `.accessibilityHidden(true)` ist
  doppelte Absicherung. Keine Layoutschleife (keine Geometrie-Rueckkopplung, keine Preference).
- VoiceOver: Button hat explizites `accessibilityLabel`, Reserve ausgeblendet, also eine Ansage
  (am Geraet bestaetigen). Tooltip und Hover: `tracked(.support, ...)` umschliesst weiter den ganzen
  Button; Anker ist jetzt zustandsunabhaengig. Hover-Flaeche im Zustand "Close" etwas groesser (gewollt).
- `ViewThatFits`: Idealbreite der Pille identisch in beiden Zustaenden (gemessen per Test bei 11, 13,
  15 pt und Footer bei 11 bis 18 pt mit 292/260/220 pt), also kein Variantenwechsel beim Oeffnen.
  Variante A bei 11 pt weiter innerhalb 292 pt (`idealWidthOfRegularRowFitsBudget` gruen mit
  reservierter Pille). Die bekannte knappe Reserve (ca. 288 von 292 pt, aus L1) bleibt eine
  schriftabhaengige Schwelle, nicht aus dieser Runde.
- Lokalisierung: Breite folgt automatisch dem laengeren Wort; Strings sind weiter `Text("...")`
  (lokalisierbar).
- Die bereits vorher bestehende Struktur, dass `ViewThatFits` die Slots dreifach instanziiert
  (moegliche doppelte Preference-Quellen fuer den Hover-Anker), stammt aus L2, nicht aus D; nur am
  Geraet pruefbar (Hover in Variante A, VoiceOver-Rotor).

### B Marketing

- `grep -i reddit docs/v4.1/README.md`: 0 Treffer. Uebriger Zusatz (+45 Zeilen) unberuehrt.
- `docs/marketing/outreach-4.1/reddit-kommentar-notiz-2026-11-27.md`: `git check-ignore -v` liefert
  `.gitignore:79:docs/marketing/`. Inhalt: Herkunftskommentar plus der Block. Wortgleichheit mit
  dem Original nicht nachpruefbar (Original war nie committet); Inhalt passt zum Zitat in `05:77`.

### C Personendaten

- `git grep --untracked` (nicht ignoriert) auf Nachnamen, E-Mail-Teile, Ort, Domains gaengiger Mail-Anbieter:
  Treffer nur in `FanOutEngine.swift:592, :1414` (Vorname auf :1413), `VolumeScalingTests.swift:47`
  (dazu Vorname in :69 und im damaligen Testnamen, inzwischen umbenannt in
  `testAnalogAndSpdifPairsOnSameInterfaceBothSkipVolume`) und eine
  fremde Lizenz-Adresse in `legacy-v3/vendor/Sparkle/LICENSE`. Zusaetzlich W1.
- Historie bestaetigt: Nachname nur in `c1150cc`; E-Mail und Nachname des zweiten Melders nur in
  `ae472c5`; E-Mail/Ort von CASE-004-B in keinem Commit. Beide Commits auf keinem Remote-Branch
  (`git branch -r --contains`: leer), also nicht veroeffentlicht.
- `CASE-004-B` gehoert zum Fall: `feedback/CASE-004-B_*.md`
  (gitignoriert, Reporterzeile stimmt). "UI-Melder" sachlich korrekt, keine Case-ID vorhanden.
- **Empfehlung (nicht geaendert):** Da `c1150cc` und `ae472c5` noch lokal sind, vor dem ersten Push
  die Namen aus Code-Kommentaren und Testnamen entfernen (Ersatz "CASE-004-B"), idealerweise per
  neuem Commit auf dem CASE-004-B-Branch und, falls die Historie sauber sein soll, vor dem Push per
  interaktivem Umschreiben durch den Nutzer. Die Fallakte bleibt lokal die Quelle.

### Allgemein

- Geaenderte Dateien entsprechen dem Plan (plus L1 bis L3). Index leer. Keine Debug-Reste im
  Produktcode (`print` nur in `docs/v4.1.1/evidence/*.swift`, Probe-Skripte).
- Schreibstil: kein " — " und kein " -- " als Gedankenstrich in neuen Kommentaren und Doku; einzige
  Treffer zitieren die Regel selbst oder sind Git-Syntax.

## 5. Skills

| Skill | Ergebnis |
|---|---|
| `code-review high` (Bericht) | lief, pruefte den Gesamtbranch gegen `origin/HEAD` plus Arbeitsbaum. Uebernommen: W2, N7; Hinweise zu Waveform (+2-Spalte, Testkopien) gehoeren zu frueheren Runden |
| `ponytail-review` | lief: Kuerzungen moeglich (`FooterRowStyle` als oeffentlicher Typ, ungenutzter `PanelColumn(width:)`, Test 3 doppelt, Kommentar :399-401); keine Pflicht |
| `sc:analyze` (quality) | lief, statische Pruefung der vier Dateien, Befunde in Abschnitt 3 |
| `security-review` | **fehlgeschlagen**: Arbeitsverzeichnis der Sitzung (`/Users/mauriciomorkun`) ist kein Git-Repo |

## 6. Abgleich mit `08-self-audit-2.md`

- Zustimmung: A (Diff gegen `v4.1`), L1 bis L3 unveraendert, Index leer, Testzahlen 81 plus 133,
  Historienangaben `ae472c5`/`c1150cc`, CASE-004-B, Marketing-Ablage.
- Widerspruch: "Personendaten Doku 0 Treffer" (W1); "0 Warnungen" (N2, Clean-Build).
- Uebersehen: W2 (Gesamtbranch), N3 Push-Status (dort als offen erwaehnt, aber nicht als Fehler vor
  Commit), N5 `.serena/`, Aussagekraft der Tests (N1).

## 7. Nur am Geraet pruefbar

1. "Add device": Pfeil sichtbar, Text linksbuendig, gestrichelter Rahmen volle Breite.
2. Menue: Haken und ausgegraut; "All outputs are added." bei allen Paaren.
3. Tip Jar auf und zu: Pille gleich breit, Footer springt nicht, Bubble ueber der Pille.
4. VoiceOver: Pille genau eine Ansage; Footer-Elemente nicht mehrfach (ViewThatFits).
5. Bug 1b selbst (Ränder symmetrisch auf macOS 26.7.3), Schwelle Variante A/B bei groesserer Schrift.
6. CASE-004-B: Hoerprobe zwei Paare auf einer Soundkarte; zusaetzlich ein Geraet ohne Element-0-Volume (W2).
