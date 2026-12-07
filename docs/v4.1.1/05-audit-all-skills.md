# Bug 1b: Unabhaengiger Audit (alle Review-Skills)

Stand: 2026-12-04
Auditor: zweite, unabhaengige Instanz (Opus), nur lesend.
Gegenstand: uncommitteter Arbeitsstand auf `fix/tahoe-ui-v4.1.1` (HEAD `ae472c5`):
`v4/AudioRouterNow4/MenuBarView.swift`, `v4/AudioRouterNow4/UI/RoutingControls.swift`,
`v4/AudioRouterNow4/UI/DeviceCardView.swift`, `v4/AudioRouterNow4.xcodeproj/project.pbxproj`,
geloescht `v4/AudioRouterNow4/UI/ScrollViewFixer.swift`, neu
`v4/AudioRouterKit/Sources/AudioRouterKit/PanelLayout.swift` und
`v4/AudioRouterKit/Tests/AudioRouterKitTests/PanelLayoutTests.swift`, Doku `docs/v4.1.1/`.
Referenz: Plan `02-plan-footer-layout.md`, Log `03-implementation-log.md`, Selbst-Audit `04-self-audit.md`.

Keine Quelldatei geaendert, kein Commit. Build-Artefakte nur im Scratchpad
(`--scratch-path`, `-derivedDataPath`).

---

## 1. Gesamturteil

**Freigeben mit Auflagen.** Die Ursache ist richtig erkannt und an der Wurzel behoben
(Footer meldet nicht mehr mehr als 292 pt, und `PanelColumn` verhindert grundsaetzlich,
dass ein zu breites Kind die Geschwister verschiebt). Kein kritischer Befund. Auflagen:
W1 (Rueckbau unvollstaendig: `AddDeviceRow`-Workaround aus `d093f30` bleibt), W2
(`docs/v4.1/README.md` nicht mit diesem Fix committen, Marketing-Inhalt), W3 (Sichtpruefung
am Geraet, insbesondere klassischer Scroller und VoiceOver).

---

## 2. Ursache: Pruefung an Code und Zahlen

Mechanik (selbst nachvollzogen):

1. Alt: `VStack(alignment: .leading, spacing: 0)` plus `.frame(width: 320)`
   (`git show v4.1:v4/AudioRouterNow4/MenuBarView.swift`, Zeilen 33 und 107).
2. `FooterRow().padding(14)`: die Reihe hatte `HStack(spacing: 10)`, der Launch-Toggle
   `fixedSize(horizontal: true)` (im Diff entfernt, alte `RoutingControls.swift` Zeilen um 260 bis 291).
   Damit meldete die Reihe ihre Idealbreite unabhaengig vom Vorschlag.
3. Der VStack wird so breit wie das breiteste Kind, `.frame(width: 320)` zentriert ihn,
   alles rutscht um (Breite - 320) / 2 nach links.

Gegenrechnung mit den Pixeln des UI-Melders (Retina 2x): Cards 8 px links, 47 px rechts, also 4 pt
und 23,5 pt. Mit Versatz v gilt links 14 - v, rechts 14 + v. v = 9,5 pt erfuellt beide
Werte exakt (14 - 9,5 = 4,5; 14 + 9,5 = 23,5) und erklaert auch den Streifen rechts an
der Waveform (18 px = 9 pt, Rundung). Es bleibt kein Rest, der auf einen Scroller-Gutter
hindeutet. Die Diagnose ist damit vollstaendig; die Versuche 1 bis 8 am ScrollView
konnten nicht wirken. **Zustimmung zur Diagnose.**

Bug bestand bereits in 4.1 (gleiche Footer-Reihe im Tag `v4.1`), d.h. 4.1.1 behebt eine
Regression aus C3, nicht aus diesem Branch.

---

## 3. Befunde

### Kritisch

Keine.

### Wichtig

