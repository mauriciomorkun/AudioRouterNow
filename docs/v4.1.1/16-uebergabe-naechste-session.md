# v4.1.1: Uebergabe an die naechste Session

Stand: 2026-12-12 (4.1.1 veroeffentlicht). Fruehere Fassungen: 07.12.2026, 08.12.2026, 11.12.2026.
Branch: `release/4.1.1` (lokal, nicht gepusht, kein Tag), Code-Stand unveraendert seit `29130cb`
(Archiv Build 13), danach nur Doku-Commits.
Zweck: Diese Datei ist das **erste To-do der naechsten Session**. Vorab pruefen:
`git branch --show-current` zeigt `release/4.1.1`.

---

## Aktueller Stand (12.12.2026)

| Punkt | Stand | Beleg |
|---|---|---|
| Veroeffentlichung | **4.1.1 (Build 13) veroeffentlicht 12.12.2026** im Mac App Store | Angabe des Entwicklers (Freigabe in App Store Connect); iTunes-Lookup GB: 4.1.1, `currentVersionReleaseDate` 2026-12-12T09:32:14Z; DE und US zu dem Zeitpunkt noch 4.1 (Cache, Propagation nicht belegt) |
| Eingereichte Texte | Fassung nach `a36d29b` bis `5bd20dc` | `13-appstore-texte.md` (Notiz oben) |
| Datum der Einreichung, der Freigabe durch Apple, "What to Test" in TestFlight | nicht im Repo belegt | Entwickler fragen |
| Fall des Audio-Melders (CASE-004-B) | in 4.1.1 **nicht** behoben; Known issues in den Texten | `17`, `CHANGELOG.md`, `RELEASE_NOTES.md` |
| Rueckfrage an den Audio-Melder (`17`, Abschnitt 7) | Text bereitgestellt; Versand und Antwort nicht belegt | Entwickler fragen |
| Push, Tag `v4.1.1`, Merge, GitHub Release | **nicht erfolgt** | `git rev-parse main` = `82999c3` = `origin/main`; kein Upstream fuer `release/4.1.1`; kein Tag `v4.1.1` (`git tag -l`, 12.12.2026) |
| Benachrichtigung UI-Melder, Audio-Melder; Landing Page | **nicht erfolgt** | `landing-page/index.html` zeigt die 4.1-Bilder (Alt-Texte "AudioRouterNow 4.1 ...") |
| Chronik, Lehren | angelegt | `18-release-protokoll.md`, `19-lessons-learned.md` |

## ERSTES TO-DO (Stand 12.12.2026, Reihenfolge einhalten)

Die gepflegte Liste mit Begruendung, Abhaengigkeiten und Entscheidern steht in
[`../v4.1.2/README.md`](../v4.1.2/README.md), Abschnitte 0 und 0a. Kurzfassung:

1. Rueckfrage an den Audio-Melder: Versandstand klaeren, sonst senden (`17`, Abschnitt 7). Danach
   Release-Info an ihn, ausdruecklich ohne Fix-Versprechen: 4.1.1 behebt seinen Fall nicht.
2. Mail an den UI-Melder (Entwickler sendet, Text liegt beim Entwickler): 4.1.1 ist veroeffentlicht,
   Bitte um Rueckmeldung, ob die Darstellung auf seinem Mac stimmt.
3. Release-Abschluss im Git, **nur auf ausdrueckliche Anweisung**: Namenspruefung ueber den ganzen
   Bereich `origin/main..release/4.1.1`, Push einzeln per Refspec, Tag `v4.1.1` auf `29130cb`
   (Commit des Archivs Build 13, `14`, Abschnitt 9), Merge nach `main`, GitHub Release mit den
   Release Notes. Nie `--all`, `--mirror`, `--tags`, `--force`, `--follow-tags`.
4. Landing Page und GitHub-Doku auf "4.1.1 released" (nur mit Freigabe, kein Deploy ohne Anweisung).
5. 4.1.2: Messung zuerst (M1 bis M5 auf `diag/level-4.1.1`, nicht mergen), dann Fix der Luecke
   (B1 oder B2), D1, D2; Daempfungskorrektur erst 4.2 (R1, Gehoerschutz).
6. Zweitrangig: Trinkgelder in TestFlight bzw. im Store, Layout-Reste (B1, B3 bis B6, C, D2, D3 in
   `11`), Anmeldeobjekte, Aufraeumliste (`10`, Abschnitt 7) erst nach dem Push.

