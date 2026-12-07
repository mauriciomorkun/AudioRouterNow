# Bug 1b: Selbst-Audit Footer-Layout (Opus)

Stand: 2026-12-04
Gegenstand: vollstaendiger `git diff` (Arbeitsverzeichnis gegen HEAD `ae472c5`)
plus die zwei neuen Dateien im Paket. Plan `02`, Log `03`.

Hinweis zur Unabhaengigkeit: Dies ist ein Selbst-Audit des Umsetzers. Der
Projektablauf (`.claude/CLAUDE.md`, "Update-Ablauf") verlangt zusaetzlich einen
eigenstaendigen Audit durch einen getrennten Agenten. Der steht noch aus.

## Gepruefter Umfang

| Datei | Art |
|---|---|
| `v4/AudioRouterKit/Sources/AudioRouterKit/PanelLayout.swift` | neu |
| `v4/AudioRouterKit/Tests/AudioRouterKitTests/PanelLayoutTests.swift` | neu |
| `v4/AudioRouterNow4/MenuBarView.swift` | geaendert |
| `v4/AudioRouterNow4/UI/RoutingControls.swift` | geaendert |
| `v4/AudioRouterNow4/UI/DeviceCardView.swift` | geaendert (1 Zeile) |
| `v4/AudioRouterNow4/UI/ScrollViewFixer.swift` | geloescht |
| `v4/AudioRouterNow4.xcodeproj/project.pbxproj` | 4 Zeilen raus, 4 rein |

Keine Aenderung an Audio-Code, an `project.yml`, an Signierung, Version oder Build-
Nummer. Keine Datei ausserhalb von `~/AudioRouterNow`.

## Pruefpunkte

| Punkt | Ergebnis |
|---|---|
| Plan-Erfuellung L1 | erfuellt (Abstand 6, Toggle ohne fixedSize, 0.75, Prioritaeten, Spacer min 4, maxWidth) |
| Plan-Erfuellung Rueckbau | erfuellt, jede Entscheidung mit Fix-Log belegt (`03`, Tabelle L1) |
| Plan-Erfuellung L2 | erfuellt (3 Varianten, eine parametrisierte Reihe, Slots ohne Duplikation, Anker intakt) |
| Plan-Erfuellung L3 | erfuellt (feste Breite als Konstante, Hoehe intrinsisch, kein `.unspecified`, Fallback unnoetig) |
| Breite | Root exakt 320 pt (Test), Footer meldet nie mehr als vorgeschlagen (Test, 5 Schriften x 4 Breiten) |
| Alignment | leading wie vorher; Pixeltest 28/28 px |
| Mindest-/Idealbreiten | Variante A ideal 288 pt (Nachbildung) <= 292 pt (Test) |
| Hoehe/ScrollView | identisch zum alten Aufbau bei 3 und 45 Zeilen (Test) |
| Start/Stop-Knopf oben | unveraendert drittes Kind ausserhalb der ScrollView |
| Accessibility | Labels und Hints unveraendert (Code nur verschoben, `tracked(...)` an jedem Element); Reihenfolge in allen Varianten Launch, Support, Icons, Quit |
| Guideline 2.4.5(iii) | Launch at Login in allen Varianten sichtbar und bedienbar |
| Lokalisierung | keine Kataloge im Projekt, keine Texte geaendert |
| Tests | 77 swift-testing plus 133 XCTest gruen; `xcodebuild test` gruen |
| Build | Debug ohne Signierung erfolgreich, keine Swift-Warnung |
| Dead Code | keiner in der App; `ScrollViewFixer` vollstaendig entfernt (auch pbxproj) |
| Debug-Reste | keine `print`, keine `.border`, keine Debug-Farben im Produktivcode |
| Schreibstil | kein Em-Dash und kein Doppelbindestrich in neuen Texten (grep) |
| Unbeabsichtigte Dateien | keine; `docs/v4.1/README.md`, `00-overview.md`, `.serena/` waren vorher schon offen |

## Befunde

### Kritisch

Keine.

### Wichtig

- **W1 (behoben):** `MenuBarView.swift`, Kommentar an der ScrollView sprach noch vom
  "Root-VStack", der Root ist jetzt `PanelColumn`. Auf "Root-Container" korrigiert,
  danach Build und Tests erneut gruen (77 plus 133).
- **W2 (behoben):** Zum Erzeugen der Patches mit neuen Dateien war kurz
  `git add -N` (intent-to-add) gesetzt. Wieder entfernt (`git reset` auf die beiden Dateien),
  der Index entspricht HEAD, nichts gestaged.

### Nit (nicht behoben, bewusst)

- **N1:** Die uebrigen `.padding(.horizontal, 14)` in `MenuBarView.swift` und die
  Preview-`frame(width: 320)` in `WaveHeaderView.swift` nutzen noch Literale statt
  `PanelMetrics`. Umstellung waere Scope-Ausweitung auf fremde UI.
- **N2:** `PanelColumn` misst jedes Kind in `sizeThatFits` und in `placeSubviews`.
  SwiftUI cached Kind-Groessen je Vorschlag; ein eigener Layout-Cache waere moeglich,
  bringt bei 6 bis 9 Kindern nichts Messbares.
- **N3:** Die Footer-Tests nutzen eine Nachbildung der Slots. Aendert sich `FooterRow`,
  muss die Nachbildung mitgezogen werden (Hinweis im Testkopf).
- **N4:** Der Ideal-Test hat auf dieser Maschine 4 pt Reserve (288 gegen 292). Eine
  kuenftige macOS-Metrik koennte ihn rot machen, obwohl die App korrekt auf Variante B
  ausweicht. Gewollt als Signal, dass C3 bei Standardschrift nicht mehr einzeilig passt.
- **N5:** In Variante C erscheint die Hover-Bubble ueber der oberen Reihe, auch fuer
  Elemente der unteren Reihe. Bleibt im Panel, kein Clipping.
- **N6:** `AudioRouterKit` importiert erstmals SwiftUI (`PanelLayout.swift`). Begruendet
  mit Testbarkeit, im Dateikopf dokumentiert.
- **N7:** `PanelMetrics.contentWidth` wird nur in den Tests gelesen; in der App ist die
  292-pt-Grenze eine Folge von `width` und `contentInset`. Bewusst so (eine Quelle).
- **N8:** Projektregel "Auto-Commit" (`.claude/CLAUDE.md`) nicht angewendet, weil der
  Auftrag Commits verbietet; entsprechend kein Eintrag in `LAUNCH_EXECUTION.md`.

## Offen fuer den Nutzer

- Visuelle Pruefung am Geraet nach `02`, Abschnitt (f).
- Eigenstaendiger Audit durch getrennten Agenten (Projektablauf).
- Entscheidung ueber Commit/Merge.
