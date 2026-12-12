# v4.1.1: Release-Protokoll

Stand: 2026-12-12. Branch `release/4.1.1`, Inhaltsstand `5bd20dc`, Commit nach `59f87a9` und `c7939a3` (Elternteil von `7185fa2` ist `c7939a3`, geprueft per `git log`). Nur Doku.

Kennzeichnung: **belegt** (Commit, Datei, Log, Lookup), **Entwickleraussage** (vom Entwickler
mitgeteilt, im Repo nicht gemessen oder protokolliert), **nicht belegt** (weder im Repo noch
mitgeteilt). Zeiten in Ortszeit (MEZ), ausser wo UTC angegeben ist. Commit-Zeiten sind Autordaten
laut `git log`.

---

## 1. Ergebnis

AudioRouterNow 4.1.1 (Build 13) ist **veroeffentlicht 12.12.2026** im Mac App Store.

- Quelle: Entwickleraussage (Freigabe in App Store Connect am 12.12.2026) und iTunes-Lookup vom
  12.12.2026 fuer die GB-Storefront: Version 4.1.1, `currentVersionReleaseDate`
  2026-12-12T09:32:14Z.
- Propagation: DE und US lieferten zum Zeitpunkt des Lookups noch 4.1 (Cache). Dass alle
  Storefronts 4.1.1 ausliefern, ist **nicht belegt**.
- Inhalt: Tahoe-UI-Fixes (UI-Melder), Lautstaerke fuer Standardgeraete mit Hauptregler bzw.
  Kanalreglern, Launch-at-Login-Reset, Known issues. Der Fall des Audio-Melders (CASE-004-B) ist
  **nicht** behoben (`17-analyse-feedback-2-und-plan.md`).
- Nicht erledigt: Push, Tag `v4.1.1`, Merge nach `main`, GitHub Release, Benachrichtigung von
  UI-Melder und Audio-Melder, Landing Page, Aufraeumliste. Liste und Reihenfolge:
  [`../v4.1.2/README.md`](../v4.1.2/README.md), Abschnitt 0.

---

## 2. Chronik