---

## Stand 11.12.2026 (Verlauf, ueberholt durch die Veroeffentlichung)

| Punkt | Stand | Beleg |
|---|---|---|
| Hoerprobe Build 13 | E6, E7, E8 ok (08.12.2026, Aussage des Entwicklers, nicht gemessen, NI Audio 4 DJ als Systemausgabe); E5, E9, E10 nicht belegt | `11`, Teil E-neu |
| Upload Build 13 | erledigt 08.12.2026, 20:19 Uhr; TestFlight-Beta-Pruefung lief | Eintrag in `LAUNCH_EXECUTION.md` (lokal, gitignoriert), 08.12.2026, 20:19 |
| Rueckmeldung Audio-Melder zu Build 13 | 11.12.2026: Absenkung (Schaetzung ca. 10 dB, ungemessen) bei einem, zwei oder drei Paaren und kurzer Ruecksprung auf den Originalpegel beim Hinzufuegen oder Entfernen, **unveraendert** gegenueber Build 11 | `17-analyse-feedback-2-und-plan.md`, Abschnitt 2 |
| Analyse | Build 13 aendert im Software-Modus nichts am Pegel; der kurze Ruecksprung ist die Luecke beim Neuaufbau (`.mutedWhenTapped`), nicht ein Faktor; die fruehere Ursachenangabe war falsch (D3) | `17`, Abschnitte 1, 2.3, 3.7 |
| **Entscheidung** | **Weg A** (11.12.2026, Entwickler): 4.1.1 mit unveraendertem Build 13 zur App Review, im Wesentlichen wegen der UI-Fixes, mit ehrlichen Texten und Known issues; Fix der Luecke und Untersuchung der Pegelabsenkung als 4.1.2 vorgesehen, ohne Zusage | `13-appstore-texte.md` (Fassung 11.12.2026), `docs/v4.1.2/README.md` |
| Texte | What's New, Review-Notiz, What to Test, CHANGELOG, RELEASE_NOTES auf Weg A umgestellt (11.12.2026) | `13`, `CHANGELOG.md`, `RELEASE_NOTES.md` |
| Version 4.1.1 in App Store Connect | nicht angelegt, nicht eingereicht | |
| Rueckfrage an den Audio-Melder (`17`, Abschnitt 7) | zu senden bzw. Versandstand beim Entwickler (nicht belegt) | |
| Push, Tag, Merge | nicht erfolgt, nur auf Anweisung | |

## ERSTES TO-DO vom 11.12.2026 (Verlauf; Schritte 3 und 4 erledigt durch die Veroeffentlichung am 12.12.2026)

1. TestFlight: "What to Test" fuer Build 13 auf den Text aus `13`, Abschnitt 3, bringen (nachtraeglich
   bearbeitbar, falls schon der alte Text eingetragen ist).
2. Rueckfrage an den Audio-Melder senden, falls noch nicht geschehen (`17`, Abschnitt 7). Kein
   Fix-Versprechen.
3. Version 4.1.1 in App Store Connect anlegen und speichern (`13`, Abschnitt 4, Schritte 1 bis 7):
   Build 13, Texte der Fassung 11.12.2026, "Manually release this version". Altersfreigabe-Bereich
   nicht oeffnen.
4. Einreichung (Schritt 8) **nur auf ausdrueckliche Anweisung** des Entwicklers.
5. Unabhaengig davon fuer 4.1.2: Diagnose-Branch `diag/level-4.1.1` (nicht mergen) und Messungen M1
   bis M5 nach `docs/v4.1.2/README.md` und `17`, Abschnitte 5 und 6.
6. Nach der Freigabe durch Apple: Schritt 6 unten (Datum, Namenspruefung, Push einzeln per Refspec,
   Tag, Merge, GitHub Release, Benachrichtigungen). Dem Audio-Melder dabei ausdruecklich sagen, dass
   4.1.1 seinen Fall nicht behebt.

Die Abschnitte ab hier sind die Fassung vom 07./08.12.2026 und als Verlauf erhalten. Erledigt sind
seitdem: Schritt 0 (beide NI-Geraete am 08.12. abends am USB), Schritt 1 (E6 bis E8 ok), Schritt 4
(Upload Build 13). Ueberholt sind alle Aussagen, die einen Fix des kurzen lauten Tons in Build 13
annehmen (E9 "kein kurzer lauter Ton" ist mit Build 13 nicht zu erwarten, `17`, Abschnitt 2.3).

