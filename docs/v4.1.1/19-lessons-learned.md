# v4.1.1: Lessons learned

Stand: 2026-12-12, nach der Veroeffentlichung von 4.1.1 (Build 13). Sachlich, ohne Schuldzuweisung.
Jeder Punkt: was geschah, Beleg, Regel fuer kuenftige Updates. Die Regeln gelten ab 4.1.2.

---

## (a) Fehldiagnose CASE-004-B: Fix fuer einen anderen Fall

- **Was:** Der Fix `c1150cc` (plus W2, `4b8d7e2`) behandelt Standardgeraete mit Hardware-Regler
  (`.main` bzw. `.channels`). Ob das Geraet des Audio-Melders ueberhaupt einen Hauptregler hat, wurde
  nie geprueft; im Software-Modus aendert Build 13 nichts am Pegel. Schon die Erstmeldung nannte die
  Daempfung auf beiden Paaren, die Akte deutete sie als "zweites Paar".
- **Beleg:** `17-analyse-feedback-2-und-plan.md`, Abschnitte 1 (Punkt 1), 2.1 und 2.2
  (`FanOutEngine.swift:1465-1466`, `15-plan-w2-kanalregler.md:105`).
- **Regel:** Keine Fix-Zusage ohne Messung am Ausgang. Vor einem Fix ist die Geraetekonstellation
  des Melders (Standardgeraet, Reglerart, Modell) zu klaeren; der Messplan M1 bis M5 in `17`,
  Abschnitt 5.1, steht vor jeder Code-Aenderung in 4.1.2.

## (b) Hoerprobe ersetzt keine Pegelmessung

- **Was:** E6 bis E8 wurden am 08.12.2026 mit der NI Audio 4 DJ (Geraet mit Hauptregler) als "ok"
  bewertet, nach Gehoer und ohne Messwert. Das belegt den Zweig `.main`, sagt aber nichts ueber die
  Komplete Audio 6 (ohne Hardware-Regler, Software-Modus) und damit nichts ueber den Fall des Melders.
- **Beleg:** `11-geraetetest-checkliste.md`, Teil E-neu (E5 "nicht belegt"); `17`, Abschnitt 1.
- **Regel:** Pegelaussagen nur mit Messung (Loopback, Testsignal -20 dBFS, Referenzlauf ohne App).
  Eine Hoerprobe gilt nur fuer das gepruefte Geraet und den geprueften Zweig und wird so beschriftet.

## (c) Falsche Ursachenangabe zum kurzen lauteren Moment

- **Was:** Der kurze lautere Moment beim Hinzufuegen oder Entfernen wurde einem Faktor zugeschrieben,
  der beim Auf- und Abbau "kurzzeitig dem Regler folgte". Diese Angabe stand in der Fallakte
  CASE-004-B, im `CHANGELOG.md` und in den `RELEASE_NOTES.md` (dazu im Store-Text der Fassung vom
  09.12.). Am Code widerlegt: waehrend der Luecke laeuft kein IOProc; die Ursache ist die Luecke beim
  Neuaufbau mit `.mutedWhenTapped`. Ein Rest der widerlegten Aussage in `00-overview.md` wurde erst im
  anschliessenden Audit gefunden.
- **Beleg:** `17`, Abschnitte 2.2, 2.3 und 3.7 (D3); Audit-Korrektur M2 in `5bd20dc`
  (`LAUNCH_EXECUTION.md`, lokal, Eintrag 11.12.2026).
- **Regel:** Ursachenbehauptungen in Doku und Store-Texten nur mit Code-Beleg (Datei:Zeile) oder
  Messung. Nach einer Widerlegung alle Fundstellen per `grep` ueber das ganze Repo suchen, nicht nur
  die bekannten Dateien.

## (d) Erster Hoerversuch ungueltig wegen falscher Systemausgabe

- **Was:** Runde 1 der Hoerprobe am 08.12.2026 (ab 18:03) lief wahrscheinlich mit den
  MacBook-Lautsprechern als Systemausgabe und beruehrte den zu pruefenden Zweig nicht. Erst Runde 2
  nach Routing-Neustart (18:07:32) und Abfrage der Systemausgabe zaehlte. Auch die Probe vom 07.12.
  vormittags hatte die Konstellation nicht festgehalten.
- **Beleg:** `11`, Teil E-neu ("Runde 1 ... zaehlt nicht als Beleg") und Einordnung der Probe vom
  07.12.2026; `LAUNCH_EXECUTION.md` (lokal), Eintrag 08.12.2026, 18:10.
- **Regel:** Jedes Hoer- oder Messprotokoll belegt vor dem ersten Schritt die Standardausgabe
  (Abfrage oder Log) und den Zeitpunkt des Routing-Neustarts; ohne diese beiden Zeilen ist der
  Durchgang ungueltig.

## (e) "Lock output device" beeinflusst Tests

- **Was:** Die Einstellung "Lock output device" ist standardmaessig eingeschaltet und setzt
  Wechsel der Standardausgabe waehrend des Routings zurueck. Ein Test, der waehrend des Routings die
  Systemausgabe umstellt (z. B. E10), misst dann nicht die gewuenschte Konstellation. Dass das die
  Tests am Entwickler-Mac beeinflusst hat, ist eine Beobachtung des Entwicklers, im Repo nicht
  protokolliert.
