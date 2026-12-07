# Bug 1b: Plan Footer-Layout (L1, L2, L3)

Stand: 2026-12-04
Branch: `fix/tahoe-ui-v4.1.1` (HEAD `ae472c5`)
Bezug: `01-bug1b-fix-log.md` (Versuche 1 bis 8), Umsetzung in `03-implementation-log.md`,
Selbst-Audit in `04-self-audit.md`.

Regeln fuer diese Arbeit: keine Commits, kein Push, kein Tag, kein Versionsbump,
kein Merge. Nur Dateien unter `~/AudioRouterNow`. Kein Audio-Code, kein
CASE-004-B-Branch, keine fremde UI.

Hinweis zur Projektregel "Auto-Commit" in `.claude/CLAUDE.md`: Der Auftrag
verbietet Commits ausdruecklich. Der Auftrag hat Vorrang, es entstehen nur
Patchdateien als Checkpoints (liegen außerhalb des Repos, nicht versioniert).

---

## (a) Ist-Analyse (verifiziert am Code, HEAD `ae472c5`)

### Zeilen

| Ort | Datei:Zeile | Befund |
|---|---|---|
| Root-Container | `v4/AudioRouterNow4/MenuBarView.swift:33` | `VStack(alignment: .leading, spacing: 0)` |
| Breite | `MenuBarView.swift:125` | `.frame(width: 320)` |
| Hoehe | `MenuBarView.swift:128` | `.fixedSize(horizontal: false, vertical: true)` |
| ScrollView | `MenuBarView.swift:89-93` | `ScrollView(.vertical)`, `.frame(maxHeight: 400)` |
| Versuch 4 | `MenuBarView.swift:91` | `.background(ScrollViewFixer())` |
| Versuch 4 Kommentar | `MenuBarView.swift:94-109` | Begruendung mit Scroller-Platz (falsche Ursache) |
| Versuch 2 | `MenuBarView.swift:110` | `.scrollIndicators(.never)` |
| Versuch 3 | (entfernt) | `.contentMargins` steht seit `4bd58cd` nicht mehr im Code, nur noch im Kommentar `:101` |
| Footer | `MenuBarView.swift:122-123` | `FooterRow().padding(14)`, also 320 - 28 = 292 pt verfuegbar |
| FooterRow | `v4/AudioRouterNow4/UI/RoutingControls.swift:197-479` | Struktur, Hover-Bubble, `tracked(...)` |
| Reihe | `RoutingControls.swift:252` | `HStack(spacing: 10)`, 7 Kinder, 6 Abstaende = 60 pt |
| Launch-Toggle | `RoutingControls.swift:260-273` | `.minimumScaleFactor(0.8)` `:272`, `.fixedSize(horizontal: true, ...)` `:273` |
| Spacer | `RoutingControls.swift:278` | `Spacer()` (Mindestlaenge Systemvorgabe) |
| Quit | `RoutingControls.swift:287-291` | `.fixedSize(horizontal: true, ...)` `:290` |
| Support-Wort | `RoutingControls.swift:313` | `.fixedSize(horizontal: true, ...)` |
| Koordinatenraum | `RoutingControls.swift:236`, `:454` | `.coordinateSpace(name: "arn.footer.row")` |
| Versuch 1b-Rest | `v4/AudioRouterNow4/UI/DeviceCardView.swift:337` | `.frame(maxWidth: .infinity)` an `pairRow` (Commit `bbc34d2`) |
| Versuch 4 Datei | `v4/AudioRouterNow4/UI/ScrollViewFixer.swift` | 59 Zeilen, `NSViewRepresentable` |
| Versuch 4 Projekt | `v4/AudioRouterNow4.xcodeproj/project.pbxproj:39, :69, :208, :322` | Build-File, File-Ref, Gruppe, Sources-Phase |

`project.yml` listet keine Einzeldateien (Ordner-Quellen), Tests referenzieren
`ScrollViewFixer` nicht. Deployment Target: macOS 14.4 (`v4/project.yml`
`options.deploymentTarget`, `AudioRouterKit/Package.swift` `platforms`). Damit sind
`ViewThatFits` (ab macOS 13) und das `Layout`-Protokoll (ab macOS 13) verfuegbar.

