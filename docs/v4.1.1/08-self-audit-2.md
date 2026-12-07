# v4.1.1: Selbst-Pruefung der Audit-Fixes (A bis D)

Stand: 2026-12-04
Gegenstand: Arbeitsbaum nach `07-audit-fixes-log.md`. Selbst-Pruefung des Umsetzers, kein
unabhaengiger Audit (der steht laut Projektablauf noch aus).

## Gepruefte Punkte

| Punkt | Pruefung | Ergebnis |
|---|---|---|
| Nur beabsichtigte Dateien | `git status --short` | geaendert gegen den Stand vor diesem Auftrag: `DeviceCardView.swift`, `RoutingControls.swift`, `PanelLayout.swift`, `PanelLayoutTests.swift`, `docs/v4.1/README.md`, `00-overview.md`, `01-bug1b-fix-log.md`; neu: `06`, `07`, `08`, Marketing-Notiz (gitignoriert). `.serena/` unberuehrt |
| Index | `git diff --cached --quiet` | leer, nichts gestaged |
| L1 bis L3 unberuehrt | HEAD per `git archive` in den Scratchpad, `L3-cumulative-L1-L2-L3.patch` (liegt außerhalb des Repos) angewandt, `diff -u` gegen Arbeitsbaum | `MenuBarView.swift`, `project.pbxproj`: 0 Unterschiede. `RoutingControls.swift`: nur Support-Pille (D). `PanelLayout.swift`: nur Zusatz `WidthReservingStack`, keine entfernte Zeile. `DeviceCardView.swift`: nur `AddDeviceRow` (A). `PanelLayoutTests.swift`: entfernt nur Kopfzeile und Support-Slot der Nachbildung (ersetzt) |
| V2 am Add-device-Menue | Code `DeviceCardView.swift:361-404` | Pfeil: kein `menuIndicator`-Modifier mehr (Systemstandard bei `.borderlessButton` = sichtbar). Haken plus ausgegraut: `Toggle(entry.title, isOn: .constant(true)).disabled(true)` (:378-379). Hinweis: `Button(AddDeviceMenuModel.allAddedNotice) { }.disabled(true)` (:366-367), Text "All outputs are added." (`AddDeviceMenuModel.swift:150`). Linksbuendig: `Spacer()` im Label (:392) wie 4.1 |
| A gegen 4.1 | `git diff v4.1 -- DeviceCardView.swift` | nur 3 Kommentarzeilen |
| D Breite | Tests "Support-Pille mit stabiler Breite" plus Mutationsprobe | gleiche Breite belegt, Mutation erkannt |
| D Accessibility | Code | Reserve per `.hidden()` und `.accessibilityHidden(true)`; Button-Label bleibt explizit ("Support the developer" / "Hide support") |
| D Hover-Anker | Code | `tracked(.support, ...)` umschliesst weiter den ganzen Button; Breite jetzt zustandsunabhaengig, Anker springt nicht mehr |
| Personendaten | `git grep --untracked -i -w` Nachnamen, E-Mail-Teile, Ort; E-Mail-Muster in `docs/` und `v4/` | Doku: 0 Treffer. Rest nur in ausgeschlossenen Audio-Dateien (siehe offen) |
| Debug-Reste | grep `print(`, `.border(` in hinzugefuegten Zeilen | keine |
| Schreibstil | grep " — " und " -- " in neuen Zeilen und Dateien | kein Gedankenstrich; einzige Treffer sind Git-Syntax `git diff v4.1 -- <datei>` in `06`, `07`, `08` |
| Build/Tests Ende | `verify.sh final` | Build SUCCEEDED, 0 Warnungen; `swift test` 81 in 13 Suites plus 133 XCTest; `xcodebuild test` SUCCEEDED 81 / 133 |

## Eigene Befunde

- **E1 (Doku, behoben):** Zeilenangaben im Log `07` zuerst geschaetzt ("ca."), gegen den Code
  geprueft und korrigiert.
- **E2 (Doku, belassen):** Plan `06` erwartete +46 README-Zeilen und 80 swift-testing; tatsaechlich
  +45 (Block 6 Zeilen plus Leerzeile) und 81 (4 neue Tests statt 3, Footer-Test zusaetzlich).
  Plan bleibt als Planstand, Log `07` nennt die Ist-Zahlen.
- **N1 (bewusst):** Die Pille ist im Zustand "Close" jetzt so breit wie "Support" (Inhalt
  zentriert). Gewollte Folge der stabilen Breite.
- **N2 (bewusst):** Tests nutzen eine Nachbildung der Pille; bei Aenderung von
  `supportPillContent` mitziehen (Hinweis im Testkopf gilt).
- **N3 (bewusst):** Der neue Kommentar in `DeviceCardView.swift:399-401` nennt
  `.menuIndicator(.hidden)` als Negativbeispiel, damit der Workaround nicht erneut eingebaut wird.

Keine Befunde ab Schwere mittel.

## Offen

1. Nachname CASE-004-B in `FanOutEngine.swift:592, :1414` und `VolumeScalingTests.swift:47`
   (Auftrag schliesst FanOutEngine/Audio aus). Nutzerentscheid.
2. Historie: `ae472c5` (E-Mail, Name), `c1150cc` (Nachname); Bereinigung nur per Nutzerentscheid.
3. Vornamen in Branchname und Commit-Nachrichten.
4. README "noch nicht gepusht" (:251) nach lokalem Tracking-Stand veraltet, nicht geaendert.

## Nur am Geraet pruefbar

1. "Add device": Pfeil sichtbar, Text linksbuendig, Rahmen volle Breite (wie 4.1).
2. Menue: Haken und ausgegraut bei hinzugefuegten Paaren; "All outputs are added." wenn alle hinzugefuegt.
3. Tip Jar oeffnen und schliessen: Pille gleich breit, Footer springt nicht, Hover-Bubble ueber der Pille korrekt.
4. VoiceOver auf der Pille: genau eine Ansage, keine versteckten Woerter.
5. Uebrige Punkte aus `05`, Abschnitt 9.