**W1: Rueckbau der falschen Fix-Versuche unvollstaendig.**
`v4/AudioRouterNow4/UI/DeviceCardView.swift` (AddDeviceRow, Bereich um Zeile 386 bis 410,
Unterschied zu `v4.1`): `.frame(maxWidth: .infinity, alignment: .leading)` am Label,
`.menuIndicator(.hidden)` und `.frame(maxWidth: .infinity)` am Menu stammen aus Commit
`d093f30`, dessen Nachricht woertlich "Closes Bug 1b (UI reporter, Tahoe 26.7.3)" sagt, also
derselben widerlegten Hypothese folgt. Plan (b) begruendet das Behalten mit "eigene
Ursache", das widerspricht der Commit-Nachricht. Folge: sichtbare Abweichung von der
abgenommenen Oberflaeche "C3 mit V2" (der Chevron am "Add device"-Menue ist ausgeblendet),
ohne Beleg, dass sie noetig ist. Gleichzeitig wurde der gleichartige `pairRow`-Rahmen
(`bbc34d2`) zurueckgebaut: inkonsistent.
Fix: `AddDeviceRow` auf Stand `v4.1` zuruecksetzen (`git show v4.1:...DeviceCardView.swift`)
und am Geraet pruefen, ob "Add device" ohne den Workaround linksbuendig bleibt. Falls
nicht, den Teil behalten, der wirkt, aber `.menuIndicator(.hidden)` nur mit Nutzerentscheid.

**W2: Fremder, marketinghaltiger Inhalt im Arbeitsbaum.**
`docs/v4.1/README.md` ist geaendert (nicht Teil dieses Fixes, laut `03` schon vorher offen)
und enthaelt u.a. "Reddit-Kommentar-Entwurf ... Strategie". Die Projektregel
(`.claude/CLAUDE.md`, "MARKETING, Datenschutz") verbietet Marketing-Inhalte im Repo.
Fix: beim Commit des 1b-Fixes nur die benannten Dateien `git add`; README-Abschnitt
"Reddit-Kommentar-Entwurf" vor einem eigenen Commit entfernen oder in die gitignorierte
Marketing-Ablage verschieben. Ebenso `.serena/` nicht committen.

**W3: Verhalten mit klassischem Scroller nicht belegt.**
`MenuBarView.swift:101-104`: `.scrollIndicators(.never)` ist entfernt (Zustand wie `v4.1`,
verifiziert). Bei "Bildlaufleisten: Immer" bzw. angeschlossener Maus reserviert NSScrollView
einen Scroller-Gutter (ca. 15 pt) innerhalb der 320 pt; die Cards haben dann rechts
optisch mehr Rand als links. Das ist 4.1-Verhalten und kein Teil von 1b, koennte aber
vom UI-Melder als "noch nicht behoben" gemeldet werden.
Fix: am Geraet mit Einstellung "Immer" pruefen und im Antworttext an den UI-Melder erwaehnen;
keine Code-Aenderung ohne Befund.

### Nit

- **N1** `PanelLayout.swift:93-114`: `FooterRowStyle` ist `public`, `Sendable`, `Equatable`
  mit eigenem `init`, wird aber nur paketintern und in `@testable`-Tests genutzt. `internal`
  bzw. private Konstanten genuegen.
- **N2** `PanelLayout.swift:30`: `PanelMetrics.contentWidth` nur in Tests gelesen (Selbst-Audit N7, Zustimmung).
- **N3** `PanelLayout.swift:58-60`: Parameter `width` von `PanelColumn` hat einen Aufrufer mit Standardwert.
- **N4** `PanelLayout.swift:67-87`: jedes Kind wird in `sizeThatFits` und `placeSubviews` gemessen,
  kein `cache`. Bei 6 bis 9 Kindern vernachlaessigbar (Selbst-Audit N2, Zustimmung).
- **N5** `MenuBarView.swift:54, 61, 68, 75, 82, 179, 213` und `WaveHeaderView.swift:287, 293`:
  weiter Literale `14` bzw. `320` neben `PanelMetrics`. Zwei Quellen der Wahrheit (Selbst-Audit N1).
- **N6** `PanelLayout.swift:135-195` (L2, `ViewThatFits`): Die App-Schriften sind fest
  (`.system(size: 11)`), folgen also der macOS-Textgroesse nicht. Varianten B und C greifen
  damit nur bei abweichender System-Metrik. L1 (schrumpffaehiger Toggle) plus L3 (`PanelColumn`)
  allein verhindern den Ueberlauf bereits. L2 ist Absicherung mit geringem Nutzen; vertretbar,
  weil vom Nutzer freigegeben, aber ein Kandidat zum Streichen (mindestens Variante B).
- **N7** `RoutingControls.swift` (Footer): Abstand 6 statt 10 zwischen den Icon-Knoepfen, die
  keine vergroesserte Trefferflaeche haben (Glyph 12 pt, `.plain`). Fehlklick-Risiko etwas hoeher.
  Eine `contentShape`-Vergroesserung kostet Breite; erst nach Sichtpruefung entscheiden.