| Datum, Uhrzeit | Etappe | Beleg | belegt / nicht belegt |
|---|---|---|---|
| 01.12. bis 02.12.2026 | Fix CASE-004-B (Hauptregler, alle Paare des Standardgeraets) und erste Tahoe-UI-Fixes (Bug 1a, Bug 2, Icon), acht wirkungslose Versuche zu Bug 1b | `c1150cc` bis `ae472c5`; `01-bug1b-fix-log.md` | belegt (Commits) |
| 07.12.2026, 05:35 | Ursache Bug 1b gemessen (Footer-Ueberbreite) und behoben | `7ea5075`; `02`, `03` | belegt |
| 06./07.12.2026 | Historie der ungepushten Commits von Klarnamen und E-Mail-Adressen bereinigt, Melder- und Kontakt-Kuerzel durch Rollenbezeichnungen ersetzt (mehrere Durchgaenge) | `12-melder-rollenbezeichnungen.md`; `10`, Abschnitt 4 (N4) | belegt (Doku); Pruefprotokoll liegt ausserhalb des Repos |
| 07.12.2026, 10:37 | Vergleich Store 4.1 gegen Test-Build 4.1.1 am Entwickler-Mac: Bug 1b in 4.1 reproduziert (Cards-Rand 9/47 px), in 4.1.1 behoben (28/28 px) | `8729249`; `evidence/geraet-2026-12-07-messung.txt` | belegt (Messung am Screenshot) |
| 07.12.2026, 10:51 bis 10:56 | Version 4.1.1, Build 12, Archiv "10.53" | `76003b7`, `e06e34e`, `8316a52`, `247af4f`; `14`, Abschnitte 1 bis 8 | belegt; Build 12 ueberholt, ob hochgeladen: nicht belegt |
| 07.12.2026, 11:42 bis 11:44 | W2-Absicherung (Software-Daempfung nur fuer nachweislich hardwaregeregelte Kanaele), Build 13 | `4b8d7e2`, `a8dff91`, `29130cb`; `15-plan-w2-kanalregler.md` | belegt |
| 07.12.2026, 11:44 | **Archiv Build 13** "AudioRouterNow4 07-12-2026, 11.44" aus HEAD `29130cb`, 4.1.1 (13), Tests 81 plus 155 gruen, Preflight ohne Abbruch | `14`, Abschnitt 9 | belegt (PlistBuddy, codesign, Preflight) |
| 07./08.12.2026 | Komplete Audio 6 MK2 nicht am USB-Bus (0 Geraete mit VID 6092 am 07.12., 16:23, und 08.12., 06:00) | `16`, Schritt 0 (Verlauf) | belegt (ioreg, lesend); Zusammenhang mit der App nicht belegt |
| 08.12.2026, ab 18:03 | Hoerprobe Build 13, Runde 1 verworfen (Systemausgabe wahrscheinlich die MacBook-Lautsprecher) | `11`, Teil E-neu; `88f260b` | belegt (Log-Einordnung) |
| 08.12.2026, 18:07 bis 18:08 | Hoerprobe Runde 2: Routing-Neustart 18:07:32, NI Audio 4 DJ als Systemausgabe, **E6 bis E8 ok**; E5, E9, E10 nicht belegt | `11`, Teil E-neu; `88f260b` | Entwickleraussage ("getestet scheint zu funktionieren"), nicht gemessen; nur Geraet mit Hauptregler |
| 08.12.2026, 20:19 | **Upload Build 13** (Archiv 11.44) zu App Store Connect, Organizer "Uploaded to Apple" | `LAUNCH_EXECUTION.md` (lokal, gitignoriert), Eintrag 08.12.2026, 20:19 | Entwickleraussage, lokal protokolliert |
| 08. bis 11.12.2026 | TestFlight: Beta-Pruefung fuer externe Tester, Audio-Melder testet Build 13 | `16`, Stand 11.12.2026 ("TestFlight-Beta-Pruefung lief") | Datum der Freigabe der Beta-Pruefung nicht belegt |
| 09.12.2026, 09:42 bis 09:47 | Store-Texte (Fassung 09.12.) finalisiert und auditiert | `133f1cf`, `124e97c` | belegt; Fassung spaeter ueberholt |
| 11.12.2026 | **Rueckmeldung des Audio-Melders** zu Build 13: Absenkung (Schaetzung ca. 10 dB, ungemessen) bei einem, zwei oder drei Paaren, kurzer Ruecksprung auf den Originalpegel beim Hinzufuegen oder Entfernen, unveraendert gegenueber Build 11 | `17`, Abschnitt 2 | Aussage des Melders, nicht gemessen |
| 11.12.2026, 05:38 | **Analyse Bericht 17**: Build 13 aendert im Software-Modus nichts am Pegel; Ruecksprung ist die Luecke beim Neuaufbau (`.mutedWhenTapped`); fruehere Ursachenangabe falsch (D3); Messplan M1 bis M5 | `5be071a` | belegt am Code (Datei:Zeile in `17`); Ursache der Absenkung offen |
| 11.12.2026, 06:04 bis 06:06 | **Entscheidung Weg A** (Entwickler): 4.1.1 mit unveraendertem Build 13, ehrliche Texte, Known issues; 4.1.2 geplant | `52ba68f`, `5da85dc`, `c4a9ff1`; `13`; `../v4.1.2/README.md` | belegt (Entscheidung laut Doku) |
| 11.12.2026, 06:13 bis 06:15 | **Audit-Zyklus** der Weg-A-Texte, Korrekturen M1 bis M3, G4 bis G10 | `a36d29b`, `94dc98f`, `5bd20dc` | belegt |
| 11.12.2026 | Rueckfrage an den Audio-Melder als Text bereitgestellt | `17`, Abschnitt 7 | Versand und Antwort **nicht belegt** |
| zwischen 11.12. und 12.12.2026 | Version 4.1.1 in App Store Connect angelegt, Texte der Fassung nach `5bd20dc` eingetragen, eingereicht, von Apple freigegeben | Entwickleraussage (eingereichte Texte = `13`) | Zeitpunkte der Einreichung und der Freigabe **nicht belegt** |
| 12.12.2026, 09:32:14 UTC | **Veroeffentlichung** 4.1.1 (Build 13), GB-Storefront | iTunes-Lookup GB; Entwickleraussage | belegt fuer GB; DE und US zu dem Zeitpunkt noch 4.1 |

