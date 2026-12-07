# Bug 1b: Implementierungslog Footer-Layout (L1, L2, L3)

Stand: 2026-12-04
Branch: `fix/tahoe-ui-v4.1.1`, Ausgangspunkt HEAD `ae472c5`
Plan: `02-plan-footer-layout.md`. Selbst-Audit: `04-self-audit.md`.
Keine Commits, kein Push, kein Tag, kein Versionsbump (Auftrag).

Kommandos (alle Stufen gleich):

- Build: `DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer xcodebuild -project
  v4/AudioRouterNow4.xcodeproj -scheme AudioRouterNow4 -configuration Debug
  -destination 'platform=macOS' CODE_SIGNING_ALLOWED=NO CODE_SIGN_IDENTITY="" build`
  (abgeleitete Daten im Scratchpad, keine Team ID, keine versionierte Datei geaendert)
- Tests: `v4/scripts/test.sh` (SwiftPM, swift-testing plus XCTest)

## Ergebnisse je Stufe

| Stufe | Build | swift-testing | XCTest |
|---|---|---|---|
| Baseline (vor Aenderungen) | ok | 67 in 10 Suites, gruen | 133, gruen |
| L1 | ok | 67 in 10 Suites, gruen | 133, gruen |
| L2 | ok | 71 in 11 Suites, gruen (+4) | 133, gruen |
| L3 | ok | 77 in 12 Suites, gruen (+6) | 133, gruen |
| nach Selbst-Audit | ok | 77 in 12 Suites, gruen | 133, gruen |

Zusaetzlich nach L3: `xcodebuild test` ueber das Scheme (Xcode-Test-Target
`AudioRouterKitTests`): TEST SUCCEEDED, 77 swift-testing gruen.

---

## Vorab: Ursache gemessen

Nachbildung des Footers (Scratchpad, Kopie in `evidence/probe-footer-replica.swift`):
Idealbreite 316 pt statt hoechstens 292 pt; Panel-Kind bei x = -12 pt.
Deckt sich mit den Pixeln des UI-Melders (Versatz 9,5 pt, abweichende Metrik). Details:
`02-plan-footer-layout.md`, Abschnitt (a).

---

## L1: Footer schrumpffaehig, Rueckbau

Geaendert:

- `v4/AudioRouterNow4/UI/RoutingControls.swift`: Reihe `HStack(spacing: 6)`
  (vorher 10); Launch-Toggle ohne `fixedSize`, `.minimumScaleFactor(0.75)` (vorher
  0.8, wegen `fixedSize` wirkungslos), Prioritaet Standard 0; Support-Pille und Quit
  `.layoutPriority(1)`; `Spacer(minLength: 4)`; `.frame(maxWidth: .infinity)`.
- `v4/AudioRouterNow4/MenuBarView.swift`: `.background(ScrollViewFixer())`,
  Kommentarblock (frueher `:94-109`) und `.scrollIndicators(.never)` entfernt, kurzer
  Verweiskommentar ergaenzt.
- `v4/AudioRouterNow4/UI/ScrollViewFixer.swift`: geloescht (Versuch 4).
- `v4/AudioRouterNow4.xcodeproj/project.pbxproj`: die vier ScrollViewFixer-Zeilen
  entfernt (spaeter von `scripts/xcodegen.sh` identisch bestaetigt).
- `v4/AudioRouterNow4/UI/DeviceCardView.swift`: `.frame(maxWidth: .infinity)` an
  `pairRow` entfernt (Versuch aus `bbc34d2`; das Label-HStack enthaelt `Spacer()` und
  fuellt die Breite ohnehin).

Begruendung je Rueckbau (Fix-Log `01-bug1b-fix-log.md`):

| Rest | Fix-Log | Entscheidung |
|---|---|---|
| ScrollViewFixer | Versuch 4: "Problem bleibt" | entfernt, Annahme (Scroller-Platz) widerlegt |
| `.scrollIndicators(.never)` | Versuch 1/2: "Problem bleibt" | entfernt, siehe Plan (b): einziger Zweck war 1b; C3 mit V2 wurde mit sichtbarem Scroller abgenommen |
| `.contentMargins` | Versuch 3: "Problem bleibt" | stand seit `4bd58cd` nicht mehr im Code, Kommentar entfernt |
| `pairRow`-Rahmen | Commit `bbc34d2` (1b) | entfernt, ohne Wirkung |
| `AddDeviceRow` (`d093f30`) | eigene Ursache | bleibt |

Messung (Nachbildung, `evidence/probe-L1-footer-replica.txt`):

| Footer | Idealbreite | bei 292 | bei 240 | bei 200 |
|---|---|---|---|---|
| alt (4.1) | 316 | 316 | 316 | 316 |
| L1 (Abstand 6) | 288 | 292 | 240 | 204 |
| L1 mit Abstand 10 | 312 | 292 | 240 | 228 |

Der alte Footer ignoriert jeden Vorschlag; L1 folgt ihm bis ca. 204 pt. Abstand 10
haette eine Idealbreite ueber 292 pt, daher nicht als Variante A in L2.

Patch: `L1-footer-shrink.patch` (liegt außerhalb des Repos).

---

## L2: ViewThatFits mit drei Varianten

Geaendert/neu:

- NEU `v4/AudioRouterKit/Sources/AudioRouterKit/PanelLayout.swift`:
  `FooterRowStyle` (`.regular` 6/4, `.compact` 4/2, `rowGap` 6) und
  `FooterArrangement<Launch, Support, Icons, Quit>` mit
  `ViewThatFits(in: .horizontal)`: A eine Reihe regular, B eine Reihe compact,
  C zwei Reihen (oben Launch links, Support rechts; unten Lock, Exclusive, Bug, Quit
  rechtsbuendig). Eine parametrisierte Funktion `singleRow(_:)`, Slots einmal
  gespeichert, keine Duplikation.