- **N8** `PanelLayout.swift:179-194`: In Variante C erscheint die Hover-Bubble ueber der oberen
  Reihe auch fuer Elemente der unteren Reihe (Selbst-Audit N5, Zustimmung).
- **N9** `RoutingControls.swift` Support-Pille: "Support" und "Close" sind unterschiedlich breit.
  Nahe einer Variantenschwelle kann das Oeffnen des Tip Jar die Anordnung unter dem Zeiger
  wechseln. Bei Standardschrift nicht erreicht (A mit 4 pt Reserve, "Close" ist schmaler).
- **N10** `PanelLayoutTests.swift:177-192`: `widthIsExactlyPanelWidth` prueft im Kern einen
  konstanten Rueckgabewert; der Pixeltest plus Gegenprobe deckt das bereits ab.
- **N11** `PanelLayoutTests.swift:83-89`: `defaultFitsOneRow` unterscheidet A nicht von B (beide
  einzeilig, gleiche Hoehe). A wird nur durch `idealWidthOfRegularRowFitsBudget` belegt (4 pt
  Reserve, Selbst-Audit N4, Zustimmung).
- **N12** Architektur: `AudioRouterKit` importiert erstmals SwiftUI (`PanelLayout.swift:19`).
  Paket ist ohnehin macOS-only (`Package.swift`: `.macOS("14.4")`, CoreAudio), kein Linux-Build
  betroffen. Vermischt aber Engine und UI. Alternative fuer spaeter: eigenes kleines Target
  `AudioRouterUIKit` im selben Paket.
- **N13** `MenuBarView.swift:119-123`: Kommentar raeumt ein, dass `.fixedSize(vertical:)` jetzt
  redundant ist. Behalten ist vorsichtig und richtig; Kommentar koennte einzeilig sein.

---

## 4. Schwerpunkte im Einzelnen

**PanelColumn (`PanelLayout.swift:54-88`).** `sizeThatFits` liefert immer `width` x Summe der
Kinderhoehen bei Vorschlag `width x nil`; `placeSubviews` setzt jedes Kind an `bounds.minX`,
Anker `.topLeading`, mit konkreter Hoehe. 0 Kinder: Groesse 320 x 0, unkritisch. Zu breite Kinder
ragen nur rechts hinaus (kein Clipping durch das Layout, das Fenster schneidet rechts ab;
Pixeltest belegt 28/28 px bei Geschwistern). Eine vorgeschlagene Hoehe wird ignoriert, wie vorher
unter `fixedSize(vertical:)`. ScrollView `maxHeight: 400`: Test vergleicht 3 und 45 Zeilen mit dem
alten Aufbau, identisch. Fenstergroesse von `MenuBarExtra(.window)` (`AudioRouterNowApp.swift:54-59`)
folgt der Idealgroesse 320 x Summe. Korrekt.

**ViewThatFits / FooterArrangement (`PanelLayout.swift:135-195`).** Auswahl: erste Variante, deren
Idealbreite in den Vorschlag (292 pt, konstant) passt; kein Rueckkopplungspfad, daher keine
Layoutschleife und kein Flackern. Doppelinstanziierung: eigene Probe (Scratchpad `probe/main.swift`)
belegt auf diesem Mac, dass nicht gewaehlte Varianten weder `onAppear` ausloesen noch Preferences
liefern: Ergebnis "width 300: prefs=[A]", "200: [B]", "100: [C]", Anker jeweils nur aus der sichtbaren
Variante. Damit ist der Hover-Anker (`FooterTipAnchorKey`, `reduce` nimmt den letzten Wert) nicht durch
versteckte Varianten verfaelscht. Launch-at-Login-Toggle haengt an `controller.launchAtLogin` (kein
lokaler State), ein Variantenwechsel verliert nichts. Reihenfolge Launch, Support, Icons, Quit in allen
drei Varianten gleich (Code), Guideline 2.4.5(iii) erfuellt: Toggle in jeder Variante sichtbar.

**Rueckbau ScrollViewFixer.** Keine Referenz mehr in `*.swift`, `*.yml`, `*.pbxproj` (grep), nur ein
erklaerender Kommentar `MenuBarView.swift:98`. pbxproj: vier Zeilen raus, PanelLayoutTests rein, keine
Signier- oder Team-ID-Aenderung. `project.yml` nutzt Ordner-Quellen, konsistent. ScrollView-Block
entspricht exakt `v4.1`.