### Mechanik des Fehlers

1. `.frame(width: 320)` schlaegt dem VStack 320 pt vor.
2. Der VStack schlaegt jedem Kind 320 pt vor. Waveform, Statuszeile, ScrollView
   halten sich daran (320 pt). `FooterRow().padding(14)` meldet aber mehr, weil
   drei Kinder `fixedSize` tragen und der Toggle durch `fixedSize(horizontal: true)`
   nicht schrumpfen kann (`minimumScaleFactor` greift nur bei einem Vorschlag
   kleiner als die Idealbreite, `fixedSize` ersetzt den Vorschlag aber durch die
   Idealbreite, also wirkungslos).
3. Der VStack wird so breit wie sein breitestes Kind (Footer plus 28 pt) und richtet
   die Kinder `.leading` aus.
4. `.frame(width: 320)` zentriert den zu breiten VStack: Versatz = (Breite - 320) / 2
   nach links. Alle Kinder rutschen nach links, das Fenster schneidet links ab.

### Messung vorab (Nachbildung, diese Maschine, Darwin 25.6)

Skript: Scratchpad `probe/probe.swift` (Nachbildung des heutigen Footers mit
denselben Steuerelementen, Schriftgroessen, Abstaenden).

- Footer-Idealbreite: **316 pt** (erlaubt: 292 pt)
- Launch-Toggle allein: 105 pt
- Footer plus Padding: 344 pt, Panel-Kind liegt bei **x = -12 pt**
- Waveform (320 pt breit) reicht dadurch nur bis 308 pt, rechts 12 pt leer

Am Geraet (UI-Melder) ergab sich ein Versatz von 9,5 pt, also eine Footer-Breite von
etwa 311 pt. Die Abweichung zur Nachbildung (316 pt) ist durch abweichende Metrik
(Checkbox, Schrift) erklaerbar und aendert die Diagnose nicht: beide liegen ueber
292 pt. Gegenrechnung mit den Pixelangaben: Cards 292 pt breit, beginnend bei
14 - 9,5 = 4,5 pt (8 px links), endend bei 296,5 pt (47 px rechts bis 319 pt). Quit
endet bei 631 px Panel-Koordinate = 678 px Screenshot-Koordinate. Alles stimmig.

Warum Versuche 1 bis 8 nicht wirken konnten: Sie aenderten nur den ScrollView. Die
ScrollView war nie zu breit, sie wurde nur mitverschoben.

---

## (b) Zusammenspiel L1, L2, L3

Kumulativ in dieser Reihenfolge. Endzustand: L1 plus L2 plus L3 als Schutz.

| Stufe | Wirkung | Schicht |
|---|---|---|
| L1 | Footer schrumpft statt zu ueberlaufen (Toggle flexibel, kleinere Abstaende) | Inhalt der Reihe |
| L2 | Wenn eine Reihe nicht passt, waehlt `ViewThatFits` eine engere Reihe, dann zwei Reihen | Struktur der Reihe |
| L3 | Selbst wenn kuenftig irgendein Kind ueberlaeuft, bleibt der Root genau 320 pt breit und verschiebt keine Geschwister | Root-Container |

Abhaengigkeiten und Konflikte:

- L2 baut auf L1 auf: Die Elemente der Reihen tragen das L1-Verhalten (Toggle
  schrumpffaehig). `ViewThatFits` misst die Idealbreite der Varianten, `minimumScaleFactor`
  aendert die Idealbreite nicht. Folge: Skalierung des Labels greift nur noch als
  letzte Stufe innerhalb der Zwei-Reihen-Variante. Das ist gewollt (keine Schrumpfung,
  solange eine ungeschrumpfte Variante passt).
- L2 verschiebt die Reihen-Struktur in einen generischen Container. Damit er in
  Tests mit echten Steuerelementen gemessen werden kann, liegt er im Paket
  `AudioRouterKit` (einziges Test-Target des Projekts; Praezedenz: `FooterTips`,
  `WaveformGeometry` liegen aus demselben Grund dort). Die Knoepfe selbst (mit
  Controller-Bindung, `tracked(...)`, Accessibility) bleiben in `FooterRow` und werden
  als Slots uebergeben. Keine Duplikation der Knoepfe.