---

## Stand, am 07.12.2026 nachgeprueft (Verlauf, ueberholt)

| Punkt | Stand | Beleg |
|---|---|---|
| Archiv Build 13 | "AudioRouterNow4 07-12-2026, 11.44" im Organizer-Ordner `~/Library/Developer/Xcode/Archives/2026-12-07/`, `CFBundleVersion` 13 | `PlistBuddy` auf `Info.plist` des Archivs |
| Archiv Build 12 | "AudioRouterNow4 07-12-2026, 10.53" liegt noch daneben, `CFBundleVersion` 12, **ueberholt, nicht verwenden** | wie oben |
| Upload Build 12 | **unbekannt.** Der Entwickler wurde gebeten, Build 12 nicht hochzuladen; eine Bestaetigung liegt nicht vor | keine |
| Upload Build 13, TestFlight, Einreichung | damals nicht erfolgt; Upload erledigt 08.12.2026, 20:19 Uhr, Einreichung weiter offen | |
| Test-App | `~/Desktop/AudioRouterNow 4.1.1 TEST.app`, 4.1.1 (13), Bundle-ID `com.mauriciomorkun.audiorouternow.test` | `PlistBuddy`, Dateizeit 11:45 |
| Hoerprobe Build 13 (`11`, E5 bis E11) | damals nicht durchgefuehrt; am 08.12.2026 E6 bis E8 ok, E5, E9, E10 nicht belegt | `11`, Teil E-neu |
| Hoerprobe vom Vormittag | mit einem Build vor der W2-Absicherung; beruehrte den CASE-004-B-Zweig wahrscheinlich nicht (`15`, Abschnitt 4) | `11`, Teil E |
| Komplete Audio 6 MK2 am USB-Bus | **nicht vorhanden** (lesend geprueft am 07.12.2026, 16:23 Uhr, und erneut am 08.12.2026, 06:00 Uhr: jeweils 0 Geraete mit VID 6092) | `ioreg`, siehe Schritt 0 |
| Push, Tag, Merge | nicht erfolgt, nur auf Anweisung | `git branch -v` |

---

## ERSTES TO-DO (Reihenfolge einhalten)

### Schritt 0: Komplete Audio 6 MK2 wieder erreichbar machen

Befund (07.12.2026, nur lesend):

- `ioreg -p IOUSB -l -w0 | grep -c '"idVendor" = 6092'` ergibt `0`. VID 6092 (0x17CC) ist der
  Hersteller beider NI-Geraete. Am USB-Bus haengt also weder die Komplete Audio 6 MK2
  (PID 6256) noch, falls angeschlossen, die NI Audio 4 DJ.
- Nachpruefung 08.12.2026, 06:00 Uhr, gleicher Befehl, kein Eingriff: weiterhin `0`.
- Die NI Audio 4 DJ erscheint in Core Audio nur als virtuelles Geraet ihres Treibers. Ihr
  Eintrag in der Geraeteliste belegt also nicht, dass sie angeschlossen ist.
- **Unbekannt:** ob die NI Audio 4 DJ angesteckt war und ob ein USB-Hub dazwischen ist.
- Das Watchdog-Log `/var/log/ni-audio-watchdog.log` gehoert `root:wheel` mit Rechten 640 und war
  ohne Rechte nicht lesbar. Letzte Aenderung der Datei: 07.12.2026, 13:35 Uhr (nur die Dateizeit,
  der Inhalt ist ungelesen).
- Ein Zusammenhang mit AudioRouterNow ist **nicht belegt**.

Vorgehen (vom Entwickler, in dieser Reihenfolge, nach jedem Schritt pruefen):

1. USB-Kabel der Komplete Audio 6 abziehen, 10 Sekunden warten, wieder anstecken.
2. Direkt am Mac anschliessen, ohne Hub.
3. Anderes Kabel, anderer Anschluss.
4. Zuletzt: Mac neu starten.

Pruefung nach jedem Schritt:

- Terminal: `ioreg -p IOUSB -l -w0 | grep -c '"idVendor" = 6092'` ergibt 1 (oder 2, wenn auch die
  NI Audio 4 DJ angesteckt ist).
