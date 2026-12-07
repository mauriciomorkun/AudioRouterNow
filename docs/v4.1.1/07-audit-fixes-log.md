# v4.1.1: Protokoll Audit-Fixes (Befunde A bis D)

Stand: 2026-12-04
Plan: `06-plan-audit-fixes.md`. Selbst-Pruefung: `08-self-audit-2.md`.
Branch `fix/tahoe-ui-v4.1.1`, HEAD `ae472c5`. Keine Commits, kein amend, kein Push, Index leer.

Kommandos: `swift test --package-path v4/AudioRouterKit --scratch-path <scratchpad>`;
`xcodebuild -project v4/AudioRouterNow4.xcodeproj -scheme AudioRouterNow4 -configuration Debug
-destination 'platform=macOS' -derivedDataPath <scratchpad> CODE_SIGNING_ALLOWED=NO
CODE_SIGN_IDENTITY="" build` bzw. `test`. Abgeleitete Daten nur im Scratchpad.

## Ergebnisse je Stufe

| Stufe | Build | swift-testing | XCTest | xcodebuild test |
|---|---|---|---|---|
| Baseline | SUCCEEDED, 0 Warnungen | 77 in 12 Suites | 133 | (laut `05` gruen) |
| nach A | SUCCEEDED (*) | 77 in 12 Suites | 133 | SUCCEEDED, 77 / 133 |
| nach D | SUCCEEDED (*) | 81 in 13 Suites | 133 | SUCCEEDED, 81 / 133 |
| Ende (nach B, C) | SUCCEEDED, 0 Warnungen | 81 in 13 Suites | 133 | SUCCEEDED, 81 / 133 |

(*) Einzige Zeile mit "warning:" ist der Hinweis des Werkzeugs `appintentsmetadataprocessor`
("Metadata extraction skipped, no AppIntents.framework dependency found"), keine Swift-Warnung;
erscheint nur bei inkrementellen Builds.

---

## A: AddDeviceRow auf V2-Stand von 4.1

Basis: Tag `v4.1` (existiert). `git diff v4.1 -- v4/AudioRouterNow4/UI/DeviceCardView.swift`
zeigte vorher genau einen Hunk (`AddDeviceRow`), Zeile fuer Zeile identisch mit `git show d093f30`.

Zurueckgenommen (alle aus `d093f30`, Nachricht "Closes Bug 1b"):

| Zeile vorher | Inhalt | Aktion |
|---|---|---|
| :389-391 | Kommentar ".frame ... erzwingt die Linksbuendigkeit ..." | entfernt |
| (fehlte) | `Spacer()` im Label-HStack | wieder eingefuegt (Stand 4.1) |
| :396 | `.frame(maxWidth: .infinity, alignment: .leading)` am Label | entfernt |
| :403 | `.menuIndicator(.hidden)` | entfernt, Pfeil wieder sichtbar |
| :405-407 | Kommentar ".frame MUSS ausserhalb des Menu stehen ..." | entfernt |
| :408 | `.frame(maxWidth: .infinity)` am Menu | entfernt |

Neu: dreizeiliger Kommentar vor `.menuStyle` (`DeviceCardView.swift:399-401`), der festhaelt,
dass der Pfeil laut C3 mit V2 sichtbar bleibt und 1b im Footer lag.

Ergebnis: `git diff v4.1 -- DeviceCardView.swift` zeigt nur diese 3 Kommentarzeilen.

Eigenstaendig sinnvolle Teile von `d093f30`: keine behalten. Die Linksbuendigkeit ist in 4.1
ueber `Spacer()` gegeben und wurde in C3 mit V2 am Geraet abgenommen; die Behauptung "Spacer
wird von `.borderlessButton` ignoriert" ist nirgends belegt (Fix-Log zeigt fuer 1b eine andere
Ursache). `.menuIndicator(.hidden)` aenderte die abgenommene Oberflaeche.

Unberuehrt (V2): Menue-Inhalt `DeviceCardView.swift:361-386` (deaktivierter Toggle mit Haken
fuer hinzugefuegte Paare, `AddDeviceMenuModel.allAddedNotice` = "All outputs are added."
deaktiviert, `AddDeviceMenuModel.swift:150`).

## D: Support-Pille mit stabiler Breite

- `v4/AudioRouterKit/Sources/AudioRouterKit/PanelLayout.swift`: neuer Baustein
  `WidthReservingStack<Content, Reserve>` (Abschnitt "WidthReservingStack", :116-151).
  ZStack: Reserve-Varianten in innerem ZStack mit `.hidden()` und `.accessibilityHidden(true)`,
  sichtbarer Inhalt darueber. Breite = breiteste Variante, ohne fest eingetragenes Wort.
- `v4/AudioRouterNow4/UI/RoutingControls.swift`: `supportPill` (:318-358) nutzt den
  Baustein; reserviert beide Zustaende (Icon und Wort). Neue Funktion
  `supportPillContent(open:)` (:358-369) mit unveraendertem Inhalt (gleiche Symbole,
  Schriften, `lineLimit`, `fixedSize`, gleicher Ausdruck `Text(open ? "Close" : "Support")`).
  `tracked(.support, ...)`, `.accessibilityLabel`, Farben, Hover-Fuellung, Padding,
  `minHeight`, `contentShape` unveraendert an ihrer Stelle.