Audit-Zyklen insgesamt (Belege in den Dateien): Selbst-Audit `04`, unabhaengiger Audit `05`,
Audit-Fixes `06`/`07`, Selbst-Pruefung `08`, unabhaengiger Audit `09`; Audit der Texte 09.12.
(`124e97c`); Audit der Weg-A-Texte 11.12. (`a36d29b` bis `5bd20dc`).

---

## 3. Commits `main..release/4.1.1` (40, Stand `5bd20dc`)

`main` = `origin/main` = `82999c3` (v4.1). Ermittelt per `git log --oneline main..release/4.1.1`.

| Gruppe | Commits | Zweck |
|---|---|---|
| CASE-004-B, Hauptregler | `c1150cc`, `a76cca8` | geraeteweite Hardware-Lautstaerke fuer alle Paare des Standardgeraets; Kommentarstil |
| Tahoe-UI, Versuche Bug 1a und 1b | `cbf3800`, `23e0a10`, `6c4d30b`, `afeadea`, `bbc34d2`, `d093f30`, `9381f95`, `4bd58cd`, `ae472c5` | drei UI-Bugs des UI-Melders, Waveform-Rand, Icon-Farbe, Fix-Log mit acht Versuchen |
| Bug 1b, Ursache und Abschluss | `7ea5075`, `b85c87d`, `4002a73`, `22670bd` | Footer-Ueberbreite behoben, Melder-Verweise aus Code entfernt, Plan, Audits, Belege |
| Verifikation am Entwickler-Mac | `eb740ed`, `6be6e5b`, `eab2fc4`, `8729249`, `614424e` | englische Kartenstatistik, Vergleich Store 4.1 gegen 4.1.1, Hash-Verweise nach Kuerzel-Ersetzung |
| Release-Vorbereitung Build 12 | `76003b7`, `e06e34e`, `8316a52`, `247af4f` | Version 4.1.1 (12), Menueleisten-Icon ins Repo, erste Texte, Doku `14` (ueberholt durch Build 13) |
| W2 und Build 13 | `4b8d7e2`, `a8dff91`, `29130cb` | W2-Absicherung, Build 13, Texte; **Archiv Build 13 aus `29130cb`** |
| Doku bis Upload | `66cf6a7`, `45ea3ec`, `db14490`, `88f260b` | W2 und Build 13 festgehalten, Uebergabe, Hoerprobe E6 bis E8 |
| Store-Texte 09.12. | `133f1cf`, `124e97c` | Texte und Audit-Korrekturen (Fassung ueberholt) |
| Analyse und Weg A | `5be071a`, `52ba68f`, `5da85dc`, `c4a9ff1` | Bericht 17, Texte Weg A, CHANGELOG und RELEASE_NOTES mit Known issues, Plan 4.1.2 |
| Audit Weg A | `a36d29b`, `94dc98f`, `5bd20dc` | eingereichte Fassung der Texte, CHANGELOG und RELEASE_NOTES angeglichen, 4.1.2-Plan erweitert |

Code-Stand: `git diff --stat 29130cb..HEAD v4/` (geprueft 12.12.2026, HEAD `c2f267b`) zeigt nur
`v4/ARCHITECTURE.md` (Doku, 16 Zeilen hinzu, 1 entfernt). Damit sind alle Pfade unter `v4/`
ausser dieser Datei unveraendert, auch `v4/AudioRouterKit/Sources`, `v4/AudioRouterKit/Package.swift`
(ein `Package.resolved` ist unter `v4/AudioRouterKit` nicht getrackt, `git ls-files`), `v4/AudioRouterNow4`, `v4/project.yml` und
`v4/Configs`. Der veroeffentlichte Build 13 entspricht damit dem Code von `29130cb`; spaetere Commits
aendern nur Doku.

---

## 4. Offen (nicht als erledigt darstellen)

Push (einzeln per Refspec, nur auf Anweisung), Tag `v4.1.1` (Vorschlag: auf `29130cb`), Merge nach
`main`, GitHub Release, Mail an den UI-Melder (Entwickler sendet), Rueckfrage und Release-Info an den
Audio-Melder, Landing Page und GitHub-Doku auf "4.1.1 released", Aufraeumliste (`10`, Abschnitt 7).
Begruendung, Reihenfolge und Entscheider: [`../v4.1.2/README.md`](../v4.1.2/README.md), Abschnitt 0.
