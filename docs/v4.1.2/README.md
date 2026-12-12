# AudioRouterNow 4.1.2: naechste Version (Planung, nicht begonnen)

Stand: 2026-12-12 (vorher 2026-12-11). **4.1.1 (Build 13) ist veroeffentlicht 12.12.2026** (Angabe des
Entwicklers; iTunes-Lookup GB 2026-12-12T09:32:14Z, DE und US zu dem Zeitpunkt noch 4.1, Propagation
nicht belegt). 4.1.2 ist damit die naechste Version. Angelegt nach der Entscheidung "Weg A" fuer 4.1.1
(Build 13 unveraendert, `docs/v4.1.1/13-appstore-texte.md`). Nichts von 4.1.2 ist umgesetzt, kein
Termin, keine Zusage. Grundlage fuer alle Punkte ab Abschnitt 1:
[`docs/v4.1.1/17-analyse-feedback-2-und-plan.md`](../v4.1.1/17-analyse-feedback-2-und-plan.md)
(Abschnittsnummern unten beziehen sich darauf). Zeilenangaben dort am Stand `124e97c`, Code seitdem
unveraendert. Chronik 4.1.1: [`../v4.1.1/18-release-protokoll.md`](../v4.1.1/18-release-protokoll.md),
Lehren: [`../v4.1.1/19-lessons-learned.md`](../v4.1.1/19-lessons-learned.md).

Ablauf nach `.claude/CLAUDE.md` (Update-Ablauf): Plan, Umsetzung, eigenstaendiger Audit, hoechstens
3 Durchlaeufe, Arbeit auf `release/4.1.2`. Grundsatz aus `17`, Abschnitt 5: erst messen, dann bauen;
jede Aenderung darf hoechstens leiser oder kuerzer werden, nie lauter. Einzige benannte Ausnahme:
eine Korrektur der Daempfung (Abschnitt 4 unten, R1); sie kommt nicht ohne ausdrueckliche
Entscheidung des Entwicklers in 4.1.2.

---

## 0. Offene Release-Abschlussschritte 4.1.1 (nicht erledigt)

Stand 12.12.2026. Keiner dieser Schritte ist erledigt. Git-Schritte und alles mit Aussenwirkung
**nur auf ausdrueckliche Anweisung des Entwicklers**.