**Weitere Ueberlaufquellen.** `fixedSize(horizontal: true)` nur noch an "Support"-Wort (`RoutingControls.swift:336`)
und Quit (`:314`), beide kurz. Hover-Bubble `.fixedSize()` (`:416`) liegt in einem Overlay und beeinflusst
die Layoutgroesse nicht. Geraetenamen: `lineLimit(1)` plus `Spacer` (`DeviceCardView.swift` `pairRow`),
kuerzen statt ueberlaufen. Statuszeile: `Text` ohne fixedSize, bricht um. TipJarView: flexible Breite.
Keine Lokalisierung im Projekt (keine `.xcstrings`/`.lproj`), laengere deutsche Texte derzeit kein Thema;
L2 waere dafuer die Absicherung. Und selbst bei kuenftigem Ueberlauf verschiebt `PanelColumn` nichts mehr.

**DeviceSelectionRow-Rahmen entfernt (`DeviceCardView.swift:337`).** Label-HStack enthaelt `Spacer()`,
fuellt die Breite weiterhin. Unbedenklich (siehe aber W1 zur Inkonsistenz).

**Tests.** Aussagekraeftig: Pixeltest und Gegenprobe (alter Aufbau zeigt den Fehler), ScrollView-Hoehe
gegen alten Aufbau, Breite nie groesser als Vorschlag (5 Schriften x 4 Breiten). Schwaecher: Nachbildung
der Slots statt echtem `FooterRow` (Abhaengigkeit von `EngineController` macht das echte View im Paket
untestbar; Hinweis im Testkopf vorhanden), 4 pt Reserve (Schriftmetrik anderer macOS-Versionen). CI auf
anderen Macs: Tests rendern mit dem lokalen System; Abweichungen faellen vorwiegend `idealWidthOfRegularRowFitsBudget`.

**Sicherheit.** Reine Layout-Aenderung. Keine neuen Eingaben, Netzwerkzugriffe, Berechtigungen,
Entitlements, Secrets oder Signier-Aenderungen.

**Schreibstil.** In allen neuen und geaenderten Dateien weder " — " noch " -- " (grep, 0 Treffer in den
hinzugefuegten Zeilen und in `docs/v4.1.1/0*.md`). Keine Debug-Reste (`print`, `.border`).

---

## 5. Plan-Erfuellung (sc:reflect)

| Plan | Code | Ergebnis |
|---|---|---|
| L1 Abstand 6, Toggle ohne fixedSize, 0.75, Prioritaeten, Spacer min 4, maxWidth | `PanelLayout.swift:107, 168-175`, `RoutingControls.swift` `launchToggle` | erfuellt (Prioritaet 0 implizit statt explizit, gleichwertig) |
| L1 Rueckbau ScrollViewFixer, scrollIndicators, contentMargins-Kommentar, pairRow | Diff | erfuellt |
| L1 AddDeviceRow behalten | `DeviceCardView.swift` | Begruendung nicht haltbar, siehe W1 |
| L2 drei Varianten, Slots ohne Duplikation, Anker intakt | `PanelLayout.swift:158-194` | erfuellt, Anker per Probe belegt |
| L3 PanelColumn, Breite fest, Hoehe intrinsisch | `PanelLayout.swift:54-88`, `MenuBarView.swift:38, 123` | erfuellt |
| Testplan 1 bis 7 | `PanelLayoutTests.swift` | erfuellt |

Wurzel geloest: ja. L1 entfernt die Ueberbreite, L3 macht den Mechanismus (Zentrierung des zu breiten
Stapels) unmoeglich.

---

## 6. Skills

| Skill | Lauf | Ergebnis |
|---|---|---|
| `code-review` (max, Report) | gelaufen (nach Abbruch am Nutzungslimit per SendMessage fortgesetzt) | 2 Nit im Umfang, 9 ausserhalb (3 wichtig), siehe 8a |
| `simplify` | gelaufen, nur Analyse, inline (keine Agenten, keine Fixes) | N1 bis N6, W1 (Altitude) |
| `security-review` | **fehlgeschlagen**: benoetigt Git-Repo als Arbeitsverzeichnis | manuell ersetzt (Abschnitt 4, Sicherheit) |
| `sc:analyze` | gelaufen, inline | N4, N12, Sicherheit |
| `ponytail-review` | gelaufen | N1, N2, N3, N6, N10, N13 |
| `impeccable` (Audit) | Setup nicht ausgefuehrt (PRODUCT.md fehlt, `teach` wuerde Dateien schreiben; Skill webzentriert), Kriterien inline angewandt | N7, N8, N9, VoiceOver/Tastatur |
| `ui-ux-pro-max` | nicht gestartet (durch `impeccable` abgedeckt) | |
| `sc:reflect` | gelaufen, inline (Serena nicht geladen, keine Memory-Schreibzugriffe) | Abschnitt 5 |