- L3 ersetzt `VStack` plus `.frame(width: 320)` durch `PanelColumn`. Konflikt mit
  L1/L2: keiner, L3 wirkt nur, wenn ein Kind trotz L1/L2 breiter meldet. Konflikt mit
  der ScrollView: siehe L3, Hoehenregel. Die gemeinsame Konstante (Panelbreite,
  Innenabstand) kommt in L3 dazu; L1 und L2 verwenden bis dahin die bestehenden
  Werte, L3 zieht sie auf die Konstante um.

Entscheidung zu `.scrollIndicators(.never)` (in L1): **entfernen**.
Begruendung: (1) Einziger dokumentierter Zweck war Bug 1b (Fix-Log Versuch 1 und 2,
Kommentar `MenuBarView.swift:94-109`); dieser Zweck entfaellt, weil die Ursache der
Footer ist. (2) Die entschiedene Oberflaeche C3 mit V2 (`docs/v4.1/README.md`,
"Entscheidung: Bedienoberflaeche", 17.11.2026) wurde mit sichtbarem Scroller am Geraet
abgenommen ("Scrollbarkeit am Geraet gesehen"), der Scroller ist dort der Hinweis auf
die scrollbare Liste (45+ Zeilen, Faelle aus `docs/support/`, Kategorie UI-Ueberlauf). Der Auftrag
sagt: alles an C3 und V2 bleibt unveraendert. (3) Versuch 2 belegt, dass das
Ausblenden die Verschiebung nicht behebt; es hat fuer 1b keine Wirkung.
`.contentMargins`: steht nicht mehr im Code, nur der Kommentar wird entfernt.

Entscheidung zu `DeviceCardView.swift:337` (`.frame(maxWidth: .infinity)` an `pairRow`,
Versuch aus `bbc34d2`): **entfernen**. Das Label-HStack enthaelt bereits `Spacer()`
und nimmt damit die volle vorgeschlagene Breite ein; der zusaetzliche Rahmen aendert
die Groesse nicht (nachweislich ohne Wirkung) und war fuer 1b gedacht.
Nicht entfernt: die `AddDeviceRow`-Aenderung aus `d093f30` (eigene Ursache:
`.borderlessButton` zentriert das Label, nicht Teil von 1b).
Nicht entfernt: Waveform-Aenderungen (Bug 1a, eigenes Thema).

---

## (c) Schritte

### L1: Footer schrumpffaehig, Workarounds zurueckbauen

1. `RoutingControls.swift`, `footerControls`:
   - `HStack(spacing: 10)` auf `HStack(spacing: 6)`.
   - Launch-Toggle: `.fixedSize(horizontal: true, vertical: false)` entfernen,
     `.lineLimit(1)` behalten, `.minimumScaleFactor(0.75)`, `.layoutPriority(0)`
     (Standard, explizit dokumentiert als niedrig).
   - Support-Pille und Quit: `.layoutPriority(1)`.
   - `Spacer()` auf `Spacer(minLength: 4)`.
   - Reihe: `.frame(maxWidth: .infinity)`.
   - Kommentar zum Toggle an das neue Verhalten anpassen.
2. `MenuBarView.swift`: `.background(ScrollViewFixer())`, Kommentarblock `:94-109`
   und `.scrollIndicators(.never)` entfernen. Kurzer Kommentar mit Verweis auf
   `02-plan-footer-layout.md`.
3. `ScrollViewFixer.swift` loeschen, vier Eintraege in `project.pbxproj` entfernen.
4. `DeviceCardView.swift:337` Rahmen entfernen (siehe Entscheidung).

Akzeptanz: Build gruen, Tests 67 plus 133 gruen, Nachbildung des L1-Footers misst
Idealbreite hoechstens 292 pt bei Standardschrift und passt sich bei kleinerem
Vorschlag an (gemeldete Breite gleich Vorschlag). Patch `L1-footer-shrink.patch` (liegt außerhalb des Repos).