- Audio-MIDI-Setup zeigt "Komplete Audio 6 MK2".
- Optional, nur mit Passwort: `sudo tail -n 40 /var/log/ni-audio-watchdog.log` zeigt, ob der
  Watchdog einen Reconnect gesehen hat ("VERIFY OK" oder "VERIFY FEHLGESCHLAGEN").

Folge fuer Schritt 1: Ohne die NI Audio 4 DJ am USB-Bus sind E6 bis E10 nicht durchfuehrbar, ohne
die Komplete Audio 6 entfallen E5 und der Wechsel in E10.

### Schritt 1: Hoerprobe Build 13 (Pflicht vor dem Upload)

Warum: Am Entwickler-Mac hat nur die NI Audio 4 DJ einen Hauptregler und mehrere Kanalpaare
(Kanaele 1/2 und 3/4, Element 0 laut lesender Abfrage, `15`, Abschnitt 4). Nur mit ihr als
Systemausgabe laeuft der CASE-004-B-Zweig (Faktor 1.0 fuer alle Paare des Standardgeraets). Die
Komplete Audio 6 hat keinen Hardware-Regler, dort laeuft die App im Software-Modus.

Vorbereitung:

1. Alle laufenden AudioRouterNow-Instanzen beenden (Store-App und alte Test-App).
2. `~/Desktop/AudioRouterNow 4.1.1 TEST.app` starten. Im Finder per "Informationen" pruefen:
   Version 4.1.1 (13).
3. Musik mit gleichmaessigem Pegel abspielen. **Leise beginnen** (Systemlautstaerke ca. 20 %).

Durchfuehrung (Nummern wie in `11`, Teil E-neu):

| Nr. | Was tun | Was erwartet wird | Prioritaet |
|---|---|---|---|
| E6 | Systemausgabe NI Audio 4 DJ, Paare Ch1-2 und Ch3-4 aktiv, Systemlautstaerke ca. 30 % | beide Paare gleich laut, Ch3-4 nicht deutlich leiser | Kern |
| E7 | wie E6, Lautstaerketasten mehrmals auf und ab | beide Paare folgen gleichmaessig | Kern |
| E8 | wie E6, Stummtaste | beide Paare still, nach erneutem Druck beide wieder hoerbar | Kern |
| E9 | wie E6, Paar Ch3-4 entfernen und wieder hinzufuegen waehrend Wiedergabe | kein kurzer lauter Ton (Nachtrag 11.12.2026: mit Build 13 nicht zu erwarten, Luecke beim Neuaufbau, `17`, Abschnitt 2.3) | zweitrangig |
| E10 | waehrend des Routings Systemausgabe von der NI Audio 4 DJ auf die Komplete Audio 6 wechseln | kein Sprung nach oben auf irgendeinem Paar | zweitrangig |
| E5 | kurze Gegenprobe: Systemausgabe Komplete Audio 6, Paare Ch1-2 und Ch3-4, ca. 30 % | beide Paare gleich laut (Software-Modus, durch den Fix unveraendert) | Gegenprobe |
| E11 | Log-Gegenprobe direkt danach (Befehl in `11`, E11) | NI Audio 4 DJ: `main`, Komplete Audio 6: `software` | Beleg |

Hinweise:

- "Deutlich leiser" heisst hier: bei 30 % Systemlautstaerke waere die doppelte Daempfung rund
  10 dB, also klar hoerbar halb so laut. Kleine Unterschiede durch die Ausgaenge selbst sind
  moeglich; im Zweifel die Paare vertauschen (Kabel tauschen) und erneut hoeren.
- Ergebnis je Zeile in `11` eintragen (ok, nicht ok, nicht geprueft) und die Build-Nummer 13
  notieren. Bei "nicht ok": nicht hochladen, Befund festhalten.

Bestanden ist Schritt 1, wenn E6, E7 und E8 ok sind. E9, E10 und E5 sind zweitrangig, ein
Fehlschlag dort ist trotzdem vor dem Upload zu bewerten.

### Schritt 2: Layout und uebrige Checklistenpunkte