- `v4/AudioRouterKit/Tests/AudioRouterKitTests/PanelLayoutTests.swift`: Nachbildung der Pille
  (`supportPillContent`, `supportPill(open:reserved:...)`), Footer-Nachbildung um
  `tipJarOpen` erweitert und auf die Pille mit Breitenhalter umgestellt (wie App). Neue Suite
  "PanelLayout: Support-Pille mit stabiler Breite" mit 4 Tests:
  1. gleiche Breite offen/geschlossen und gleich der breitesten Variante (11, 13, 15 pt),
  2. Gegenprobe ohne Breitenhalter: Breiten verschieden,
  3. Lokalisierung: laengeres Wort bestimmt die Breite,
  4. Footer liefert offen und geschlossen dieselbe Groesse (Schrift 11 bis 18 pt, Vorschlag 292/260/220).

Mutationsprobe: Baustein voruebergehend ohne Reserve (nur `content`): Tests 1, 3, 4 schlagen
fehl (9 Issues, u.a. Footer bei 11, 12, 12.5, 13 pt), Test 2 gruen. Danach Datei
wiederhergestellt (`cmp` gegen Sicherung im Scratchpad: identisch).

Warum Nachbildung: `FooterRow` braucht `EngineController` (Login-Item- und Audio-Seiteneffekte),
im Paket nicht instanziierbar; gleiche Begruendung wie im Kopf von `PanelLayoutTests.swift`.

## B: Reddit-Block aus der README

- Block `docs/v4.1/README.md:258-263` (Ueberschrift "Reddit-Kommentar-Entwurf (27.11.2026)"
  plus 4 Zeilen) samt Leerzeile entfernt. `git diff --stat`: vorher +52, jetzt +45 Zeilen;
  die uebrigen Zusatzabschnitte (Landing Page, Video, Push-Status) unangetastet.
- Unveraendert abgelegt in `docs/marketing/outreach-4.1/reddit-kommentar-notiz-2026-11-27.md`
  (mit Herkunftskommentar). `git check-ignore -v`: `.gitignore:79:docs/marketing/`.
- Beobachtet, nicht geaendert: README "Vier Commits auf `main` lokal, noch nicht gepusht"
  (ca. :251). Lokale Tracking-Referenz: `git rev-parse main origin/main` beide `82999c3`,
  `git branch -r --contains 82999c3` zeigt `origin/main`. Die Aussage ist also nach lokalem
  Stand veraltet (ohne `git fetch` geprueft).

## C: Personendaten der Melder

Ersetzt:

| Datei:Zeile | vorher | nachher |
|---|---|---|
| `docs/v4.1.1/00-overview.md:20` | Name, E-Mail, Ort (Audio-Melder) | `CASE-004-B (Kontaktdaten nur in der lokalen Feedback-Akte, siehe unten)` |
| `docs/v4.1.1/00-overview.md:46` | Name, E-Mail (UI-Melder) | `UI-Melder (keine Case-ID vergeben; ...)` |
| `docs/v4.1.1/01-bug1b-fix-log.md:11` | Name, E-Mail (UI-Melder) | wie oben |

Case-IDs: `CASE-004-B` existiert (`feedback/CASE-004-B_*.md`, gitignoriert). Fuer den UI-Melder gibt
es keine Case-ID (`feedback/README.md`, `docs/support/` durchsucht), daher "UI-Melder".

Nachgrep (`git grep --untracked -i -w` auf Nachnamen, E-Mail-Teile, Ort; E-Mail-Muster in
`docs/` und `v4/`; `grep -l` ueber `git ls-files` plus ungetrackte nicht ignorierte Dateien):
in der Doku 0 Treffer, keine fremden E-Mail-Adressen in `docs/` und `v4/`. Verbleibend (ausser
Auftrag, nicht geaendert): Nachname von CASE-004-B in
`v4/AudioRouterKit/Sources/AudioRouterKit/FanOutEngine.swift:592, :1414` und
`v4/AudioRouterKit/Tests/AudioRouterKitTests/VolumeScalingTests.swift:47`.

Historie (`git log --all -S`, `--grep`), nicht umgeschrieben:

| Daten | Commit | Branch |
|---|---|---|
| E-Mail und Name des UI-Melders | `ae472c5` (Datei `01-bug1b-fix-log.md`) | `fix/tahoe-ui-v4.1.1` |
| Nachname des Audio-Melders (Code-Kommentar und Commit-Nachricht) | `c1150cc` | `fix/tahoe-ui-v4.1.1`, `fix/case-004-multi-pair-offset` |
| E-Mail und Ort des Audio-Melders | in keinem Commit (`00-overview.md` ist ungetrackt) | |
| Vorname des UI-Melders in Commit-Nachrichten | `d093f30`, `6c4d30b`, `cbf3800` sowie Branchname | |