---

## 7. Abgleich mit dem Selbst-Audit (`04`)

Zustimmung: Diagnose, Plan-Erfuellung L1 bis L3, Testzahlen (77 plus 133, selbst reproduziert),
Build ohne Warnung, N1, N2, N4, N5, N6, N7.

Abweichung bzw. uebersehen:
- AddDeviceRow-Workaround aus `d093f30` gehoert zur selben widerlegten Hypothese (W1); Selbst-Audit und
  Plan nennen "eigene Ursache" ohne Beleg.
- Marketing-Inhalt in `docs/v4.1/README.md` im Arbeitsbaum (W2) nur als "vorher offen" vermerkt, ohne
  Warnung vor dem Mitcommitten.
- Klassischer Scroller nach Entfernen von `.scrollIndicators(.never)` (W3) nicht als Pruefpunkt am Geraet.
- Hover-Anker bei versteckten `ViewThatFits`-Varianten: Selbst-Audit behauptet "intakt" ohne Beleg; hier
  per Probe belegt.
- L2 praktisch kaum erreichbar wegen fester Schriftgroessen (N6), Selbst-Audit spricht von "groesserer Metrik".

---

## 8. Selbst ausgefuehrte Pruefungen

| Befehl | Ergebnis |
|---|---|
| `swift test --package-path v4/AudioRouterKit --scratch-path <scratchpad>` | 77 swift-testing in 12 Suites gruen, 133 XCTest gruen |
| `xcodebuild ... -configuration Debug CODE_SIGNING_ALLOWED=NO -derivedDataPath <scratchpad> build` | BUILD SUCCEEDED, keine `warning:`-Zeile |
| `xcodebuild ... test` (gleiche Optionen) | TEST SUCCEEDED, 77 swift-testing gruen inkl. beider PanelLayout-Suites |
| Probe `ViewThatFits` (Scratchpad `probe/main.swift`) | versteckte Varianten: kein `onAppear`, keine Preferences |
| grep Rueckstaende, Schreibstil, Debug | keine Treffer (ausser erklaerendem Kommentar) |
| `git status` nach allen Laeufen | unveraendert bis auf diese Datei |

---

## 8a. Nachtrag: Ergebnis `code-review` (max, Report-Modus)

Der Fork brach zunaechst am Nutzungslimit ab und wurde nach dem Reset per SendMessage
fortgesetzt (Repo-Pfad explizit). Er hat nichts geaendert. Eigene Gegenpruefung je Punkt in Klammern.

Im Umfang des 1b-Fixes (beide Nit, schaerfen meine N8 und N9):
- **CR1 (Nit)** `RoutingControls.swift:333` mit `PanelLayout.swift:159`: "Support" gegen "Close"
  (ca. 15 pt schmaler) loest eine neue `ViewThatFits`-Auswahl aus. Probe des Forks: bei Schrift 12
  bis 13 pt (Metrik 9 bis 18 % breiter) springt der Footer beim Oeffnen des Tip Jar von zwei auf eine
  Reihe und zurueck. Fix: Breite vom Zustand entkoppeln (unsichtbares "Support" im `ZStack` hinter
  "Close"). (Plausibel, deckt sich mit N9.)
- **CR2 (Nit)** `RoutingControls.swift:417` und `:241`: Bubble mit festem y = -34 ab Oberkante des
  ganzen Footers; in Variante C stehen Tipps der unteren Reihe ueber der oberen Reihe und ueberdecken
  sie. Fix: `minY` mit in `FooterTipAnchorKey` liefern oder ein Overlay je Reihe. (Deckt sich mit N8.)
- Widerlegt vom Fork (deckt sich mit meinen Proben): Divider horizontal, versteckte Varianten ohne
  Preferences, ScrollView-Hoehe identisch, Test-Nachbildung entspricht `FooterRow`.

