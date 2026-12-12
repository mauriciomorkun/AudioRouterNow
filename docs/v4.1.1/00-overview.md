# AudioRouterNow v4.1.1 - Uebersicht

Stand: 2026-12-07, Nachtraege 2026-12-11 und 2026-12-12
Vorgaenger: v4.1 (Build 11), released 2026-11-26
Inhaltsverzeichnis aller Dokumente: [`README.md`](README.md)

> **Nachtrag 12.12.2026:** 4.1.1 (Build 13) ist **veroeffentlicht 12.12.2026** (Angabe des
> Entwicklers; iTunes-Lookup GB 09:32 UTC, andere Storefronts zu dem Zeitpunkt noch 4.1). Push, Tag,
> Merge, GitHub Release und Benachrichtigungen sind offen ([`../v4.1.2/README.md`](../v4.1.2/README.md),
> Abschnitt 0). Chronik: [`18-release-protokoll.md`](18-release-protokoll.md), Lehren:
> [`19-lessons-learned.md`](19-lessons-learned.md).
>
> **Nachtrag 11.12.2026:** Aussage zum Spike widerlegt (Bericht 17, 2.2 und 2.3), Build 13
> hochgeladen am 08.12., Hoerprobe E6 bis E8 ok, Weg A beschlossen; massgeblich ist
> [`docs/v4.1.1/16-uebergabe-naechste-session.md`](16-uebergabe-naechste-session.md).
> Der Fall des Audio-Melders (CASE-004-B) ist mit Build 13 nicht behoben
> ([`17-analyse-feedback-2-und-plan.md`](17-analyse-feedback-2-und-plan.md)); der Fix unten gilt nur
> fuer Standardgeraete mit Hauptregler.

---

## Status auf einen Blick

| Punkt | Stand |
|---|---|
| Fix CASE-004-B (Audio) | umgesetzt, committet; Hoerprobe am Vormittag des 07.12.2026: laut Entwickler keine Auffaelligkeiten, Einzelschritte nicht gemessen oder protokolliert, Build vor der W2-Absicherung, CASE-004-B-Zweig wahrscheinlich nicht beruehrt (`15`, Abschnitt 4). Hoerprobe Build 13 mit der NI Audio 4 DJ am 08.12.2026: E6 bis E8 ok (Aussage des Entwicklers, nicht gemessen); E5, E9, E10 nicht belegt (`11`, Teil E-neu). Fall des Audio-Melders mit Build 13 **nicht** behoben (Rueckmeldung 11.12.2026, `17`) |
| W2 (Geraete nur mit Kanalreglern) | im Code abgesichert in Build 13 (`4b8d7e2`), Unit-Tests, am Geraet nicht geprueft; Restrisiken in `16` |
| Fix Tahoe-UI (UI-Melder), Bug 1a, 2, Icon | umgesetzt, committet; am Entwickler-Mac sichtbar behoben (Waveform bis an beide Raender, Titel lesbar), weitere Zustaende offen |
| Fix Tahoe-UI, Bug 1b (Inhalt nach links verschoben) | Ursache gemessen und behoben (Versuch 9), committet; am 07.12.2026 auf dem Entwickler-Mac reproduziert (Store 4.1: Cards-Rand 9/47 px) und behoben (4.1.1: 28/28 px); Mac des UI-Melders ungeprueft |
| Branch | `fix/tahoe-ui-v4.1.1` (enthaelt `fix/case-004-multi-pair-offset`), darauf `release/4.1.1` mit 4.1.1 (13); lokal, nicht gepusht |
| Tests am Commit-Stand | Build 13 (`29130cb`): 81 swift-testing plus 155 XCTest gruen, `xcodebuild test` 236 Tests; vorher (`b85c87d`) 81 plus 133 |
| Archiv | "AudioRouterNow4 07-12-2026, 11.44", 4.1.1 (13), massgeblich, am 08.12.2026 um 20:19 zu App Store Connect hochgeladen, veroeffentlicht 12.12.2026; "10.53" (Build 12) ueberholt; ob Build 12 hochgeladen wurde, ist unbekannt |
| Audits | Selbst-Audit plus zwei unabhaengige Audits fuer Bug 1b und die Audit-Fixes (`04`, `05`, `08`, `09`) |
| Push | offen, nur auf Anweisung des Nutzers, einzeln per Refspec; der UI-Melder kann seit der Veroeffentlichung (12.12.2026) pruefen, Benachrichtigung offen |
| Offene Punkte | Erstes To-do: [`16-uebergabe-naechste-session.md`](16-uebergabe-naechste-session.md); alle Punkte: [`10-offene-punkte.md`](10-offene-punkte.md), Geraetetest: [`11-geraetetest-checkliste.md`](11-geraetetest-checkliste.md) |