| Nr. | Schritt | Warum offen (Beleg) | Wer entscheidet |
|---|---|---|---|
| A1 | Pruefung vor dem Push: `git log --oneline origin/main..release/4.1.1` (am Stand `5bd20dc` 40 Commits, dazu die Doku-Commits vom 12.12.2026), Namenspruefung ueber den ganzen Bereich (Messages, Autorfelder, hinzugefuegte Zeilen jedes Commits, Dateinamen, Branch- und Tagnamen) | Regel in `.claude/CLAUDE.md` (lokal); `release/4.1.1` hat keinen Upstream, `origin/main` = `82999c3` (12.12.2026) | Entwickler |
| A2 | Push einzeln per Refspec, vorher Probelauf: `git push --dry-run origin refs/heads/release/4.1.1:refs/heads/release/4.1.1`. Nie `--all`, `--mirror`, `--tags`, `--force`, `--follow-tags` (lokale Tags v3.4.0 und v3.4.2 weichen von GitHub ab). Ob `fix/tahoe-ui-v4.1.1` zusaetzlich gepusht wird, ist offen (in `release/4.1.1` enthalten) | `docs/v4.1.1/10-offene-punkte.md`, Abschnitt 3 | Entwickler |
| A3 | Tag `v4.1.1` auf **`29130cb`** (Archiv Build 13 aus diesem HEAD, `docs/v4.1.1/14-release-vorbereitung.md`, Abschnitt 9; Code bis `5bd20dc` unveraendert, `18`, Abschnitt 3), danach einzeln pushen (`refs/tags/v4.1.1:refs/tags/v4.1.1`). Nachteil `29130cb`: der Tag-Stand zeigt CHANGELOG und RELEASE_NOTES mit D3 ("removes the cause found for a short burst of louder audio") und ohne Datum ("unreleased" bzw. "not yet released", geprueft 12.12.2026 per `git show 29130cb:CHANGELOG.md` und `git show 29130cb:RELEASE_NOTES.md`); Vorteil: entspricht exakt dem Archiv. Alternative: Tag auf den aktuellen Doku-Stand (Texte datiert, D3 korrigiert, Code unveraendert laut `docs/v4.1.1/18`, Abschnitt 3), dann aber nicht der exakte Archivstand. Entscheidung beim Entwickler | kein Tag `v4.1.1` (`git tag -l`) | Entwickler |
| A4 | Merge `release/4.1.1` nach `main` (bei 4.1: Fast-Forward), Push `main` einzeln per Refspec | `main` = `82999c3` | Entwickler |
| A5 | GitHub Release `v4.1.1` mit dem Abschnitt aus `RELEASE_NOTES.md` (inklusive Known issues) | nicht erstellt | Entwickler |
| A6 | Landing Page und GitHub-Doku auf "4.1.1 released" (kein Deploy ohne Freigabe) | `landing-page/index.html` zeigt 4.1 (Alt-Texte "AudioRouterNow 4.1 ..."); Wurzel-`README.md` am 12.12.2026 nachgefuehrt, aber nicht gepusht | Entwickler |
| A7 | Mail an den UI-Melder: 4.1.1 ist veroeffentlicht, Bitte um Rueckmeldung, ob die Darstellung auf seinem Mac stimmt (erst dann ist Bug 1b dort bestaetigt) | Text liegt beim Entwickler, Versand durch den Entwickler; `docs/v4.1.1/10`, Punkt 1c | Entwickler |
| A8 | Audio-Melder: zuerst Rueckfrage (`17`, Abschnitt 7), danach Release-Info; ausdruecklich sagen, dass 4.1.1 seinen Fall nicht behebt, kein Fix-Versprechen, kein Datum | Versand und Antwort der Rueckfrage nicht belegt (**Stand unbekannt, Entwickler fragen**) | Entwickler |
| A9 | Trinkgelder pruefen (Support-Knopf, beide Produkte mit Preis), jetzt im Store-Build oder in TestFlight | im Test-Build nicht pruefbar (Bundle-ID `...test`), TestFlight-Pruefung nicht belegt (`docs/v4.1.1/11`, B5; `16`, Schritt 5); **Stand unbekannt, Entwickler fragen** | Entwickler |
| A10 | Layout-Reste B1, B3 bis B6, C1 bis C4, D2, D3 | offen laut `docs/v4.1.1/11`, Ergebnis-Tabelle | Entwickler |
| A11 | Anmeldeobjekte: kein Test-Build eingetragen | ungeprueft (`docs/v4.1.1/16`, Schritt 3, Verlauf) | Entwickler |
| A12 | "What to Test" in TestFlight fuer Build 13 auf `13`, Abschnitt 3 | **Stand unbekannt, Entwickler fragen** (nach dem Release nur noch fuer Tester relevant) | Entwickler |
| A13 | Aufraeumliste lokaler Altdaten, erst nach erfolgreichem Push und einigen stabilen Tagen | `docs/v4.1.1/10`, Abschnitt 7 | Entwickler |
| A14 | Weitere Aufraeumung: `v4-appstore.STALE-2026-10-01` entfernen (Beleg aus `PLAN.md` vorher sichern, laut `.claude/CLAUDE.md`); Test-Apps auf dem Schreibtisch (am 12.12.2026 vorhanden: "AudioRouterNow 4.1.1 TEST", "AudioRouterNow4-TEST-411", "-411c", "-411e") | Ordner und Apps vorhanden (`ls`, 12.12.2026) | Entwickler |
| A15 | `.serena/` in `.gitignore` (N5), Marketing-Grenzfaelle in `docs/v4.1/README.md` | `docs/v4.1.1/10`, Abschnitte 4 und 5 | Entwickler |

## 0a. Priorisierte Reihenfolge der Folgearbeiten

