# Bug 1b Fix-Log: Tahoe Content-Alignment (fix/tahoe-ui-v4.1.1)

Stand: 2026-12-07
Status: BEHOBEN AN DER URSACHE (Versuch 9, Commit `7ea5075`), VORBEHALT: am Geraet
(Tahoe 26.7.3) noch nicht bestaetigt. Geraetetest: `11-geraetetest-checkliste.md`.
Aeltere Angaben unten (Stand 2026-12-02) bleiben als Verlauf stehen.

---

## Das Problem

**Reporter:** UI-Melder (keine Case-ID vergeben; Kontaktdaten nur in der lokalen Support-Ablage)
**macOS:** Tahoe 26.7.3
**App-Version:** v4.1 (Build 11)

**Symptome (annotiertes Screenshot #7, 2026-12-02):**

1. Bug 1a (Waveform, roter Bereich): Oszilloskop-Balken erreichen den rechten Rand
   des Headers nicht vollstaendig. Dunkler Leerstreifen sichtbar rechts.

2. Bug 1b (Content, blauer Bereich): Geraete-Cards, Stop-Routing-Button, Volume-Slider
   etc. sind rechts nicht so nah am Panelrand wie links. Mehr Abstand rechts als links.

**Nutzerzitat:** "In dem blauen Teil sind die Balken nicht so angelegt an den Rand
der App wie im orangen Teil."

---

## Bug 1a Status: WAHRSCHEINLICH GEFIXT

Commit `9381f95` implementierte:
- `wave.clip(to: Path(CGRect(origin: .zero, size: size)))` nach `var wave = ctx`
- `lineWidth: step + 1.0` (war: `lineWidth: step`)

Screenshots #9 (411c) und #11 (411e) zeigen die Waveform bis zum rechten Rand.
Visuelle Verifikation am Geraet noch ausstehend.

---

## Bug 1b Status: 8 Versuche ohne Wirkung, Ursache in Versuch 9 gefunden

### Versuch 1: .scrollIndicators(.hidden) - Commit cbf3800

**Idee:** Overlay-Scroller verdeckt die rechten 14pt Padding. Ausblenden sollt
Symmetrie wiederherstellen.

**Problem:** Fehlerhafter Waveform-Fix in demselben Commit sorgte dafuer, dass
der Bug insgesamt nicht bewertet werden konnte. Ausserdem: `.hidden` vs `.never`.

**Ergebnis:** Nicht isoliert getestet.

---

### Versuch 2: .scrollIndicators(.never) - Commit bbc34d2

**Idee:** Staerkere Variante, `.never` unterdrueckt absolut.

**Code:**
```swift
.scrollIndicators(.never)
```

**Ergebnis:** User bestaetigte nach Screenshot #6: Problem bleibt.
Hypothese: `.never` versteckt den Scroller visuell, aber NSScrollView reserviert
auf Tahoe trotzdem Layout-Platz.

---

### Versuch 3: contentMargins - Commit 9381f95

**Idee:** SwiftUI-Modifier `.contentMargins(.trailing, 0, for: .scrollContent)`
neutralisiert den automatisch vom System reservierten Trailing-Rand.

**Code:**
```swift
.scrollIndicators(.never)
.contentMargins(.trailing, 0, for: .scrollContent)
.contentMargins(.leading, 0, for: .scrollContent)
```

**Theorie:** Wenn SwiftUI automatisch Trailing-Margin fuer den Scroller-Platz
hinzufuegt, setzt `.contentMargins(..., 0)` diese auf Null.

**Ergebnis:** User bestaetigte nach Screenshot #9 (411c): Problem bleibt.

**Warum es nicht funktioniert:** `.contentMargins` operiert auf SwiftUI-Ebene.
Der von `NSScrollView` intern reservierte Platz (Scroller-Frame) liegt auf
AppKit-Ebene darunter und wird von diesem Modifier nicht erreicht.

---

### Versuch 4: NSScrollView-Introspection (ScrollViewFixer) - Commit 4bd58cd

**Idee:** Direkter AppKit-Eingriff via NSViewRepresentable. `FixerView` sucht
in der Superview-Kette den `NSScrollView` und setzt:
- `hasVerticalScroller = false`
- `autohidesScrollers = true`
- `scrollerInsets = NSEdgeInsetsZero`

**Neue Datei:** `v4/AudioRouterNow4/UI/ScrollViewFixer.swift`

**Code (Verwendung in MenuBarView.swift):**
```swift
ScrollView(.vertical) {
    deviceListSection(ui)
        .background(ScrollViewFixer())
}
.scrollIndicators(.never)
```

**Ergebnis:** User bestaetigte nach Screenshot #11 (411e): Problem bleibt.

**Warum es nicht funktioniert:** Unbekannt. Drei Hypothesen:
- Der `NSScrollView` wird in der Superview-Kette nicht gefunden (SwiftUI
  kapselt eventuell anders als erwartet).
- Die NSScrollView-Eigenschaften werden korrekt gesetzt, aber der Bug liegt
  NICHT im Scroller-Platz (falsche Root-Cause-Annahme).
- Der `DispatchQueue.main.async` Timing ist falsch: die View hat das Fenster
  verlassen oder noch nicht vollstaendig aufgebaut.

---

### Versuch 9: wahre Ursache = Footer-Ueberbreite (2026-12-04, committet 2026-12-07 als `7ea5075`) - ERFOLGREICH (Vorbehalt Geraet)

**Befund:** Nicht der ScrollView, sondern der Footer (`FooterRow`) meldete eine
Idealbreite ueber den 292 pt, die ihm zustehen (Nachbildung: 316 pt). Ursache:
`HStack(spacing: 10)` mit 7 Elementen, dazu `fixedSize` an Launch-Toggle, Support-
Wort und Quit (der `minimumScaleFactor` des Toggles war dadurch wirkungslos). Der
Root-VStack wurde breiter als 320 pt, `.frame(width: 320)` zentrierte ihn, alle Kinder
rutschten nach links. Das erklaert alle Pixel aus Screenshot #7 (Waveform-Streifen
rechts, Cards 8/47 px, Quit bis 678 px).