| Punkt | Stand | Was tun |
|---|---|---|
| B4 Bildlaufleisten "Immer" | Anleitung gegeben, kein Ergebnis | Systemeinstellungen, Erscheinungsbild, "Bildlaufleisten einblenden": Immer. Panel oeffnen, Screenshot. Erwartung: Scroller sichtbar, Cards nicht verschoben (Raender gleich), nichts abgeschnitten. Danach Einstellung zuruecksetzen |
| B6 groessere Schrift | offen | Systemeinstellungen, Bedienungshilfen, Anzeige, Textgroesse groesser. Erwartung: Footer eine Reihe, engere Reihe oder zwei Reihen, nie ueber den Rand |
| B3 lange Liste (45+ Zeilen) | nur begrenzt moeglich, zu wenige Geraete am Entwickler-Mac | so viele Paare wie moeglich hinzufuegen; Erwartung: Liste scrollt, Start/Stop oben erreichbar. Ergebnis mit Zeilenzahl notieren |
| B1, B5, C1 bis C4, D2, D3 | offen | wie in `11` beschrieben |
| Support-Knopf | oeffnet; die Trinkgeld-Produkte erscheinen im Test-Build nicht | Erklaerung: Test-Build hat die Bundle-ID `...audiorouternow.test`, die Produkte gehoeren zur Store-Bundle-ID. Der Trinkgeld-Code ist seit 4.1 unveraendert (`git diff origin/main..HEAD` auf `TipJarStore.swift` und `UI/TipJarView.swift` leer). In TestFlight pruefen (Schritt 5) |

Diese Punkte blockieren den Upload nicht (bisherige Einordnung in `10`, Abschnitt 1), sind aber
vor der Einreichung zu bewerten.

### Schritt 3: Anmeldeobjekte

Systemeinstellungen, Allgemein, Anmeldeobjekte: pruefen, dass kein Test-Build eingetragen ist
(Launch at Login war im Test-Build eingeschaltet). Falls vorhanden: entfernen. Stand: ungeprueft.

### Schritt 4: Upload (erst wenn Schritt 1 bestanden ist)

1. Xcode, Window, Organizer, Archives.
2. Archiv **"AudioRouterNow4 07-12-2026, 11.44"** waehlen, dort muss "4.1.1 (13)" stehen.
   Das Archiv "10.53" (Build 12) **nicht** verwenden.
3. "Distribute App", "App Store Connect", "Upload", automatische Signierung belassen. Bei einem
   Hinweis zur Programmlizenz zuerst im Entwicklerkonto akzeptieren.
4. In App Store Connect nachsehen, ob unter TestFlight ein Build 12 auftaucht (klaert, ob er
   hochgeladen wurde). Falls ja: nicht fuer die Version waehlen.

### Schritt 5: TestFlight, dann Einreichung

1. Nach der Verarbeitungs-Mail Build 13 in TestFlight installieren.
2. Trinkgelder pruefen: Support-Knopf oeffnen, beide Produkte erscheinen mit Preis.
3. (Erledigt, Rueckmeldung 11.12.2026 siehe "Aktueller Stand".) Audio-Melder (CASE-004-B) als Tester einladen und testen lassen. Pruefen, ob App Store Connect
   fuer externe Tester eine Beta-Pruefung verlangt, und die Wartezeit einplanen. Checkliste fuer
   den Tester: `10-offene-punkte.md`, Abschnitt 2, "Testplan". Sein Befund zeigt, ob sein
   Interface einen Hauptregler hat (CASE-004-B-Zweig) oder nur Kanalregler (W2-Zweig).
4. Version 4.1.1 in App Store Connect anlegen, Build 13 waehlen, Texte aus `13-appstore-texte.md`,
   Release auf "Manually release this version".
5. Einreichen erst auf Entscheidung des Entwicklers.

### Schritt 6: Nach der Freigabe durch Apple

Nur auf Anweisung, in dieser Reihenfolge:

1. Datum im CHANGELOG und in den RELEASE_NOTES setzen.
2. Namenspruefung des gesamten zu pushenden Bereichs (Regel in `.claude/CLAUDE.md`).
3. Push nur einzeln per Refspec, nie `--all`, `--tags`, `--force` (`10`, Abschnitt 3).
4. Tag `v4.1.1`, Merge nach `main`, GitHub Release.
5. UI-Melder und Audio-Melder benachrichtigen; beim UI-Melder nachfragen, ob die Darstellung auf
   seinem Mac stimmt.
6. Aufraeumliste `10`, Abschnitt 7.

---