| Rang | Arbeit | Begruendung | Abhaengigkeit |
|---|---|---|---|
| 1 | Rueckfrage an den Audio-Melder (A8) und Release-Mail an den UI-Melder (A7) | Antworten trennen H-B und H-C (`17`, Abschnitt 1, Punkt 6); der UI-Melder kann erst jetzt pruefen | keine |
| 2 | Release-Abschluss im Git (A1 bis A5), danach A6 | oeffentliche Quelle und Tag sollen dem veroeffentlichten Stand entsprechen | Anweisung des Entwicklers; A13 erst danach |
| 3 | Messung M1 bis M5 auf dem Diagnose-Branch `diag/level-4.1.1` (nicht mergen) | Lehre (a) und (b) in `19`: erst messen, dann bauen | Komplete Audio 6 am USB-Bus; Antworten aus Rang 1 verbessern die Trennung |
| 4 | Fix der Luecke beim Neuaufbau: B1 (`.muted`) oder B2 (Umschalten nur waehrend des Warm-Restarts), Abschnitt 1 | leise Richtung, Ursache am Code belegt; Wahl B1 oder B2 nach M3 und dem Fall verweigerter Berechtigung (R2) | Rang 3 (M3) |
| 5 | D1 (Regler speichern, leise Richtung) und D2 (Luecke beim vollen Neustart), Abschnitte 2 und 3 | beide in `17`, Abschnitt 3.7, belegt; D2 nur vollstaendig, wenn `restartRouting` den Tap behaelt | Rang 4; Entscheidung 4.1.2 oder 4.2 fuer D2 |
| 6 | Render-Test T1, Abschnitt 5 | sichert die Pegelarithmetik ab, bevor an der Daempfung etwas geaendert wird | unabhaengig, vor Rang 7 |
| 7 | Korrektur der Pegelabsenkung (Abschnitt 4) | macht die App lauter (R1, Gehoerschutz); Empfehlung `17`: 4.2 mit Warnhinweis und Einblendung | Ergebnis von Rang 3, ausdrueckliche Entscheidung des Entwicklers |
| 8 | Build 14, Version 4.1.2, TestFlight mit Messbitte, Einreichung (Abschnitt 8) | Build-Nummer 14 nur, wenn bis dahin kein anderer Build hochgeladen wird | Raenge 4 bis 6; Einreichung nur auf Anweisung |

---

## 1. Luecke beim Neuaufbau (kurzes Originalsignal beim Hinzufuegen oder Entfernen)

- Mechanismus (belegt, `17`, Abschnitt 2.3): Der Tap ist mit `.mutedWhenTapped` angelegt
  (`FanOutEngine.swift:376`). `updateOutputs` baut Aggregate und IOProc ab, wartet 200 ms
  (`FanOutEngine.swift:318`) und baut neu auf. Solange niemand den Tap liest, geht das Systemaudio laut
  `CATapDescription.h:26-28` direkt an die Hardware.
- Loesungsvorschlag (`17`, Abschnitt 5.3):
  - **B1:** `muteBehavior = .muted` statt `.mutedWhenTapped`. Luecke wird Stille. Risiko: Verhalten bei
    verweigerter Aufnahmeberechtigung und bei haengender App ungeprueft. Empfohlen nach Messung M3.
  - **B2:** nur waehrend des Warm-Restarts ueber `kAudioTapPropertyDescription` auf `.muted` umschalten,
    danach zurueck. Alternative, falls B1 im Fall verweigerter Berechtigung schlecht ausfaellt.
  - B3 (neues Aggregate vor Abbau des alten) und B4 (nur Wartezeit kuerzen) verworfen.
- Verifikation: M3 wiederholt, kein Abschnitt ueber App-Pegel waehrend Add/Remove.

## 2. D1: Software-Lautstaerke springt bei Start und vollem Neustart auf 100 %

- Befund (`17`, Abschnitt 3.7): Im Software-Modus wird der App-Regler nicht gespeichert; jeder Start
  und jeder volle Neustart erzeugt einen Tracker mit `softwareVolume = 1.0` (`VolumeTracker.swift:97`).
  Richtung: laut.
- Vorschlag: Regler speichern (leise Richtung), Test T3 (Wert ueberlebt Tracker-Neuanlage). Entscheidung
  offen (`17`, Abschnitt 8, Frage 4).