- **Beleg:** `v4/AudioRouterNow4/EngineController.swift:181-183` (Kommentar "Default: ON,
  macOS-seitige Default-Wechsel ... werden zurueckgesetzt", Startwert `true` in
  `loadLockOutputDevice`, `EngineController.swift:195-197`); Verhalten am Code: `17`, Abschnitt 3.5
  (StableOutput, `v4/AudioRouterKit/Sources/AudioRouterKit/DeviceLifecycleManager.swift:229-258`),
  nachgeprueft 12.12.2026: `handleDefaultOutputChanged` setzt bei aktivem Lock einen Wechsel der
  Standardausgabe auf das gesperrte Geraet zurueck und folgt dem neuen Geraet nur, wenn das gesperrte
  nicht mehr aufloesbar ist. Die Rueckfrage an den Melder fragt den Schalter ab (`17`, Abschnitt 7,
  Frage 5).
- **Regel:** Im Testprotokoll den Zustand von "Lock output device" und "Exclusive routing" notieren;
  fuer Tests mit Wechsel der Systemausgabe "Lock output device" vorher bewusst aus- oder einschalten
  und das festhalten.

## (f) Store-Texte erst, wenn sie stimmen

- **Was:** Die Texte der Fassung vom 09.12. versprachen dem Melder einen Fix, den Build 13 nicht
  enthielt. Erst nach Bericht 17 wurden sie umgeschrieben (UI zuerst, Lautstaerke mit Geltungsbereich,
  Known issues), danach in einem weiteren Audit korrigiert. Vor der Einreichung lagen damit mehrere
  Text-Fassungen (07.12., 09.12., 11.12.) mit zwei Audit-Runden.
- **Beleg:** `17`, Abschnitt 1, Punkt 7, und Abschnitt 9; Commits `133f1cf`, `124e97c`, `52ba68f`,
  `a36d29b`; `13-appstore-texte.md`, Abschnitt 0.
- **Regel:** Store-Texte erst nach Messung, nur gemessene Aussagen (R3 in `17`, Abschnitt 6.1).
  Bekannte Grenzen stehen als "Known issues" im Text, auch wenn sie den Release weniger attraktiv
  machen. Mindestens ein unabhaengiger Audit der Texte vor dem Eintragen.

## (g) Keine Namen und E-Mail-Adressen Dritter im Git

- **Was:** Ungepushte Commits enthielten Klarnamen, E-Mail-Adressen und spaeter Initialen-Kuerzel
  von Meldern und Kontakten. Die Historie musste mehrfach umgeschrieben werden (Bereinigung der Namen
  und Adressen, dann Ersetzung der Melder-Kuerzel, dann der Kuerzel weiterer Kontakte). Bereits
  gepushte Altlasten bleiben bekannt und unangetastet.
- **Beleg:** `12-melder-rollenbezeichnungen.md` (zwei Ersetzungsdurchgaenge mit Hash-Zuordnung);
  `10-offene-punkte.md`, Abschnitte 4 (N4) und 8; Regel in `.claude/CLAUDE.md` (lokal).
- **Regel:** In Commits, Branch- und Tagnamen und committeten Dateien nur Rollenbezeichnungen
  ("UI-Melder", "Audio-Melder", CASE-Nummer). Keine Initialen-Kuerzel. Pruefung der gestagten Diffs
  vor jedem Commit und des ganzen Bereichs vor jedem Push.

## (h) Hardware-Vorfall am Entwickler-Mac: Zusammenhang mit der App nicht belegt

- **Was:** Am 07./08.12.2026 war die Komplete Audio 6 MK2 nicht am USB-Bus (lesend geprueft). Nach
  Angabe des Entwicklers gab es am 08.12. und 09.12. einen Vorfall mit Dock und Komplete Audio 6.
  Ein Zusammenhang mit AudioRouterNow ist nicht belegt; Einzelheiten zur Hardware stehen nicht im Repo.
  Am 08.12. abends war die Komplete Audio 6 wieder am USB (`16`, Verlauf, ohne ioreg-Protokoll; `11`,
  E-neu: unter den gespeicherten Ausgaben der Hoerprobe). Die Ursache des Ausfalls ist offen.
- **Beleg:** `16-uebergabe-naechste-session.md`, Schritt 0 (Verlauf) und `10`, Punkt 1d; der Vorfall
  vom 08./09.12. nur als Entwickleraussage.
- **Regel:** Vor einer Hoerprobe oder Messung die Geraete am USB-Bus pruefen (`ioreg`-Zaehlung,
  Audio-MIDI-Setup). Hardware- und Anschlussprobleme getrennt vom App-Befund protokollieren.

---

## Kurzfassung fuer 4.1.2

1. Erst messen (M1 bis M5), dann bauen; keine Zusage vor einer Messung am Ausgang.
2. Protokoll je Durchgang: Standardausgabe, Routing-Neustart, "Lock output device", Geraete am USB.
3. Ursachen und Store-Texte nur mit Code-Beleg oder Messung, Known issues ehrlich.
4. Rollenbezeichnungen statt Namen, Pruefung vor jedem Commit und Push.