**Warum Versuche 1 bis 8 nicht wirkten:** Sie aenderten nur den ScrollView, der nie
zu breit war, sondern nur mitverschoben wurde.

**Fix (drei Stufen):** L1 Footer schrumpffaehig plus Rueckbau von ScrollViewFixer und
`.scrollIndicators(.never)`; L2 `ViewThatFits` (eine Reihe, engere Reihe, zwei Reihen);
L3 `PanelColumn` (feste Breite 320 pt, zu breite Kinder verschieben keine Geschwister).

**Beleg:** Pixelmessung vorher/nachher (Card-Rand vorher 4/52 px, nachher 28/28 px),
10 neue Tests, Gegenprobe reproduziert den alten Fehler. Siehe
`02-plan-footer-layout.md`, `03-implementation-log.md`, `04-self-audit.md`,
`evidence/` (die Patchdateien liegen außerhalb des Repos).

**Ergebnis:** Erfolgreich in der Messung (Nachbildung, `ImageRenderer` mit echter Breite
320 pt, Retina 2x) und in den Tests (81 swift-testing plus 133 XCTest gruen,
`xcodebuild build` gruen). Am Geraet noch nicht verifiziert.

---

## Zusammenfassung: Warum 8 Versuche scheiterten

Gezaehlt sind die 8 Commits auf dem Branch vor Versuch 9 (`cbf3800` bis `4bd58cd`). Vier davon
zielten direkt auf Bug 1b (Versuche 1 bis 4 oben), die uebrigen betrafen Waveform, Icon und
`AddDeviceRow`, liefen aber unter derselben Annahme.

1. **Ursache ausserhalb des vermuteten Bereichs.** Alle Versuche nahmen an, der ScrollView
   reserviere rechts Platz fuer den Scroller. Tatsaechlich war der ScrollView nie zu breit; er
   wurde mit allen anderen Kindern verschoben, weil der Footer (am unteren Ende, ausserhalb des
   ScrollViews) zu breit war.
2. **Fix vor Messung.** Jeder Versuch aenderte Code auf Basis einer Hypothese. Erst in Versuch 9
   wurde die Idealbreite jedes Kindes gemessen (Nachbildung des Footers: 316 pt statt hoechstens
   292 pt, Panel-Kind bei x = -12 pt). Die Messung zeigte die Ursache in einem Schritt.
3. **Mechanismus unbekannt.** `.frame(width: 320)` begrenzt nicht, sondern zentriert ein
   breiteres Kind. Ein zu breiter `VStack` verschiebt dadurch ALLE Kinder nach links, auch die,
   die selbst korrekt sind.
4. **Rueckmeldung nur per Screenshot.** Jeder Versuch kostete eine Runde ueber den Melder. Ein
   lokaler Test, der den Fehler reproduziert, fehlte bis Versuch 9.

## Lessons Learned

- **Messung vor Fix.** Bei Layout-Fehlern zuerst die gemeldeten Groessen jedes Kindes messen
  (Idealbreite, Position), dann aendern. Pixelmasse aus dem Screenshot des Melders gegen die
  Messung halten.
