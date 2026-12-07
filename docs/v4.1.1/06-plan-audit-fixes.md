# v4.1.1: Plan Audit-Fixes (Befunde A bis D)

Stand: 2026-12-04
Branch: `fix/tahoe-ui-v4.1.1` (HEAD `ae472c5`), Arbeitsbaum mit uncommitteten L1 bis L3.
Bezug: `05-audit-all-skills.md` (W1, W2, CR4 bis CR7, N9/CR1). Log: `07-audit-fixes-log.md`.
Selbst-Pruefung: `08-self-audit-2.md`.

Regeln: keine Commits, kein amend, kein rebase, kein Push, kein Tag, kein Versionsbump.
Index bleibt unveraendert. L1 bis L3 bleiben erhalten (ausser der Support-Pille, Befund D).
Nicht im Umfang: CR3 (FanOutEngine, VolumeTracker), CASE-004-B-Branch, Audio-Code,
Waveform-Strichbreite (CR8), `ARCHITECTURE.md`, uebrige Nits.

## Ist-Stand (verifiziert)

| Punkt | Beleg |
|---|---|
| Tag `v4.1` existiert | `git tag -l` zeigt `v4.0.0`, `v4.0.1`, `v4.1` |
| `AddDeviceRow` gegen `v4.1` | `git diff v4.1 -- DeviceCardView.swift`: einziger Hunk `@@ -386,18 +386,26 @@` in `AddDeviceRow`, sonst identisch |
| Herkunft des Hunks | `git show d093f30`: genau diese Zeilen (Kommentar :389-391, Label-`.frame(..., alignment: .leading)`, `Spacer()` entfernt, `.menuIndicator(.hidden)`, Kommentar und `.frame(maxWidth: .infinity)` am Menu). Die einzige weitere Zeile im Verlauf (`.frame(maxWidth: .infinity)` im Label aus `bbc34d2`) hat `d093f30` schon wieder entfernt |
| Commit-Zweck | Nachricht `d093f30`: "Closes Bug 1b (UI reporter, Tahoe 26.7.3)" |
| V2-Logik | Menue-Inhalt (Haken per deaktiviertem Toggle, Hinweis `AddDeviceMenuModel.allAddedNotice`) ist von `d093f30` unberuehrt (nur Label und Menu-Modifier geaendert) |
| Reddit-Block | `docs/v4.1/README.md:258-263` (Ueberschrift plus 4 Zeilen plus Leerzeile), Teil des uncommitteten Zusatzblocks (`git diff`: +52 Zeilen ab :213) |
| Marketing-Ablage | `git check-ignore -v docs/marketing/x.md` -> `.gitignore:79:docs/marketing/` |
| Personendaten | `git grep --untracked -i -w`: `00-overview.md:20` (Name, E-Mail, Ort), `:46` (Name, E-Mail), `01-bug1b-fix-log.md:11` (Name, E-Mail); dazu Nachname in `FanOutEngine.swift:592, :1414` und `VolumeScalingTests.swift:47` (ausser Umfang, siehe C4) |
| Case-IDs | Audio-Melder: `CASE-004-B` (`feedback/CASE-004-B_*.md`, `00-overview.md:18`). UI-Melder: keine Case-ID in `feedback/README.md` oder `docs/support/` gefunden |
| Support-Pille | `RoutingControls.swift:330-337`: Icon und Text wechseln mit `showTipJar`, Breite folgt dem Inhalt |
| Baseline | `swift test`: 77 swift-testing in 12 Suites, 133 XCTest, gruen. `xcodebuild build` Debug ohne Signierung: SUCCEEDED, 0 Warnungen |

## Reihenfolge

A, D, B, C. Nach A und nach D: Build plus `swift test` plus `xcodebuild test`. Nach B und C
(nur Doku): Grep-Belege, Build und Tests einmal am Ende.

## Befund A: AddDeviceRow auf V2-Stand von `v4.1`

| Nr | Schritt |
|---|---|
| A1 | `DeviceCardView.swift`, `AddDeviceRow.body`, Bereich `} label: {` bis Ende `body` (ca. :388-410): die von `d093f30` stammenden Zeilen zuruecknehmen, Stand `git show v4.1:...` :388-401: `Spacer()` im Label-HStack wieder rein, Label-`.frame(maxWidth: .infinity, alignment: .leading)` raus, `.menuIndicator(.hidden)` raus, `.frame(maxWidth: .infinity)` am Menu raus, beide widerspruechlichen Kommentare raus |
| A2 | Statt der Kommentare ein kurzer, nicht widerspruechlicher Kommentar: Pfeil (Menue-Indikator) bleibt sichtbar laut Entscheidung C3 mit V2; Bug 1b lag im Footer, nicht hier. Einzige Abweichung von `v4.1` in der Datei |
| A3 | Entscheidung zu eigenstaendig sinnvollen Teilen von `d093f30`: keiner behalten. Begruendung: Die Linksbuendigkeit ist in `v4.1` ueber `Spacer()` gegeben und wurde in C3 mit V2 am Geraet abgenommen; die Behauptung "Spacer wird ignoriert" ist unbelegt (gehoerte zur widerlegten 1b-Hypothese). `.menuIndicator(.hidden)` aendert sichtbar die abgenommene Oberflaeche |

Akzeptanz: `git diff v4.1 -- v4/AudioRouterNow4/UI/DeviceCardView.swift` zeigt nur den
Kommentar aus A2. V2 im Code belegt: Toggle mit `.disabled(true)` (Haken, ausgegraut),
`allAddedNotice` deaktiviert, kein `menuIndicator`. Build und Tests gruen (77 plus 133).
Risiko: Falls `.borderlessButton` am Geraet doch zentriert, waere "Add device" mittig. Das
war 4.1-Zustand und abgenommen; Pruefpunkt am Geraet. Rollback: `git diff` des Bereichs
rueckwaerts bzw. Zeilen aus `git show d093f30` wieder einsetzen.