v4.1.1 ist ein Bugfix-Update ohne neue Features (Tahoe-UI; CASE-004-B nur als Teilfall Hauptregler, der Fall des Audio-Melders ist nicht behoben).

---

## Enthaltene Fixes

### Fix 1: CASE-004-B (Audio-Abschwaechung bei Multi-Output)

**Reporter:** CASE-004-B, im Folgenden Audio-Melder (Kontaktdaten nur in der lokalen Feedback-Akte)
**Gemeldet:** 2026-11-30
**Branch:** `fix/case-004-multi-pair-offset` (Vorfahre von `fix/tahoe-ui-v4.1.1`)
**Commits:** `c1150cc` (Kern-Fix), `a76cca8` (Audit-Cleanup), `b85c87d` (Kommentare und
Testname ohne Melder-Verweis, keine Logik)

**Symptome:**
- Ca. 20 dB Abschwaechung bei Routing auf ein zweites Output-Paar (z.B. SPDIF 5+6) auf
  demselben Multi-Channel-Interface
- 1-Sekunden-Lautstaerke-Spike beim Hinzufuegen oder Entfernen eines Output-Paares (Nachtrag
  11.12.2026: Ursache ist die Luecke beim Neuaufbau mit `.mutedWhenTapped`, kurzes Originalsignal,
  nicht der Faktor; `17`, Abschnitte 2.2 und 2.3; nicht behoben, vorgesehen fuer 4.1.2)

**Root Cause:**
`computeSlotAppliesVol` in `FanOutEngine.swift` schuetzte mit der Bedingung
`channelOffset == 0` nur das primaere Stereo-Paar vor doppelter Lautstaerke-Anwendung.
Ein zweites Paar auf demselben Geraet (channelOffset != 0) bekam `vol^2`, weil der
Hardware-VolumeScalar geraeteweit wirkt (sofern das Geraet einen Hauptregler hat, siehe W2).

**Fix:**
Bedingung von `uid == defaultOutputUID && channelOffset == 0` auf `uid == defaultOutputUID`
reduziert. Alle Paare desselben Default-Geraets bekommen Faktor 1.0. ~~Laut Commit-Nachricht
von `c1150cc` entfaellt damit auch der Spike (Faktor bleibt ueber Aggregate-Neuaufbauten
konstant, per Test belegt, am Geraet ungeprueft).~~ **Widerlegt (11.12.2026):** Der Faktor wird
einmal pro Aufbau berechnet, waehrend Abbau und Wartezeit gibt es keinen IOProc; der Spike ist die
Luecke beim Neuaufbau (Originalsignal ueber `.mutedWhenTapped`), der Test prueft nur Arithmetik
(`17`, Abschnitte 2.2 und 2.3). Der Fix aendert am Spike nichts.

**Tests:** 60 swift-testing + 133 XCTest zum Zeitpunkt des Fixes (+6 neue Tests in
`VolumeScalingTests.swift`).
**Feedback-Akte:** `feedback/CASE-004-B_*.md` (lokal, gitignoriert)
**Nachtrag:** W2 (Geraete nur mit Kanalreglern) in Build 13 abgesichert (`4b8d7e2`, Plan `15`),
siehe `10-offene-punkte.md`, Abschnitt 2. Hoerprobe Build 13 am 08.12.2026: E6 bis E8 ok (nur NI
Audio 4 DJ, Geraet mit Hauptregler, nicht gemessen).