Risiko: Toggle-Label wird bei enger Breite skaliert oder gekuerzt. Gegenmittel: L2.
Rollback: `git apply -R <Patch-Ordner>/L1-footer-shrink.patch` (der Patch-Ordner liegt außerhalb des Repos).

### L2: ViewThatFits mit drei Varianten

1. Neue Datei `v4/AudioRouterKit/Sources/AudioRouterKit/PanelLayout.swift` mit
   `FooterArrangement<Launch, Support, Icons, Quit>: View`:
   - `ViewThatFits(in: .horizontal)` mit
     A: eine Reihe, Abstand 6, Spacer min 4 (die L1-Reihe),
     B: eine Reihe, Abstand 4, Spacer min 2 (enger),
     C: zwei Reihen (oben Launch links, Support rechts; unten Lock, Exclusive, Bug,
     Quit rechtsbuendig).
   - Eine private Funktion `singleRow(_ style:)` (parametrisiert, entspricht
     `footerControls(spacing:)`), Variante C nutzt dieselben Slots.
   - Layout-Prioritaeten (Support, Quit = 1) setzt der Container, Text-Verhalten
     (lineLimit, Skalierung, fixedSize) bleibt an den Slots in `FooterRow`.
   - Entscheidung Abstand 10 nicht als Variante A: gemessene Idealbreite mit 10 pt
     liegt bei Standardschrift ueber 292 pt (Nachbildung 312 pt), die Variante wuerde
     nie gewaehlt, also toter Code.
2. `RoutingControls.swift`: `footerControls` nutzt `FooterArrangement`, Slots sind
   `launchToggle`, `supportPill`, `lockButton`/`exclusiveButton`/`bugButton`,
   `quitButton` (bestehende Teil-Views, `launchToggle` und `quitButton` neu extrahiert).
   `.coordinateSpace`, Overlay, GeometryReader und `onPreferenceChange` bleiben am
   aeusseren Container, gelten also fuer jede Variante; `tracked(...)` bleibt an
   jedem Slot.
3. Neue Tests `AudioRouterKitTests/PanelLayoutTests.swift` (siehe Testplan).
4. `scripts/xcodegen.sh`, damit das Xcode-Test-Target die neue Testdatei kennt.
   Diff von `project.pbxproj` pruefen (nur die neue Datei, keine Signier-Aenderung).

Akzeptanz: Build und Tests gruen; Tests belegen: Standardschrift = eine Reihe,
gemeldete Breite hoechstens 292 pt bei allen geprueften Breiten und Schriftgroessen,
grosse Schrift = zwei Reihen. Patch `L2-cumulative-L1-L2.patch` (kumulativ, liegt außerhalb des Repos).

Risiko: Hover-Anker in C (zwei Reihen): Bubble erscheint oberhalb der oberen Reihe,
auch fuer Elemente der unteren Reihe. Akzeptiert (Bubble bleibt im Panel, kein
Clipping). Rollback: Patch rueckwaerts anwenden.

### L3: PanelColumn als Schutz

1. In `PanelLayout.swift`: `PanelMetrics` (Panelbreite 320, Innenabstand 14,
   Inhaltsbreite abgeleitet 292) und `PanelColumn: Layout`:
   - `sizeThatFits`: Breite immer `PanelMetrics.width`. Jedem Kind wird
     `ProposedViewSize(width: panelWidth, height: nil)` vorgeschlagen (genau das, was
     der VStack unter `.fixedSize(vertical: true)` heute vorschlaegt), Hoehe = Summe.
     Kein `sizeThatFits(.unspecified)`.
   - `placeSubviews`: jedes Kind an `minX` (leading), von oben nach unten, Vorschlag
     `width: panelWidth, height: gemessene Hoehe`. Zu breite Kinder ragen nach rechts
     hinaus, verschieben aber keine Geschwister.
   - Abstand 0 (wie `VStack(spacing: 0)`).
2. `MenuBarView.swift`: `VStack(alignment: .leading, spacing: 0)` durch `PanelColumn`
   ersetzen, `.frame(width: 320)` entfaellt (PanelColumn liefert exakt die Breite),
   `.fixedSize(horizontal: false, vertical: true)` bleibt (Fensterhoehe unveraendert),
   `FooterRow().padding(PanelMetrics.contentInset)`.