- **Ursache ausserhalb des vermuteten Bereichs suchen.** Bleibt ein Fix wirkungslos, die Annahme
  verwerfen, nicht die naechste Variante derselben Annahme probieren. Nach zwei wirkungslosen
  Versuchen am selben Ort ist die Annahme verdaechtig.
- **ImageRenderer-Test nur mit echten Breiten.** Ein Render-Test belegt nur etwas, wenn er die
  echte Panelbreite (320 pt), echte Steuerelemente und die echte Skalierung (Retina 2x) nutzt und
  die Gegenprobe den alten Fehler reproduziert (`evidence/render-before-after.swift`).
- **Schutz im Layout, nicht nur am Ausloeser.** `PanelColumn` haelt die Breite fest, damit ein
  kuenftiges zu breites Kind keine Geschwister mehr verschiebt. Regel: Kinder duerfen nie eine
  groessere Idealbreite melden als angeboten (`v4/ARCHITECTURE.md`, Abschnitt Panel-Layout).
- **Fehlversuche zurueckbauen.** `ScrollViewFixer`, `.scrollIndicators(.never)` und der
  `pairRow`-Rahmen wurden entfernt, damit kein Code mit falscher Begruendung zurueckbleibt.

---

## Aktuelle Hypothese: Falsche Root Cause (ueberholt durch Versuch 9)

Alle bisherigen Versuche gehen davon aus, dass der Scroller-Platz die Ursache
ist. Aber nach 4 Versuchen ohne Erfolg ist diese Annahme zu hinterfragen.

**Alternative Hypothesen:**

A. Die Asymmetrie liegt NICHT im ScrollView, sondern im VStack-Layout selbst.
   Der Outer VStack in MenuBarView hat `alignment: .leading`. Wenn die ScrollView
   schmaler als 320pt ist (weil sie Inhalt umschliesst statt zu expandieren),
   wird sie links ausgerichtet mit mehr Platz rechts.

B. Die Asymmetrie ist bewusstes Design: Die VU-Meter (SignalMeter) haben links
   ein schmales Label ("L", 12pt) und rechts ein breites Label ("-35 dB", 42pt).
   Dies erzeugt visuell mehr "leeren" Platz rechts vom Meter-Track als links.
   Kein Layout-Bug, sondern Design-Eigenheit.

C. Die Asymmetrie entsteht durch fehlende `.frame(maxWidth: .infinity)` auf dem
   VStack in `deviceListSection`. Ohne diesen Modifier expandiert der VStack
   nur so weit wie sein breitestes Kind, nicht notwendigerweise bis zur vollen
   verfuegbaren Breite.

D. Kombiniertes Problem: ScrollView ist nicht greedy in Breitenrichtung auf
   macOS Tahoe im MenuBarExtra-Kontext. Die 320pt kommen nicht bei den
   Geraete-Cards an.

---

## Naechste Session: Debug-Ansatz (Stand 2026-12-02, ueberholt durch Versuch 9)

**Schritt 1: Farbige Rahmen (Debug-Build)**

Temporaere Rahmen hinzufuegen um EXAKT zu sehen, wo die Grenzen sind:

```swift
// In deviceListSection:
VStack(spacing: 8) { ... }
    .padding(.horizontal, 14)
    .padding(.vertical, 10)
    .border(Color.red, width: 2)      // Outer deviceListSection

// In DeviceCardView body, die VStack:
VStack(spacing: 0) {
    header
    ...
}
.padding(10)
.border(Color.blue, width: 2)         // Outer DeviceCardView

// In SignalMeter, die HStack:
HStack(spacing: 8) { ... }
    .border(Color.green, width: 2)    // VU-Meter HStack
```

Damit ist sofort erkennbar:
- Haben deviceListSection-Rahmen symmetrische Abstande zum Panel? (rot)
- Haben DeviceCard-Rahmen symmetrische Abstande zu deviceListSection? (blau)
- Hat VU-Meter-HStack die erwartete Breite? (gruen)

**Schritt 2: Xcode View Debugger**

Debug > Debug View Hierarchy in Xcode wahrend die Test-App laeuft.
Exakte Frame-Groessen und Positionen aller Views.

**Schritt 3: Fix basierend auf Messung**

- Wenn rot-Rahmen asymmetrisch: ScrollView-Problem (Hypothese A/D)
  - Fix: `.frame(maxWidth: .infinity)` auf ScrollView UND auf deviceListSection