Ausserhalb des 1b-Umfangs (Branch-Commits und Doku), release-relevant:
- **CR3 (Wichtig)** `v4/AudioRouterKit/Sources/AudioRouterKit/FanOutEngine.swift:1435-1444`
  (`computeSlotAppliesVol`): jeder Slot auf dem Default-Geraet bekommt Faktor 1.0, sobald
  `defaultHasHardwareVolume`. `VolumeTracker.swift:298-312` zaehlt aber auch ein Geraet mit
  Volume nur auf Kanal-Element 1 als Hardware-Volume, und `setSystemVolume` schreibt nur
  Elemente 1 und 2 (`VolumeTracker.swift:469-471`). Szenario: Mehrkanal-Interface, Paare 1-2 und
  3-4, Systemlautstaerke 30 %: Paar 3-4 laeuft voll (ca. 10 dB lauter) und ignoriert die
  Lautstaerketasten. (Code-Stellen von mir verifiziert; Hoerprobe steht aus.) Fix: Element in die
  Entscheidung geben, Geraete-weites 1.0 nur bei `kAudioObjectPropertyElementMain`, bei Element 1
  alte Regel `channelOffset == 0`; danach Hoerprobe.
- **CR4 (Wichtig)** Personenbezogene Daten im oeffentlichen Repo: E-Mail-Adressen der Melder in
  `docs/v4.1.1/01-bug1b-fix-log.md:11` (bereits in `ae472c5` committet) und
  `docs/v4.1.1/00-overview.md:20, :46` (ungetrackt, nicht gitignoriert, von mir per
  `git check-ignore` geprueft), dazu ein Ortsname. Fix: durch Case-IDs ersetzen, `ae472c5` ist
  Branch-Spitze und ungepusht, also per amend bereinigen; `00-overview.md` erst danach aufnehmen.
- **CR5 (Wichtig)** `docs/v4.1/README.md:258-263`: Reddit-Strategie, verstoesst gegen die
  Marketing-Regel (= mein W2).
- **CR6 (Nit)** `docs/v4.1/README.md:251`: "noch nicht gepusht" ist laut Fork veraltet (origin/main
  bereits auf `82999c3`).
- **CR7 (Nit)** `DeviceCardView.swift:403`: `.menuIndicator(.hidden)` aus `d093f30` (= mein W1),
  Kommentare `:389-391` und `:405-407` widersprechen sich.
- **CR8 (Nit)** `WaveHeaderView.swift:215`: `lineWidth` 1.5 auf `step + 1.0` (Bug 1a); Balken
  verschmelzen, sichtbare Abweichung von 4.1. Fix: 1.5, Rand ist durch Zusatz-Samples plus Clip gedeckt.
- **CR9 (Nit)** `v4/ARCHITECTURE.md:131`, `FanOutEngine.swift:1413-1427`: "widerlegt" als Tatsache,
  obwohl ungemessen (Regel "Doku-Zusagen nur belegt").
- **CR10 (Nit)** `VolumeScalingTests.swift:274`: Flags hart kodiert, `computeSlotAppliesVol` wird
  nicht aufgerufen.
- **CR11 (Nit)** `WaveformGeometryTests.swift:142, :147`: Kommentar "kein clip", "lineWidth == step"
  widerspricht dem Produktivcode.

Auswirkung auf das Urteil: Der 1b-Fix selbst bleibt "freigeben mit Auflagen". Fuer einen Merge
bzw. ein Release des ganzen Branches kommen CR3 (Hoerprobe, Fix) und CR4 (PII aus Repo und
Historie) als Auflagen hinzu.

---

## 9. Nur am Geraet pruefbar

1. Pixelmasse nach Plan (f) auf macOS 26.7.3 (UI-Melder) und am eigenen Mac: Waveform 47 bis 685 px, Cards 75 bis 657 px.
2. Einstellung "Bildlaufleisten: Immer" bzw. Maus angeschlossen (W3).
3. 45+ Zeilen: Scrollen, Hoehendeckel, Start/Stop-Knopf oben erreichbar; Idle gegen Aktiv; aufgeklappte Card; Tip Jar offen.
4. VoiceOver-Reihenfolge und Tab-Fokus im echten Panel (AX-Baum headless nicht auslesbar); VoiceOver darf keine versteckte Variante ansagen.
5. "Add device" nach Rueckbau von W1 (Linksbuendigkeit, Chevron).
6. Hover-Bubbles ueber jedem Footer-Element, auch in Variante C (nur mit abweichender Metrik erreichbar).
