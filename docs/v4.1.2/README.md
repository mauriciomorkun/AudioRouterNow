# AudioRouterNow 4.1.2: vorgesehene Punkte (Planung, nicht begonnen)

Stand: 2026-12-11. Angelegt nach der Entscheidung "Weg A" fuer 4.1.1 (Build 13 unveraendert zur
App Review, `docs/v4.1.1/13-appstore-texte.md`). Nichts davon ist umgesetzt, kein Termin, keine Zusage.
Grundlage fuer alle Punkte: [`docs/v4.1.1/17-analyse-feedback-2-und-plan.md`](../v4.1.1/17-analyse-feedback-2-und-plan.md)
(Abschnittsnummern unten beziehen sich darauf). Zeilenangaben dort am Stand `124e97c`, Code seitdem
unveraendert.

Ablauf nach `.claude/CLAUDE.md` (Update-Ablauf): Plan, Umsetzung, eigenstaendiger Audit, hoechstens
3 Durchlaeufe, Arbeit auf `release/4.1.2`. Grundsatz aus `17`, Abschnitt 5: erst messen, dann bauen;
jede Aenderung darf hoechstens leiser oder kuerzer werden, nie lauter. Einzige benannte Ausnahme:
eine Korrektur der Daempfung (Abschnitt 4 unten, R1); sie kommt nicht ohne ausdrueckliche
Entscheidung des Entwicklers in 4.1.2.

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