## Befund D: Support-Pille mit stabiler Breite

| Nr | Schritt |
|---|---|
| D1 | `PanelLayout.swift`: neuer generischer Baustein `WidthReservingStack<Content, Reserve>` (ZStack: alle Reserve-Varianten unsichtbar per `.hidden()` und `.accessibilityHidden(true)`, sichtbarer Inhalt darueber). Breite = breiteste Variante, automatisch fuer jede Lokalisierung, kein fest eingetragenes Wort |
| D2 | `RoutingControls.swift`, `supportPill`: Inhalt (Icon plus Text) in eine Funktion `supportPillContent(open:)` ziehen, Label = `WidthReservingStack { supportPillContent(open: showTipJar) } reserving: { supportPillContent(open: false); supportPillContent(open: true) }`. Reserviert auch die Icon-Breite (Herz gegen X). `tracked(.support, ...)`, `.accessibilityLabel`, Farben, Hover-Fuellung, `.contentShape(Capsule())` bleiben am selben Platz |
| D3 | Test in `PanelLayoutTests.swift`: Nachbildung der Pille (gleiche Symbole, Schriften, Padding) mit dem echten `WidthReservingStack`; Idealbreite offen gleich geschlossen; Gegenprobe ohne Baustein: Breiten verschieden; Lokalisierungsfall (laengeres zweites Wort bestimmt die Breite). Das echte `FooterRow` ist im Paket nicht testbar (braucht `EngineController`, Begruendung wie `PanelLayoutTests`-Kopf) |

Akzeptanz: Tests gruen, neue Tests zaehlen mit (erwartet 77 + 3 = 80 swift-testing, 133
XCTest). Variante A passt weiter (Test `idealWidthOfRegularRowFitsBudget`; Nachbildung im
Footer-Test bleibt "Support", das breitere Wort, Breite unveraendert).
Risiko: Pille im Zustand "Close" etwas breiter als vorher (Inhalt zentriert in der
"Support"-Breite). VoiceOver: unsichtbare Varianten sind ausgeblendet, Label explizit.
Rollback: `supportPill` aus Diff rueckwaerts, Baustein loeschen.

## Befund B: Reddit-Block aus der README

| Nr | Schritt |
|---|---|
| B1 | Block `docs/v4.1/README.md:258-263` unveraendert nach `docs/marketing/outreach-4.1/reddit-kommentar-notiz-2026-11-27.md` kopieren (Kopfzeile mit Herkunft) |
| B2 | Block samt einer Leerzeile aus der README entfernen; uebrige 46 Zusatzzeilen unangetastet |
| B3 | `git check-ignore -v` auf die neue Datei; Pruefung "nicht gepusht" (:251) nur im Bericht |

Akzeptanz: `git diff docs/v4.1/README.md` zeigt +46 statt +52, kein "Reddit". Rollback: Block zurueckkopieren.

## Befund C: Personendaten

| Nr | Schritt |
|---|---|
| C1 | `00-overview.md:20` -> `**Reporter:** CASE-004-B (Feedback-Akte lokal, siehe unten)` |
| C2 | `00-overview.md:46` und `01-bug1b-fix-log.md:11` -> `**Reporter:** UI-Melder (keine Case-ID vergeben, Kontaktdaten nur in der lokalen Support-Ablage)` |
| C3 | Nachgrep (`git grep --untracked -i -w`, `grep -r` ueber nicht ignorierte Dateien, E-Mail-Muster in `docs/` und `v4/`) |
| C4 | `FanOutEngine.swift:592, :1414`, `VolumeScalingTests.swift:47` (Nachname): NICHT aendern, Auftrag schliesst FanOutEngine/Audio-Code aus; im Bericht als offen fuehren |
| C5 | Commits mit den Daten per `git log --all -S` und `--grep` dokumentieren, keine Historie aendern |

Vornamen allein (Branchname `fix/tahoe-ui-v4.1.1`, Commit-Nachrichten, damals auch Vornamen in der
Doku) bleiben: Branchname und Historie sind ausser Auftrag; im Bericht vermerkt.
Rollback: Zeilen aus `git diff` zurueck.

## Testplan

| Zeitpunkt | Build | swift test | xcodebuild test |
|---|---|---|---|
| Baseline | ok, 0 Warnungen | 77 / 133 | (im Audit gruen) |
| nach A | erwartet ok | 77 / 133 | gruen |
| nach D | erwartet ok | 80 / 133 | gruen |
| Ende (nach B, C, Selbst-Pruefung) | erwartet ok | 80 / 133 | gruen |

Kommandos: `swift test --package-path v4/AudioRouterKit --scratch-path <scratchpad>`;
`xcodebuild -project v4/AudioRouterNow4.xcodeproj -scheme AudioRouterNow4 -configuration Debug
-destination 'platform=macOS' -derivedDataPath <scratchpad> CODE_SIGNING_ALLOWED=NO build|test`.

## Verifikation am Geraet (nicht headless pruefbar)

1. "Add device" (aktiv, mindestens ein Geraet): Pfeil sichtbar, Text linksbuendig, gestrichelter Rahmen volle Breite.
2. Menue: hinzugefuegte Paare mit Haken und ausgegraut; alle Paare hinzugefuegt: nur "All outputs are added." (deaktiviert).
3. Support-Pille: Breite beim Oeffnen und Schliessen des Tip Jar gleich, Footer springt nicht; Hover-Bubble ueber der Pille; VoiceOver liest "Support the developer" bzw. "Hide support", nichts doppelt.
4. Alle Punkte aus `05`, Abschnitt 9, bleiben offen.