## Offene Entscheidungen und Angebote

- Rueckfrage an den Audio-Melder: Text liegt vor (`17`, Abschnitt 7); Versandstand beim Entwickler.
- Privaten Memory-Index kuerzen (nahe am Groessenlimit, Angebot).
- Marketing-Grenzfaelle in `docs/v4.1/README.md` (`10`, Abschnitt 5).
- `.serena/` in `.gitignore` (N5).

---

## Restrisiken Build 13 (Audit vom 07.12.2026, am Code nachvollzogen)

Keines davon ist ein Fall "zu laut". Sie sind in `10-offene-punkte.md`, Abschnitt 2, und fuer 4.2
im lokalen Backlog festgehalten.

| Nr. | Restrisiko | Fundstelle | Fehlerrichtung |
|---|---|---|---|
| R-A | Dass Element 0 alle Kanaele des Geraets regelt, ist eine Annahme aus der Meldung zu CASE-004-B, nicht gemessen | `FanOutEngine.computeSlotAppliesVol`, Fall `.main` | waere die Annahme falsch: Paar 3/4 und hoeher ohne Daempfung (laut). Schritt 1, E6 prueft genau das |
| R-B | Als Hauptregler zaehlt Element 0, sobald `AudioObjectHasProperty` es meldet; ob es einstellbar ist, wird nicht geprueft | `VolumeTracker.findVolumeElement` | wie R-A |
| R-C | Die Reglerart wird nur beim Wechsel des Standardgeraets bestimmt, nicht bei jedem Neuaufbau | `VolumeTracker.updateDevice` | aendert ein Geraet seine Regler zur Laufzeit, bleibt der alte Zustand |
| R-D | Passt die Geraete-ID des Trackers beim Neuaufbau nicht zum Standardgeraet, bekommen alle Default-Paare `vol`; bei einem Geraet mit Hardware-Regler ergibt das `vol²` bis zum naechsten Neuaufbau | `FanOutEngine.swift`, Aufrufstelle von `defaultVolumeControlSnapshot` | leise, im Umfang wie CASE-004-B (ca. 10 dB bei 30 %, ca. 20 dB bei 10 %) |
| R-E | Die Aufrufstelle (Snapshot, ID-Vergleich, Kanalzahl) und das Lesen des Mute auf Kanal 1 sind nicht durch Tests abgedeckt, nur die reinen Funktionen | `FanOutEngine.swift`, `VolumeTracker.swift` | ungeprueft |
| R-F | Der Mute-Test ist schwach: `testMuteSilencesAllPairsInEveryMode` prueft nur `vol = 0` in `slotTargetSV`, nicht, dass ein Kanal-Mute tatsaechlich zu `vol = 0` fuehrt | `VolumeControlChannelsTests.swift` | ungeprueft |

Zur Groesse der doppelten Daempfung (W2, `.channels`): Die App multipliziert die Samples linear mit
`vol` (`FanOutEngine.swift`, Rampe `dstL[i] *= s`). Regelt die Hardware ein hoeheres Paar
zusaetzlich, ist es um 20·log10(vol) leiser als Paar 1/2: ca. 10 dB bei 30 %, ca. 20 dB bei 10 %
Systemlautstaerke, darunter mehr. Die frueheren Formulierungen "a little quieter" waren zu
schwach und sind in den RELEASE_NOTES korrigiert.

---

## Am 07.12.2026 bereinigte Widersprueche in der Doku

| Wo | Vorher | Jetzt |
|---|---|---|
| `14`, Abschnitt 9; `CHANGELOG.md` | "Build 12 wurde nie hochgeladen" | unbekannt; Entwickler gebeten, es nicht zu tun |
| `14`, Abschnitt 7 | Upload-Schritte mit Archiv 10.53 und Build 12 | als ueberholt gekennzeichnet, Verweis auf Abschnitt 9 und diese Datei |
| `README.md` | Datei `15` fehlte im Inhaltsverzeichnis; Tests nur 133 XCTest | `15` und `16` aufgenommen; Stand Build 13: 81 plus 155 |
| `00`, `10` | Hoerprobe als "erfolgt" ohne Einordnung | Probe vom Vormittag mit altem Build, Build 13 offen |
| `RELEASE_NOTES.md` | W2: "a little quieter" | Groessenordnung genannt (bis ca. 20 dB) |