---

### Fix 2: Tahoe UI-Bugs (Waveform, Inhalt, Titel, Icon)

**Reporter:** UI-Melder (keine Case-ID vergeben; Kontaktdaten nur in der lokalen Support-Ablage)
**Gemeldet:** 2026-11-30, macOS Tahoe 26.7.3
**Branch:** `fix/tahoe-ui-v4.1.1`

**Symptome:**
1. Bug 1a: Waveform-Graph zeigt rechts einen Leerstreifen (soll rand-zu-rand gehen)
2. Bug 1b: Inhalt (Cards, Buttons, Slider) rechts weiter vom Panelrand als links
3. Bug 2: Titel "AudioRouterNow" unsichtbar auf dunklem Header-Hintergrund (Tahoe Vibrancy)
4. Waveform-Icon neben dem Titel ebenfalls potenziell unsichtbar

**Ursachen und Fixes:**

| Bug | Ursache | Fix | Commit |
|---|---|---|---|
| 1a | Spaltenbreite der Waveform, Rand-Interaktion | `columnStep`, Clip auf Canvas, `lineWidth: step + 1.0` | `cbf3800` bis `9381f95` |
| 1b | Footer meldete Idealbreite ueber 292 pt (Nachbildung 316 pt), Root-VStack breiter als 320 pt, `.frame(width: 320)` zentrierte, alles rutschte nach links | L1 Footer schrumpft, L2 `ViewThatFits` (drei Varianten), L3 `PanelColumn` (feste Breite 320 pt), Rueckbau der Versuche am ScrollView | `7ea5075` |
| 2 | Vibrancy-Farbe `.primary` loest unter Liquid Glass dunkel auf | `.foregroundStyle(.white)` | `cbf3800` |
| Icon | `Color.secondary` ebenso | `.white.opacity(0.6)` | `23e0a10` |

Bug 1b: Die acht frueheren Commits auf dem Branch setzten fuer 1b am ScrollView an
(`.scrollIndicators`, `.contentMargins`, `ScrollViewFixer`) und blieben ohne Wirkung.
Die Ursache lag ausserhalb des vermuteten Bereichs. Details und Lehren:
[`01-bug1b-fix-log.md`](01-bug1b-fix-log.md).

**Audit-Fixes A bis D** (ebenfalls in `7ea5075` bzw. in der Doku): A Add-device-Menue auf den
Stand von 4.1 zurueck, B Marketing-Block aus `docs/v4.1/README.md` entfernt, C Personendaten aus
dem Repo entfernt, D Support-Pille mit stabiler Breite (`WidthReservingStack`). Siehe `06` bis `09`.

**Belege:** Pixelmessung per `ImageRenderer` mit echter Panelbreite (Card-Rand vorher 4/52 px,
nachher 28/28 px), `evidence/`. Neue Tests in `PanelLayoutTests.swift` (67 auf 81 swift-testing).

---

## Pruefstand

- Selbst-Audit L1 bis L3: `04-self-audit.md`
- Unabhaengiger Audit (alle Review-Skills): `05-audit-all-skills.md`
- Audit-Fixes A bis D: Plan `06`, Protokoll `07`, Selbst-Pruefung `08`, unabhaengiger Audit `09`
- Historie der unpushed Commits von Klarnamen und E-Mail-Adressen bereinigt und
  unabhaengig geprueft (06./07.12.2026, Pruefprotokoll ausserhalb des Repos)