## 3. D2: Luecke auch beim vollen Neustart

- Befund (`17`, Abschnitt 3.7): `restartRouting` zerstoert und erzeugt den Tap neu; dazwischen gibt es
  keinen Tap, B1 erfasst das nur teilweise.
- Vollstaendig nur, wenn `restartRouting` den Tap behaelt. Groesserer Eingriff, offene Entscheidung
  (4.1.2 oder 4.2, `17`, Abschnitt 8, Frage 5).

## 4. Pegelabsenkung bei Mehrkanal-Interfaces (Ursache offen)

Die Reglerart beim Geraet des Audio-Melders ist nie geprueft (`17`, Abschnitt 2.2); H-A traefe jedes
Mehrkanal-Standardgeraet, auch mit Hauptregler (`17`, Abschnitt 3.3), H-C haengt nicht vom Regler ab.

**Ausnahme vom Grundsatz:** Eine Korrektur der Daempfung hebt den Pegel (R1, ca. 10 dB, Schaetzung
des Testers). Nicht in 4.1.2 ohne ausdrueckliche Entscheidung des Entwicklers; Empfehlung aus
Bericht 17: 4.2, mit Warnhinweis in What's New und einer Einblendung beim Start (Gehoerschutz).

Hypothesen (`17`, Abschnitt 4.2, Prozentwerte sind Einschaetzungen, keine Messung):

| Nr. | Hypothese | Einschaetzung |
|---|---|---|
| H-A | Stereo-Downmix des globalen Taps daempft, wenn das Standardgeraet mehr als 2 Kanaele hat (1/3 je Seite ergaebe -9,54 dB) | 35 % |
| H-B | Hauptregler der App im Software-Modus unter 100 % | 20 % |
| H-C | Interface ist nicht Standardgeraet und bekommt die Systemlautstaerke eines anderen Geraets linear | 15 % |

Weitere: H-D geraete- oder treiberspezifisch (15 %), H-E Wahrnehmung ohne Referenz (10 %), H-F
unentdeckter Rechenfehler (5 %).

Messplan (`17`, Abschnitt 5.1, Sicherheitsregeln dort beachten: Lautsprecher ab oder Regler zu,
Direct Monitoring aus, Testsignal -20 dBFS Spitze):

| Nr. | Messung | prueft |
|---|---|---|
| M1 | Tap-Pegel je Standardgeraet, lautlos ueber die Diagnose-Test-App | H-A, H-F |
| M2 | Ende-zu-Ende per Loopback (digital bevorzugt), App aus gegen App an | H-A bis H-F, B-1 |
| M3 | Zeitverlauf beim Hinzufuegen und Entfernen | Luecke (B-1), Wirkung von B1 |
| M4 | Interface als fremdes Ziel bei 30, 50, 100 % Systemlautstaerke | H-C |
| M5 | Software-Modus, App-Regler 32 %, dann Stop/Start und voller Neustart | H-B, D1 |

Diagnose-Instrumentierung (`17`, Abschnitt 5.2): eigener Branch **`diag/level-4.1.1`, nicht mergen**,
Compile-Flag `ARN_LEVEL_DIAG`, nur in einer Test-App mit eigenem Bundle-Namen, kein Logging und keine
Allokation im IOProc (I1 bis I5). Loesung je nach Ergebnis: `17`, Abschnitt 5.4 (H-A: Plan fuer einen
Tap am Ausgabestrom des Standardgeraets, Gehoerschutz-Risiko R1, nicht unter Zeitdruck).

Daten des Audio-Melders: Rueckfrage `17`, Abschnitt 7 (Fragen 1 bis 6, optional 7 und 8).

## 5. Render-Test T1

- `makeDirectIOBlock` testbar machen (Sichtbarkeit `internal`, kein Verhaltenswechsel), synthetische
  `AudioBufferList` mit -20-dBFS-Sinus, Faelle Software-Modus (vol 1.0 und 0.32), `.main`, fremdes Ziel,
  Mute, Solo. Pruefung: Ausgangs-RMS je Slot gleich Eingangs-RMS plus `20*log10(targetSV)` auf 0,01 dB
  (`17`, Abschnitt 5.5). Mutationsprobe wie in `17`, Abschnitt 6, Schritt 7.