- Wenn rot-Rahmen symmetrisch, blau asymmetrisch: DeviceCardView-Problem
  - Fix: `.frame(maxWidth: .infinity)` auf DeviceCardView body
- Wenn blau symmetrisch, gruen asymmetrisch: SignalMeter Design (Hypothese B)
  - Fix: dB-Label-Breite reduzieren ODER akzeptieren (Design-Entscheidung)
- Wenn alles symmetrisch: Problem ist rein visuell/wahrgenommen, kein Bug

---

## Commits auf fix/tahoe-ui-v4.1.1 (chronologisch)

```
cbf3800  fix(ui): resolve three Tahoe UI bugs from the UI reporter's report
         (inkl. fehlerhafter Waveform-Fix und .scrollIndicators(.hidden))

23e0a10  fix(ui): stabilize header icon color against Tahoe Vibrancy
         (isolierter Fix: Icon-Farbe weiss)

6c4d30b  fix(ui): fill waveform right edge by right-anchoring newest sample (Bug 1a)
         (Waveform-Ansatz 2: verschobene Verankerung, falsche Richtung)

afeadea  fix(ui): correct waveform scroll direction and fill right edge (Bug 1a)
         (Waveform-Ansatz 3: clip+translateBy-Kombination, Rand-Interaktion)

bbc34d2  fix(ui): direct screen-coords waveform + full-width selector cards (Bug 1a+1b)
         (Waveform-Ansatz 4: direkte Screen-Koordinaten; .scrollIndicators(.never) fuer 1b)

d093f30  fix(ui): force left-alignment on AddDeviceRow (.frame on Menu, not label)
         (AddDeviceRow: .frame(maxWidth:.infinity) auf Menu, nicht auf Label)

9381f95  fix(ui): waveform clip+lineWidth und ScrollView contentMargins (Bug 1a+1b)
         (Waveform-Ansatz 5: wave.clip + lineWidth:step+1.0; contentMargins fuer 1b)

4bd58cd  fix(ui): NSScrollView-Introspection entfernt Scroller-Einschub (Bug 1b)
         (ScrollViewFixer: hasVerticalScroller=false, scrollerInsets=.zero)

ae472c5  docs(v4.1.1): Fix-Log Bug 1b (Content-Alignment) mit 8 Versuchen und Debug-Plan

7ea5075  fix(ui): Footer-Ueberbreite verschob das Panel auf Tahoe (Bug 1b)
         (Versuch 9: L1, L2, L3, Rueckbau, Audit-Fixes A und D)

b85c87d  chore(engine): Melder-Verweise aus Kommentaren und Testnamen entfernt (CASE-004-B)

4002a73  docs(v4.1.1): Plan, Umsetzung, Audits und Belege zu Bug 1b
```

Vollstaendige Liste mit Doku-Commit: [`README.md`](README.md).

---

## Test-Builds auf Desktop (nicht loeschen)

- AudioRouterNow4-TEST-411.app: Frueherer Stand (vor Waveform-Fix)
- AudioRouterNow4-TEST-411c.app: Waveform-Fix + contentMargins (9381f95)
- AudioRouterNow4-TEST-411e.app: Waveform-Fix + ScrollViewFixer (4bd58cd)

---

## Geaenderte Dateien auf fix/tahoe-ui-v4.1.1 (Stand 2026-12-02, Verlauf)

Produktiv-Code:
- v4/AudioRouterNow4/UI/WaveHeaderView.swift (Waveform-Fixes 1a)
- v4/AudioRouterKit/Sources/AudioRouterKit/WaveformGeometry.swift (columnStep)
- v4/AudioRouterKit/Tests/AudioRouterKitTests/WaveformGeometryTests.swift (Tests)
- v4/AudioRouterNow4/MenuBarView.swift (scrollIndicators, contentMargins, ScrollViewFixer)
- v4/AudioRouterNow4/UI/DeviceCardView.swift (AddDeviceRow Ausrichtung)
- v4/AudioRouterNow4/UI/ScrollViewFixer.swift (NEU, 4bd58cd)
- v4/AudioRouterNow4.xcodeproj/project.pbxproj (XcodeGen-Regeneration fuer ScrollViewFixer)

Seit Versuch 9 (`7ea5075`): `ScrollViewFixer.swift` geloescht; neu
`v4/AudioRouterKit/Sources/AudioRouterKit/PanelLayout.swift` und
`v4/AudioRouterKit/Tests/AudioRouterKitTests/PanelLayoutTests.swift`; geaendert
`MenuBarView.swift`, `RoutingControls.swift`, `DeviceCardView.swift`, `project.pbxproj`.