3. Tests fuer PanelColumn (Breite exakt 320 pt auch bei 400 pt breitem Kind,
   Geschwister symmetrisch per Pixelmessung, Hoehe = Summe, ScrollView-Deckel 400 pt,
   Divider horizontal).

Pruefung der Interaktionen:
- ScrollView: bekommt wie bisher Hoehe `nil` und liefert min(Inhalt, 400) ueber
  `.frame(maxHeight: 400)`; beim Platzieren bekommt sie diese Hoehe konkret.
- `.fixedSize(vertical: true)`: schlaegt PanelColumn Hoehe `nil` vor; PanelColumn
  ignoriert eine vorgeschlagene Hoehe ohnehin (immer intrinsisch), Verhalten identisch.
- Fensterhoehe des `MenuBarExtra(.window)`: kommt aus der Idealgroesse der Wurzel,
  unveraendert (320 x Summe der Kinder).
- `ImageRenderer`: in der App nicht verwendet; in den Tests rendert er PanelColumn.
- Start/Stop-Knopf oben: drittes Kind, ausserhalb der ScrollView, unveraendert.
- Bedingte Sektionen und Transitionen: `Layout` unterstuetzt bedingte Kinder.
- `Divider` ausserhalb eines Stacks ist horizontal (Test).

Fallback (falls Tests oder Messung Fragilitaet zeigen): `VStack` plus
`.frame(width: PanelMetrics.width)` behalten und dem Footer
`.frame(maxWidth: PanelMetrics.contentWidth)` geben. Entscheidung mit Testbeleg im
Implementierungslog.

Akzeptanz: Build und Tests gruen, Pixeltest belegt symmetrische Raender bei
ueberbreitem Kind. Patch `L3-cumulative-L1-L2-L3.patch` (zugleich Gesamtpatch, liegt außerhalb des Repos).

---

## (d) Testplan

Baseline (vor jeder Aenderung, 2026-12-04, `v4/scripts/test.sh`):
**67 swift-testing (10 Suites) plus 133 XCTest, alle gruen.** (Die Doku nennt 60
plus 129 bzw. 64; aktueller Stand gezaehlt.) Build Debug ohne Signierung
(`DEVELOPER_DIR=/Applications/Xcode.app/...`, `CODE_SIGNING_ALLOWED=NO`): erfolgreich,
3 Warnungen.

Nach jeder Stufe: Build (gleiches Kommando) und `scripts/test.sh`.

Neue Tests (`PanelLayoutTests.swift`, swift-testing, `@MainActor`):
1. Footer bei Standardschrift (11 pt) und Vorschlag 292 pt: eine Reihe, Breite
   hoechstens 292 pt; Idealbreite der Variante A hoechstens 292 pt.
2. Footer bei Vorschlaegen 292, 260, 220, 180 pt und Schriftgroessen 11, 13, 15,
   18, 22 pt: gemeldete Breite nie groesser als der Vorschlag.
3. Grosse Schrift (18 pt): zwei Reihen (Hoehe deutlich groesser als eine Reihe).
4. PanelColumn: Breite exakt 320 pt, mit normalem und mit 400 pt breitem Kind.
5. PanelColumn: Pixelmessung per `ImageRenderer` (Skalierung 2): ein Geschwister mit
   14 pt Innenabstand hat links und rechts je 28 px Rand, auch neben einem 400 pt
   breiten Kind. Gegenprobe: alter Aufbau (VStack plus frame) zeigt die Asymmetrie.
6. PanelColumn: Hoehe = Summe der Kinder; ScrollView mit 45 Zeilen gedeckelt auf
   400 pt.
7. PanelColumn: Divider horizontal (Hoehe hoechstens 2 pt).

Die Footer-Tests nutzen eine Nachbildung der Slots (gleiche Steuerelemente,
Schriften, Abstaende wie `FooterRow`) und den echten `FooterArrangement`.