- Am Geraet (07.12.2026, Entwickler-Mac, macOS 26.7.3): Vergleich Store-Version 4.1 gegen
  Test-Build 4.1.1, gleicher Mac, gleiches Geraet, aktiver Zustand. 4.1 zeigt die Verschiebung
  (Cards 55 bis 638 px, Rand 9/47 px, Waveform und Trennlinien enden bei 666 px, Footer ca.
  311 pt breit), 4.1.1 nicht (Cards 74 bis 657 px, Rand 28/28 px, Waveform bis 683 px, Footer
  ca. 291,5 pt). Messung und Bilder: `evidence/geraet-2026-12-07-*`. Hoerprobe CASE-004-B laut
  Entwickler ohne Auffaelligkeiten. Restrisiko in `10-offene-punkte.md`, Abschnitt 1b

---

## Ausstehend vor Release (Stand 12.12.2026: veroeffentlicht, Reste siehe `../v4.1.2/README.md`, Abschnitt 0)

- [x] Verifikation UI auf dem Entwickler-Mac (macOS 26.7.3), aktiver Zustand, Teil A der Checkliste
      (07.12.2026). Weitere Zustaende (B, C, D) nicht geprueft, siehe `11-geraetetest-checkliste.md`.
      Der UI-Melder ist kein Beta-Tester und kann erst nach Veroeffentlichung pruefen.
- [x] Store-Version 4.1 auf dem Entwickler-Mac zum Vergleich geoeffnet (Teil 0, V1, 07.12.2026)
- [x] Hoerprobe am Vormittag (Ch1-2 und Ch3-4, Systemlautstaerke 31 %): laut Entwickler keine
      Auffaelligkeiten, Einzelschritte nicht gemessen oder protokolliert. Ueberholt als Beleg fuer
      CASE-004-B: Build vor der W2-Absicherung, Zweig wahrscheinlich nicht beruehrt
- [ ] Push des Branches (nur auf Anweisung, einzeln per Refspec)
- [x] `release/4.1.1` vom bereinigten Stand angelegt (07.12.2026, enthaelt beide Fix-Branches)
- [x] Build-Nummer 11 auf 12, Version 4.1.1 (`76003b7`) (ueberholt durch Build 13)
- [x] CHANGELOG-Abschnitt 4.1.1 (12) ohne Datum, RELEASE_NOTES-Abschnitt 4.1.1 angelegt (`8316a52`, seit `29130cb` auf Build 13)
- [x] Archiv Build 12 gebaut, Preflight ohne Abbruch (07.12.2026, `14-release-vorbereitung.md`) (ueberholt)
- [x] W2 im Code abgesichert, Build 12 auf 13, neues Archiv 4.1.1 (13) (07.12.2026, `15-plan-w2-kanalregler.md`)
- [x] Komplete Audio 6 MK2 wieder am USB-Bus (08.12.2026 abends; `16`, Verlauf, ohne ioreg-Protokoll; `11`, E-neu), Ursache des Ausfalls offen
- [x] Hoerprobe Build 13: E6 bis E8 ok (08.12.2026, nicht gemessen); E5, E9, E10 nicht belegt (`11`, Teil E-neu)
- [ ] Anmeldeobjekte pruefen (`16`, Schritt 3)
- [x] CHANGELOG und RELEASE_NOTES datiert (12.12.2026)
- [x] Upload Archiv 11.44 (Build 13) am 08.12.2026, 20:19
- [x] Einreichung und Veroeffentlichung (Weg A, Build 13): veroeffentlicht 12.12.2026 (Angabe des Entwicklers); Datum der Einreichung nicht im Repo belegt
- [ ] TestFlight: Trinkgelder und "What to Test" nach `13`, Abschnitt 3 (Stand unbekannt, Entwickler fragen)
- [ ] Benachrichtigung an den UI-Melder und den Audio-Melder (CASE-004-B; dem Audio-Melder sagen, dass 4.1.1 seinen Fall nicht behebt)
- [ ] Seit Veroeffentlichung offen: beim UI-Melder nachfragen, ob die Darstellung auf seinem Mac stimmt
      (erst dann ist Bug 1b auf seinem Geraet bestaetigt)