## 6. Doku nach Messung

- Known issues in `CHANGELOG.md` und `RELEASE_NOTES.md` (4.1.1) erst nach einer belegten Aenderung
  ersetzen; `v4/ARCHITECTURE.md` (Annahme zur Meldung CASE-004-B) nachfuehren (`17`, Abschnitt 9).
- **R3** (`17`, Abschnitt 6.1): Gegen erneute Fehldiagnose und erneutes Versprechen im Store-Text gilt:
  Store-Text erst nach Messung, nur gemessene Aussagen.

## 7. Weitere Befunde aus `17`, Abschnitt 3.7 (gemeldet, nicht behoben)

| Nr. | Befund | Ort | Wirkung |
|---|---|---|---|
| D4 | Erster Callback nach jedem Aufbau ohne Einblendung (harter Einsatz, moegliches Knacken) | `FanOutEngine.swift:934`, `1102` | kosmetisch, kein Pegel |
| D5 | `kAudioTapPropertyFormat` wird nie gelesen; das Format des Taps (Kanalzahl, Rate, Float) ist nur angenommen | `FanOutEngine.swift:996-1014` | Diagnose-Luecke (relevant fuer H-A und M1) |

## 8. Abschluss: Build, TestFlight, Einreichung (`17`, Abschnitt 6, Schritte 9 bis 11)

| Schritt | Ziel | Verifikation | Abbruch | wer |
|---|---|---|---|---|
| 9 | Build 14 (Build-Nummer 13 auf 14, Archiv) | Preflight `v4/scripts/preflight.sh` ohne Abbruch, Archiv 4.1.x (14), Test-App mit M3 | Preflight bricht ab | Entwickler (Archiv, Upload) |
| 10 | TestFlight Build 14, Audio-Melder mit Messbitte, "What to Test" neu | Rueckmeldung des Melders mit Werten | Melder meldet erneut unveraendert: ohne Pegelversprechen veroeffentlichen, Thema 4.2 | Entwickler, Melder |
| 11 | Einreichung | Pruefliste wie `docs/v4.1.1/13-appstore-texte.md`, Abschnitt 4 | | **nur auf Anweisung** |

Hinweis: In `17` sind die Schritte 9 bis 11 noch fuer 4.1.1 formuliert (Build 14 statt 13). Nach Weg A
geht 4.1.1 mit Build 13; fuer 4.1.2 gelten die Schritte sinngemaess mit der dann naechsten Build-Nummer.
Die Zahl 14 ist nur dann richtig, wenn bis dahin kein weiterer Build hochgeladen wird.

Messprotokoll: unter `docs/v4.1.2/01-messprotokoll.md` (nicht `docs/v4.1.1/18-messprotokoll.md` wie in
`17`, Abschnitt 6 geplant: die Nummer 18 ist durch `docs/v4.1.1/18-release-protokoll.md` vergeben).

Launch at Login: Der Sprung auf Build 14 setzt "Launch at Login" bei Bestandsnutzern erneut zurueck.
Mechanismus: Die Zustimmung gilt nur, wenn sie fuer die aktuelle `CFBundleVersion` erteilt wurde
(`v4/AudioRouterNow4/EngineController.swift:131-139`, `hasValidLaunchAtLoginConsent`). Das muss in
What's New von 4.1.2 stehen.

Release-Abschluss 4.1.2 (nach der Freigabe durch Apple, **nur auf ausdrueckliche Anweisung des
Entwicklers**): Namenspruefung ueber den ganzen zu pushenden Bereich (Messages, Autorfelder,
hinzugefuegte Zeilen jedes Commits, Dateinamen, Branch- und Tagnamen); Push einzeln per Refspec, nie
`--all`, `--mirror`, `--tags`, `--force`, `--follow-tags`; Tag `v4.1.2` und einzeln pushen; Merge nach
`main` und `main` einzeln pushen; GitHub Release `v4.1.2` mit dem Abschnitt aus `RELEASE_NOTES.md`.