Grenzen: Die Testumgebung rendert mit dem Tahoe dieser Maschine (Darwin 25.6), nicht
mit 26.7.3 des UI-Melders. Die Nachbildung der Slots kann von der App abweichen, wenn
`FooterRow` spaeter geaendert wird (Hinweis im Testkopf).

Nachtrag 07.12.2026 (Korrektur): Die Annahme einer anderen macOS-Version stimmt nicht. Darwin 25.6
ist die Kernel-Version; `sw_vers` auf dem Entwickler-Mac meldet macOS 26.7.3 (Build 25G342), also
dieselbe Version wie beim UI-Melder. Am echten Panel wurde Bug 1b dort am 07.12.2026 mit der
Store-Version 4.1 reproduziert und mit 4.1.1 behoben (`10-offene-punkte.md`, Abschnitt 1a).

---

## (e) Risiken und Rollback

| Schritt | Risiko | Rollback |
|---|---|---|
| L1 Toggle flexibel | Label wird skaliert/gekuerzt bei sehr wenig Platz | L2 faengt ab; `git apply -R` L1-Patch |
| L1 Scroller sichtbar | Overlay-Scroller beim Scrollen sichtbar (wie 4.1) | Zeile `.scrollIndicators(.never)` wieder einfuegen |
| L1 ScrollViewFixer weg | Falls doch Scroller-Platz eine Rolle spielte | Datei aus `git show HEAD:...` wiederherstellen |
| L2 neue Kit-Datei mit SwiftUI | Kit importiert erstmals SwiftUI | Datei loeschen, `footerControls` aus L1-Patch |
| L2 xcodegen | unerwartete pbxproj-Aenderungen | `git checkout` der pbxproj, nur Hand-Edit |
| L3 Layout | Hoehen-/Fensterverhalten anders | Fallback (siehe L3), Patch rueckwaerts |

---

## (f) Verifikation am Geraet (Retina, Panel 638 px)

Erwartete Pixelmasse (Screenshot-Koordinaten wie im Bild des UI-Melders, Panel beginnt bei 47 px):

| Element | Soll |
|---|---|
| Waveform | 47 bis 685 px, kein dunkler Streifen rechts |
| Titel "AudioRouterNow" | beginnt bei 75 px |
| Device-Cards, Start/Stop-Knopf, Volume-Slider | 75 bis 657 px (je 28 px Rand) |
| Footer: Launch-Checkbox | beginnt bei 75 px |
| Footer: Quit | endet bei 657 px |

Faelle:
1. Idle mit 2 bis 5 Geraeten.
2. Aktiv (Volume-Slider, Accordion-Cards, Add device).
3. 45+ Zeilen (BlackHole 64ch plus Interface): Liste scrollt, Panel-Hoehe gedeckelt,
   Start/Stop-Knopf oben sichtbar, Scroller beim Scrollen sichtbar.
4. Groessere Systemschrift bzw. Bedienungshilfen Textgroesse: Footer zeigt eine Reihe
   oder zwei Reihen, nie ueber den Rand.
5. Tip Jar geoeffnet ("Support"), Hover-Bubbles ueber jedem Footer-Element.
6. VoiceOver: Reihenfolge Launch at Login, Support, Lock, Exclusive, Bug, Quit.

---

## (g) Nicht verifizierbar durch mich

- Darstellung auf macOS 26.7.3 (UI-Melder) und am Geraet des Nutzers; ich messe auf
  Darwin 25.6 in Tests ohne laufende App. (Nachtrag 07.12.2026: Darwin 25.6 ist macOS 26.7.3,
  dieselbe Version wie beim UI-Melder; siehe Nachtrag in Abschnitt (d).)
- Das echte `MenuBarExtra(.window)`-Panel (Fensterhoehe, Vibrancy, Schatten): die App
  wird nicht gestartet (Autostart des Routings wuerde das Audio des Nutzers aendern).
- Echte Metrik der App-Slots (Nachbildung im Test kann um wenige pt abweichen).
- Bedienungshilfen-Textgroesse von macOS: feste `.system(size:)`-Schriften folgen ihr
  nicht unbedingt; im Test als groessere Schrift simuliert.