- `RoutingControls.swift`: `footerControls` uebergibt die Teil-Views als Slots;
  `launchToggle` und `quitButton` aus der Reihe extrahiert (Code unveraendert
  verschoben). `.coordinateSpace`, Hover-Bubble, Breitenmessung und
  `onPreferenceChange` bleiben am aeusseren Container und gelten fuer jede Variante;
  `tracked(...)` haengt weiter an jedem einzelnen Element.
- NEU `v4/AudioRouterKit/Tests/AudioRouterKitTests/PanelLayoutTests.swift`, Suite
  "PanelLayout: FooterArrangement" (4 Tests, einer mit 5 Faellen).
- `project.pbxproj` per `v4/scripts/xcodegen.sh` regeneriert. Diff gegen HEAD:
  ScrollViewFixer raus, PanelLayoutTests rein, sonst nichts (keine Signierung).

Warum im Paket: einziges Test-Target; die App-Views brauchen `EngineController`, der
beim Erzeugen Login-Item- und Audio-Seiteneffekte hat. Der Container kennt weder
Controller noch Texte.

Mutationsprobe: `FooterRowStyle.regular` testweise auf 10/8 gesetzt, der Test
"Idealbreite der einzeiligen Variante ... hoechstens 292 pt" schlaegt fehl; danach
wiederhergestellt. Die Tests erkennen also den alten Zustand.

Patch: `L2-cumulative-L1-L2.patch` (L1 plus L2, liegt außerhalb des Repos).

---

## L3: PanelColumn als Schutz

Geaendert:

- `PanelLayout.swift`: `PanelMetrics` (width 320, contentInset 14, contentWidth
  abgeleitet 292) und `PanelColumn: Layout` (Breite fest, Kinder bekommen
  `width x nil`, Hoehe = Summe, Platzierung links oben mit konkreter Hoehe, Abstand 0).
- `MenuBarView.swift`: `PanelColumn { ... }` statt `VStack(alignment: .leading,
  spacing: 0)`; `.frame(width: 320)` entfernt; `.fixedSize(horizontal: false,
  vertical: true)` bleibt; Footer-Padding `PanelMetrics.contentInset`.
- `PanelLayoutTests.swift`: Suite "PanelLayout: PanelColumn" (6 Tests, einer mit
  2 Faellen).

Entscheidung L3 statt Fallback: Alle Interaktionen sind per Test belegt und
gleichwertig zum alten Aufbau:

| Pruefung | Ergebnis |
|---|---|
| Breite mit normalem, 400-pt-Kind und Footer bei 22 pt | exakt 320 pt |
| Pixel (`ImageRenderer`, Skalierung 2), Geschwister neben 400-pt-Kind | 28 px links, 28 px rechts |
| Gegenprobe alter Aufbau | links kein Rand, rechts mindestens 80 px mehr |
| Hoehe 10 + 20 + 30 | 60 pt |
| ScrollView `maxHeight: 400` mit 3 und 45 Zeilen plus 50 pt | 140 bzw. 450 pt, identisch mit VStack plus frame |
| Divider in PanelColumn | horizontal, 320 pt breit |

Der Fallback (`VStack` plus `frame` plus Footer-`maxWidth`) war nicht noetig.

Patch: `L3-cumulative-L1-L2-L3.patch` (Gesamtstand, liegt außerhalb des Repos).

---

## Belege vorher/nachher (Panel-Rendering, echte Steuerelemente)

Skript `evidence/render-before-after.swift` (kompiliert mit dem echten
`PanelLayout.swift`), Bilder `evidence/before-font*.png`, `evidence/after-font*.png`,
Zahlen `evidence/measurements.txt`. Gruen = 320 pt fester Header (wie Waveform),
Blau = Card mit 14 pt Innenabstand, darunter der Footer. Retina 2x, 640 px Breite.

| Fall | Header Rand links/rechts | Card Rand links/rechts | Footer |
|---|---|---|---|
| vorher, 11 pt | 0 / 24 px | 4 / 52 px | Checkbox links abgeschnitten |
| nachher, 11 pt | 0 / 0 px | 28 / 28 px | eine Reihe |
| vorher, 15 pt | 0 / 90 px | 0 / 118 px | stark verschoben |
| nachher, 15 pt | 0 / 0 px | 28 / 28 px | zwei Reihen |
| vorher, 18 pt | 0 / 139 px | 0 / 167 px | stark verschoben |
| nachher, 18 pt | 0 / 0 px | 28 / 28 px | zwei Reihen |

Vorher bei 11 pt entspricht dem Muster aus dem Screenshot des UI-Melders (dort 18 px Streifen,
Cards 8 / 47 px; Differenz durch Metrik). Uebertragen auf seine Screenshot-
Koordinaten (Panel ab 47 px) ergibt "nachher": Waveform 47 bis 685 px, Cards 75 bis
657 px.

---

## Nebenbei festgestellt (nicht geaendert)

- Vor Beginn bereits geaendert bzw. ungetrackt, nicht von mir: `docs/v4.1/README.md`
  (geaendert), `docs/v4.1.1/00-overview.md` und `.serena/` (ungetrackt).
- Die Doku nennt 60 plus 129 Tests; tatsaechlich 67 plus 133 vor Beginn.
