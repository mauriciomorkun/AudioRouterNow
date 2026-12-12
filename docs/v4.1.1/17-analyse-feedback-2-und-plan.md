# v4.1.1: Analyse der zweiten Audio-Rueckmeldung (CASE-004-B) und Ausfuehrungsplan

> Nachtrag 12.12.2026: 4.1.1 wurde nach Weg A mit unveraendertem Build 13 und den Texten aus
> `13-appstore-texte.md` (Fassung nach `5bd20dc`) eingereicht und ist veroeffentlicht 12.12.2026.
> Die Empfehlung in Abschnitt 1, Punkt 7 bezog sich auf die ueberholte Textfassung vom 09.12.2026.
> Der Fall des Melders ist in 4.1.1 nicht behoben; Fortsetzung in [`../v4.1.2/README.md`](../v4.1.2/README.md).

Stand: 2026-12-11. Branch `release/4.1.1`, HEAD vor diesem Dokument `124e97c`. Nur Analyse und Plan,
kein Quellcode geaendert. Zeilenangaben beziehen sich auf diesen Stand.

Kennzeichnung in diesem Dokument:

- **belegt**: am Code oder SDK-Header nachgelesen, mit Datei:Zeile.
- **plausibel, ungeprueft**: folgt aus dem Code oder aus Rechnung, ist aber am Geraet nicht gemessen.
- **unbekannt**: weder aus Code noch aus Messung ableitbar.

Abkuerzungen: KA6 = Komplete Audio 6 (Modell des Melders: MK1 oder MK2 unbekannt), `vol` = Wert von
`VolumeTracker.volumeScale`, `gain` = Per-Ausgang-Regler (`SlotGains`), `targetSV` = effektiver
Faktor pro Slot im IOProc.

---

## 1. Zusammenfassung

1. **Die bisherige Diagnose erklaert die Meldung nicht.** Der Fix CASE-004-B und die W2-Absicherung
   betreffen nur Standardgeraete mit Hardware-Lautstaerkeregler (`.main` bzw. `.channels`). Eine KA6
   ohne Hardware-Regler (so meldet sich die KA6 MK2 des Entwicklers, `15-plan-w2-kanalregler.md:105`)
   laeuft im Software-Modus. Dort hat Build 13 gegenueber 4.1 am Pegel **nichts** geaendert
   (`FanOutEngine.swift:1465-1466`). Dass der Melder "unveraendert" meldet, passt genau dazu.
2. **Der Boost beim Hinzufuegen/Entfernen hat mit hoher Wahrscheinlichkeit (ca. 85 %) eine andere
   Ursache als bisher angenommen.** Beim Warm-Restart bleibt der Process Tap bestehen, aber fuer die
   Dauer von Abbau, 200 ms Wartezeit und Neuaufbau liest niemand den Tap. Der Tap ist mit
   `.mutedWhenTapped` angelegt (`FanOutEngine.swift:376`). Laut SDK-Header schickt macOS das Systemaudio
   dann wieder direkt an die Hardware, bis der Tap erneut gelesen wird (`CATapDescription.h:26-28`).
   In dieser Luecke hoert der Melder also den **Originalpfad des Systems**, nicht die App. Das ist
   genau seine Beobachtung "fuer etwa 1 s zurueck auf den korrekten Originalpegel, nicht darueber".
   Der Code-Kommentar selbst nennt die Unterbrechung "~0.5-1 s" (`FanOutEngine.swift:308`).
3. **Daraus folgt: der Boost ist ein Symptom der Daempfung, nicht ein eigener Gain-Fehler.** Hoerbar
   lauter wird die Luecke nur, weil der App-Pfad konstant leiser ist als der Originalpfad. Ein
   Gain-Faktor, der kurz auf 1.0 springt, existiert im Code nicht: waehrend der Luecke laeuft gar kein
   IOProc (`FanOutEngine.swift:712-741`, `317-332`), und `slotAppliesVol` ist pro Aufbau ein fester Wert
   (`FanOutEngine.swift:613-618`, `671-675`).
4. **Fuer die konstante Daempfung von ca. 10 dB gibt es im Rechenpfad der App bei `vol = 1.0` und
   `gain = 1.0` keine Stelle.** Der IOProc kopiert Tap-Samples mal `targetSV`, ohne Summierung,
   Limiter, Dither oder Downmix-Faktor (`FanOutEngine.swift:1079-1229`); die DelayLine kopiert ohne
   Faktor (`DelayLine.swift:96-100`, `154-155`). Die Ursache liegt deshalb entweder (a) in einem
   `vol < 1`, den der Melder nicht als Absenkung erkennt (Software-Regler der App, oder
   Systemlautstaerke eines anderen Standardgeraets), oder (b) ausserhalb der App-Arithmetik,
   insbesondere im Stereo-Downmix des globalen Taps bei einem Standardgeraet mit 6 Kanaelen
   (plausibel, ungeprueft; 1/3 je Seite ergaebe -9,54 dB).
5. **Rangliste der Daempfungs-Ursachen** (Abschnitt 4): H-A Tap-Downmix bei Mehrkanal-Standardgeraet
   35 %, H-B App-Regler im Software-Modus unter 100 % 20 %, H-C KA6 ist nicht Standardgeraet und
   bekommt die Systemlautstaerke eines anderen Geraets 15 %, H-D geraete- oder treiberspezifisch 15 %,
   H-E keine echte konstante Daempfung (Wahrnehmung) 10 %, H-F unentdeckter App-Rechenfehler 5 %.
6. **Der Plan beginnt mit Messung, nicht mit Code.** Der Entwickler kann mit seiner KA6 MK2 (6 Kanaele,
   Software-Modus) H-A und den Boost-Mechanismus selbst nachstellen, lautlos ueber eine
   Diagnose-Test-App und ueber eine Loopback-Aufnahme. Fuenf kurze Antworten des Melders trennen
   H-B und H-C. Ohne Daten des Melders laesst sich die Daempfung mit etwa 50 % lokalisieren, mit seinen
   Antworten mit etwa 80 %.
7. **Folgen fuer 4.1.1:** Die Store-Texte versprechen dem Melder einen Fix, den Build 13 fuer seinen Fall
   nicht enthaelt, und die Aussage "removes a cause we found for a short burst" ist am Code widerlegt.
   Version 4.1.1 nicht mit den Texten aus `13-appstore-texte.md` einreichen (Abschnitt 9).
8. Beim Lesen gefundene Defekte (nicht behoben, nur gemeldet): D1 Software-Lautstaerke springt bei jedem
   Start und jedem vollen Neustart auf 100 % (laute Richtung), D2 Luecke beim vollen Neustart
   (`restartRouting`) bleibt auch nach einem Fix des Warm-Restarts, D3 falsche Ursachenangabe zum
   Boost in CASE-004-B, CHANGELOG und RELEASE_NOTES (Abschnitt 3.7).

---

## 2. Feedback-Analyse

### 2.1 Was ist neu gegenueber der bisherigen Hypothese

| Aussage des Melders (Build 13) | Bisherige Hypothese (CASE-004-B, 15) | Bewertung |
|---|---|---|
| Absenkung ca. 10 dB, sobald die App aktiv ist | zweites Paar desselben Standardgeraets bekommt `vol` doppelt | **neu**: die Absenkung betrifft den ganzen App-Pfad, nicht ein Paar |
| gleich bei einem, zwei oder drei Paaren | Fehler entsteht erst ab dem zweiten Paar | **widerspricht** der Hypothese |
| auch bei Output-Reglern auf 100 % | Per-Ausgang-Regler nicht betrachtet | `gain = 1.0` scheidet aus (falls er die Per-Ausgang-Regler meint; der Hauptregler der App ist unklar, Frage 3) |
| Boost beim Hinzufuegen/Entfernen fuehrt auf den **Originalpegel**, nicht darueber | Faktor des zweiten Paares "folgte beim Aufbau und Abbau kurzzeitig dem Regler" | **neu und entscheidend**: ein Ruecksprung auf genau den Originalpegel deutet auf den Originalpfad, nicht auf einen Faktor |
| Dauer ca. 1 s | nicht erklaert | deckt sich mit der im Code dokumentierten Unterbrechung "~0.5-1 s" (`FanOutEngine.swift:308`) |

Zusaetzlicher Befund aus den Akten: Schon die Erstmeldung (Build 11) nannte die Daempfung **auf beiden
Paaren**, "auf den Outputs 5+6 (SPDIF) und auf den Outputs 1+2 (analog)" (`feedback/CASE-004-B_*.md`,
Abschnitt 2, gitignoriert). Die Akte deutete das im selben Satz als "also auf dem zweiten Paar". Die
Diagnose "zweites Paar" war also schon gegen die Erstmeldung unvollstaendig.

### 2.2 Was ist damit widerlegt oder unvollstaendig

- **Widerlegt fuer den Fall des Melders (falls seine KA6 im Software-Modus laeuft):** dass der Fix
  `c1150cc` plus W2 sein Problem behebt. Im Software-Modus bekommt jeder Slot `vol`, vor und nach dem
  Fix (`FanOutEngine.swift:1465-1466`, `VolumeScalingTests.swift:89` prueft genau das).
- **Widerlegt am Code:** die Erklaerung des Boosts in CASE-004-B, Abschnitt 3 ("der Faktor des zweiten
  Paares ... folgte beim Aufbau und Abbau des Aggregats kurzzeitig dem Regler"). `slotAppliesVol` wird
  einmal pro Aufbau berechnet und als Wert in den Block kopiert (`FanOutEngine.swift:613-618`,
  `671-675`); waehrend Abbau und Wartezeit existiert kein IOProc (`FanOutEngine.swift:715-719`), es gibt
  also keinen Faktor, der "folgen" koennte. Der Test `testSlotTargetSVSecondPairFactorConstantAcrossRebuild`
  (`VolumeScalingTests.swift:274`) prueft nur Arithmetik und kann den Boost nicht abbilden.
- **Weiterhin gueltig, aber nicht der Fall des Melders:** der vol²-Mechanismus fuer Standardgeraete
  mit Hauptregler (Tag `v4.1`). Der Code-Fix ist fuer diesen Fall in sich richtig.
- **Unvollstaendig:** die Annahme, die KA6 des Melders habe einen geraeteweiten Hardware-Regler
  (CASE-004-B, Abschnitt 5, "UNBESTAETIGT"). Das wurde nie geprueft; die KA6 MK2 des Entwicklers hat
  gar keinen (`15-plan-w2-kanalregler.md:105`).

### 2.3 Ableitung aus Beobachtung 2: was passiert in der Rebuild-Sekunde

Zwei Lesarten waren zu pruefen.

**Lesart 1: Stummschaltung des Originalpfads wird kurz aufgehoben.** Belegt sind alle Glieder der Kette:

1. Der Tap ist mit `.mutedWhenTapped` angelegt (`FanOutEngine.swift:376`).
2. SDK-Header `CoreAudio.framework/Headers/CATapDescription.h:26-28`: "Audio is captured by the tap and
   also sent to the audio hardware until the tap is read by another audio client. For the duration of
   the read activity on the tap no audio is sent to the audio hardware."
3. Hinzufuegen/Entfernen ruft `applyOutputsIfRouting` (`EngineController.swift:561`, `571`), das
   `engine.updateOutputs` aufruft (`EngineController.swift:603`).
4. `updateOutputs` reisst zuerst das Aggregate samt IOProc ab (`FanOutEngine.swift:317`, IOProc-Stopp
   `716-717`, Aggregate-Abbau `737-740`), wartet 200 ms (`FanOutEngine.swift:318`) und baut dann neu auf
   (`FanOutEngine.swift:332`), bis `AudioDeviceStart` (`FanOutEngine.swift:685`). Der Tap selbst bleibt
   bestehen (er wird nur in `teardownPartial` zerstoert, `FanOutEngine.swift:752-756`).
5. Zwischen Schritt 4 Anfang und dem ersten Callback des neuen IOProc liest also niemand den Tap. Nach
   Punkt 2 geht das Systemaudio in dieser Zeit unverarbeitet an das Geraet, an das die Apps ausgeben,
   also an das Standardgeraet.

Folge, plausibel, ungeprueft: Ist die KA6 das Standardgeraet, hoert der Melder in der Luecke den
Originalpfad auf dem bevorzugten Stereopaar (in der Regel 1&2), mit Systempegel ohne App-Faktor. Ist der
App-Pfad um X dB leiser, wirkt die Luecke als Anstieg um X dB, genau "zurueck auf den Originalpegel".
Gleichzeitig sollten die Paare 3&4 und 5&6 in dieser Sekunde **still** sein, weil der Originalpfad nur
das Stereopaar bespielt. Das ist ein guter Prueffall fuer den Melder (Frage 6 in Abschnitt 7).

**Lesart 2: ein Gain-Faktor springt kurz auf 1.0.** Am Code nicht haltbar:

- Waehrend der Luecke gibt es keinen IOProc (`FanOutEngine.swift:715-719`), also keinen Faktor.
- Nach dem Neuaufbau setzt der erste Callback `targetSV` sofort ohne Rampe (`lastSV` startet bei -1,
  `FanOutEngine.swift:934`, `1102`). `targetSV` kommt aus `vol`, `slotAppliesVol` und `gain`.
- `vol` ueberlebt den Warm-Restart, weil der Tracker nicht neu erzeugt wird (`FanOutEngine.swift:286-294`,
  `updateOutputs` ruft nur `buildAndStartAggregate`).
- `gain` wird vor dem Aufbau aus `deviceGains` neu gesetzt (`EngineController.swift:602`,
  `FanOutEngine.swift:621`, `202-204`); Solo wird danach angewendet (`EngineController.swift:616`). Ein
  Slot ohne Eintrag bekaeme 1.0 (`FanOutEngine.swift:203`), aber das ist der gespeicherte Normalwert,
  kein Sprung.
- Einziger denkbarer Kurzzeiteffekt: zwischen `reseedSlotGains` und `applySoloGains` spielen bei aktivem
  Solo alle Slots einen Moment mit ihrem gespeicherten Gain. Das betrifft nur Solo und haette keine
  Sekunde Dauer. Plausibel, ungeprueft, fuer den Melder vermutlich irrelevant.
- CASE-007-Freeze (`VolumeTracker.swift:239-251`) greift nur bei Wechsel des Standardgeraets, nicht beim
  Hinzufuegen eines Paars.

Ergebnis: Lesart 1 ist am Code und am Header belegt, ihre Hoerbarkeit setzt eine konstante Daempfung des
App-Pfads voraus. Lesart 2 ist am Code widerlegt.

### 2.4 Was der Melder liefern sollte, um Hypothesen zu trennen

Siehe Abschnitt 7 (kopierbarer Text). Die Fragen sind so gewaehlt, dass jede Antwort eine Hypothese
staerkt oder ausschliesst:

| Frage | trennt |
|---|---|
| Welches Geraet ist "Sound Output" waehrend des Routings | H-C gegen H-A/H-B; Voraussetzung fuer Lesart 1 |
| KA6 MK1 oder MK2, wirken die Lautstaerketasten an der KA6 | Software-Modus oder Hardware-Regler (H-D) |
| Prozentwert des Hauptreglers oben im App-Panel, Test mit 100 % | H-B |
| Aendert sich die Absenkung mit der Systemlautstaerke | H-C (wandert mit) gegen H-A (konstant) |
| Spielen 5&6 waehrend der Boost-Sekunde weiter oder sind sie still | Lesart 1 (still) |
| Optional: Log-Auszug | zeigt `volumeControl=software/main/channels` (`VolumeTracker.swift:275`, persistierte Stufe) |

---

## 3. Code-Analyse

Gelesen: alle Dateien unter `v4/AudioRouterKit/Sources/AudioRouterKit/` und `v4/AudioRouterNow4/`
(Pegelpfad vollstaendig, UI nur auf Verbraucher von Lautstaerke und Gain), dazu
`VolumeScalingTests.swift`, `VolumeControlChannelsTests.swift`, Testliste der Kit-Tests, die SDK-Header
`CATapDescription.h` und `AudioHardware.h`.

### 3.1 Signalpfad-Tabelle (Quelle bis Ausgang)

| Nr. | Stufe | Ort | Kann den Pegel aendern? | Befund |
|---|---|---|---|---|
| 1 | Prozesse geben an das Standardgeraet aus (ausserhalb der App) | macOS | ja, falls das Geraet eine Software-Lautstaerke des Systems haette | unbekannt fuer die KA6 des Melders; bei der KA6 MK2 gibt es keinen Regler (`15:105`) |
| 2 | Process Tap, global, Stereo-Mixdown, eigener Prozess ausgeschlossen | `FanOutEngine.swift:364-370` | **moeglich**: "Mix all processes to a stereo stream" (`CATapDescription.h:58-61`), Downmix-Koeffizienten sind nicht dokumentiert | plausibel, ungeprueft (H-A). Bei Stereo-Standardgeraeten belegt die Messung zu CASE-004 Unity bei 100 % (`feedback/CASE-004_*.md`, Abschnitt Messung, Zeile 62) |
| 3 | Stummschaltung der Quelle | `FanOutEngine.swift:376` | ja, Originalpfad an/aus | `.mutedWhenTapped`: stumm nur, solange gelesen wird (`CATapDescription.h:26-28`) |
| 4 | Tap-Format, Abtastrate, Bittiefe | nicht gesetzt, nicht gelesen | nein (Annahme Float32) | `kAudioTapPropertyFormat` existiert (`AudioHardware.h:2018-2021`), wird nirgends gelesen. Diagnose-Kandidat |
| 5 | Aggregate: Master zuerst, alle weiteren Subgeraete mit Drift-Kompensation, Tap mit Drift-Kompensation | `FanOutEngine.swift:542-568` | nein (Abtastratenwandlung aendert den Pegel nicht nennenswert) | belegt im Code; Pegelneutralitaet der SRC plausibel |
| 6 | Tap-Puffer = letzter Eingangspuffer | `FanOutEngine.swift:986-1014` | nein | falscher Index ergaebe Stille, nicht -10 dB |
| 7 | `vol` aus dem Tracker | `FanOutEngine.swift:1019` | **ja** | Hardware-Modus: VolumeScalar Element 0 oder 1 (`VolumeTracker.swift:466-480`); Software-Modus: interner Wert `softwareVolume` (`VolumeTracker.swift:461-464`, Start 1.0 `:97`) |
| 8 | Zuordnung pro Slot `slotAppliesVol` | `FanOutEngine.swift:602-618`, `1456-1477` | ja | fremde Geraete und Software-Modus: `vol`; Standardgeraet mit `.main`: 1.0 |
| 9 | `targetSV = effectiveVolume * gain` | `FanOutEngine.swift:1098-1100`, `1527-1554` | ja | Mute (`vol <= 0`) schlaegt alles; `gain` auf [0,1] geklemmt (`SlotGains.swift:47-52`), die App kann nie verstaerken |
| 10 | Rampe gegen Zipper | `FanOutEngine.swift:1101-1104` | nur innerhalb eines Callbacks | erster Callback nach Aufbau springt ohne Rampe (`:1102`) |
| 11 | DelayLine | `FanOutEngine.swift:1112-1171`, `DelayLine.swift:96-100`, `154-155` | nein | reine Kopie, Faktor danach |
| 12 | Schreiben in `ioOutputData` | `FanOutEngine.swift:1172-1228` | nur `* s` | Zuweisung `=`, keine Summierung, kein Limiter, kein Clipping, kein Dither, kein 0.5 oder 1/n |
| 13 | Kanalwahl: L/R des Taps auf `channelOffset` und `+1` | `FanOutEngine.swift:1203-1226`, `867-875` | nein | SPDIF 5&6 ist nur ein Offset (4); keine Sonderbehandlung digitaler Ausgaenge (Suche nach "spdif/digital/optical" trifft nur Kommentare, `FanOutEngine.swift:592`, `1434`) |
| 14 | Hardware-Lautstaerke des Zielgeraets | ausserhalb der App | ja | KA6 MK2: keine; Frontregler der KA6 MK2 wirkt analog (plausibel, ungeprueft) |
| 15 | Anzeige: Peaks und Welle | `FanOutEngine.swift:1045`, `1076`, `EngineController.swift:771-786` | nein (nur Anzeige) | Peak = Tap-Peak mal `vol`, im Poll mal `gain`. Nuetzlich als grobe Pegelanzeige |

### 3.2 Kennt der Code den Unterschied "Tap vor oder nach der Geraetelautstaerke"?

- Implizit ja, und fuer die drei Gruppen in sich schluessig (belegt in der Logik, `FanOutEngine.swift:1421-1477`):
  Der Tap greift die Prozessausgabe ab, also **vor** der Hardware-Lautstaerke des Geraets. Deshalb bekommt
  ein Standardgeraet mit Hauptregler 1.0 (die Hardware daempft selbst), fremde Geraete bekommen `vol`
  (Fernbedienung), der Software-Modus bekommt `vol` (die App ist der einzige Regler).
- Die Messung zu CASE-004 (Forenkontakt, Kontrollgruppe, Abweichung 0,04 dB) stuetzt "Tap vor der
  Hardware-Lautstaerke" fuer Stereo-Geraete mit Hauptregler.
- **Nicht modelliert:** dass `VolumeScalar` ein Reglerwert ist und keine lineare Amplitude. Die App
  multipliziert fremde Ziele linear mit dem Skalar (`FanOutEngine.swift:1019`, `1098`). Das echte
  Hardware-dB eines Geraets steht in `kAudioDevicePropertyVolumeDecibels` und wird nirgends gelesen. Fuer
  fremde Ziele (H-C) ergibt das `20*log10(vol)`, unabhaengig von der Kurve des Standardgeraets.
- **Nicht modelliert:** ob der Stereo-Mixdown des Taps bei einem Mehrkanal-Standardgeraet verlustfrei ist
  (H-A).

### 3.3 Gruppen

| Gruppe | Beispiel | Faktor im App-Pfad (Build 13) | Originalpfad (App aus) | Abstand App zu Original |
|---|---|---|---|---|
| Standardgeraet mit Hauptregler | MacBook-Lautsprecher, NI Audio 4 DJ | 1.0, Hardware daempft | Hardware daempft | 0 dB (plus H-A, falls Mehrkanal: Audio 4 DJ hat 4 Kanaele) |
| Standardgeraet nur mit Kanalreglern | (am Entwickler-Mac keins) | Paar 1&2: 1.0; hoehere Paare `vol` | Hardware daempft Stereopaar | Paar 1&2: 0 dB; hoehere: `20*log10(vol)` |
| Standardgeraet im Software-Modus | KA6 MK2, BenQ-Monitor | `softwareVolume * gain` | Unity (kein Regler) | `20*log10(softwareVolume)` (plus H-A) |
| Fremdes Ziel (nicht Standardgeraet) | KA6, wenn Mac-Studio-Lautsprecher Standard sind | `vol * gain` | Unity, falls KA6 vorher Standard war | `20*log10(vol)` |
| Digitalausgang | SPDIF 5&6 | wie das Geraet, keine Sonderbehandlung | Originalpfad spielt dort nichts | im Normalbetrieb wie analog; waehrend der Luecke still |
| Virtuelle Geraete | Loopback, BlackHole | je nach Regler wie oben | wie oben | wie oben |

### 3.4 dB-Tabelle der Kandidatenstellen

`dB = 20*log10(Faktor)`. Ziel: welche Stelle ergibt rund -10 dB (Faktor ca. 0,316), konstant, unabhaengig
von der Paarzahl, auch bei Per-Ausgang-Regler 100 %.

| Stelle | Faktor | dB | Bedingung | passt zur Meldung? |
|---|---|---|---|---|
| Software-Modus, App-Regler (`softwareVolume`) | 0,32 | -9,9 | KA6 Standard, App-Hauptregler bei 32 % | **ja**, konstant, alle Paare gleich (H-B). Aber: jeder Start setzt auf 100 % (D1), er muesste ihn selbst gesenkt haben |
| Software-Modus, App-Regler | 0,50 / 0,70 | -6,0 / -3,1 | 50 % / 70 % | nur bei passender Stellung |
| Fremdes Ziel, `vol` eines anderen Standardgeraets | 0,30 | -10,5 | Systemlautstaerke 30 % | ja fuer konstant und alle Paare; wandert aber mit der Systemlautstaerke (H-C); Boost auf der KA6 dann nicht erklaert |
| vol² (Tag `v4.1`, zweites Paar, Hauptregler) | 0,3² | -20,9 (relativ -10,5) | nur Paar ab 3&4, nur Hauptregler | **nein** (ein Paar allein betroffen, nicht konstant) |
| vol² bei ID-Abweichung (R-D) | vol² | -20*log10(vol) zusaetzlich | Tracker-ID passt nicht zum Standardgeraet, nur Hauptregler | unwahrscheinlich, bliebe bis zum naechsten Aufbau |
| Tap-Downmix 6 Kanaele, Mittelwert je Seite (1/3) | 0,333 | **-9,54** | KA6 (6 Ausgaenge) ist Standardgeraet | **ja**, konstant, unabhaengig von Lautstaerke und Paarzahl (H-A, ungeprueft) |
| Tap-Downmix 5.1 mit normierter ITU-Matrix (1/(1+0,707+0,707)) | 0,414 | -7,66 | Geraet meldet 5.1-Layout | ungefaehr (Schaetzung des Melders "ca. 10 dB") |
| Tap-Downmix 6 Kanaele, Leistungsnorm (1/sqrt(3)) | 0,577 | -4,77 | wie oben | eher nein |
| Tap-Downmix 4 Kanaele, Mittelwert (1/2) | 0,5 | -6,02 | NI Audio 4 DJ Standard | Prueffall fuer den Entwickler |
| Equal-Power-Pan, Mono-Fuellung (1/sqrt(2)) | 0,707 | -3,01 | im Code nicht vorhanden | nein |
| Waveform-Mono (L+R)*0,5 | 0,5 | -6,02 | nur Anzeige (`FanOutEngine.swift:1057`) | nein, nicht im Audiopfad |
| Per-Ausgang-Regler | `gain` | 20*log10(gain) | Regler unter 100 % | laut Melder 100 %, scheidet aus |
| Solo | 0 | stumm | fremdes Solo | nein |

Rechenbeispiel H-B und H-C: -10 dB entsprechen einem Regler- oder Systemwert von 31,6 %.

### 3.5 Verhalten beim Hinzufuegen/Entfernen (Reihenfolge und Zeitkonstanten)

| Schritt | Ort | Dauer | Originalpfad |
|---|---|---|---|
| UI-Aktion, `addOutputConfig`/`removeOutputConfig` | `EngineController.swift:547-572` | sofort | stumm (Tap wird gelesen) |
| `applyOutputsIfRouting`, Task auf MainActor | `EngineController.swift:577-603` | Takt | stumm |
| `setOutputGains` | `EngineController.swift:602` | sofort | stumm |
| `teardownAggregate`: IOProc stoppen und zerstoeren, Scratch frei, Aggregate zerstoeren | `FanOutEngine.swift:712-741` | unbekannt (CoreAudio-Aufrufe, typisch zweistellige bis dreistellige ms, ungeprueft) | **ab hier hoerbar** (`CATapDescription.h:27`) |
| Wartezeit | `FanOutEngine.swift:318` | 200 ms (belegt) | hoerbar |
| Neuaufbau: Standardgeraet lesen, Master waehlen, Aggregate erzeugen, Slots, Puffer-Pruefung, IOProc anlegen | `FanOutEngine.swift:426-682` | unbekannt (Aggregate mit USB-Geraeten, ungeprueft) | hoerbar |
| `AudioDeviceStart` | `FanOutEngine.swift:685` | unbekannt (Geraetestart) | hoerbar bis zum ersten Lesen |
| erster Callback, `targetSV` ohne Rampe | `FanOutEngine.swift:1102` | ab hier | stumm, App-Pfad wieder aktiv |
| Lifecycle neu, SR-Listener nach 1 s | `EngineController.swift:610-612`, `DeviceLifecycleManager.swift:166-180` | 1 s Verzoegerung, pegelneutral | stumm |

Weitere Zeitkonstanten, alle ohne Pegelwirkung im Warm-Restart: Auto-Start 2 s plus 2 s
(`EngineController.swift:323`, `417`), Restart-Debounce 2 s bzw. 3 s (`DeviceLifecycleManager.swift:36-38`,
`257`, `291`), SR-Debounce 0,5 s (`DeviceLifecycleManager.swift:404`), Freeze 4 s
(`VolumeTracker.swift:532`). StableOutput (`DeviceLifecycleManager.swift:229-258`) setzt nur das
Standardgeraet zurueck und loest einen vollen Neustart aus, beruehrt keinen Faktor.

**Voller Neustart** (`restartRouting`, `EngineController.swift:424-447`): `engine.stop()` zerstoert Tap und
Tracker (`FanOutEngine.swift:747-761`), `engine.start` legt beides neu an. Auch hier gibt es eine Luecke mit
Originalpfad, zusaetzlich startet der neue Tracker im Software-Modus mit `softwareVolume = 1.0` (D1).

### 3.6 Aenderungen am Pegelpfad zwischen 4.0.1, 4.1 und 4.1.1

- Seit Tag `v4.0.1` geaenderte Commits an den Pegeldateien: `4b8d7e2` (W2), `c1150cc` und `a76cca8`
  (CASE-004-B), sonst Kommentare, Solo (`aabe549`, `6e71278`, `cba4489`), Slot-Grenzen (`f4ce7ea`,
  `86f8244`), Anzeige (`d66d1c7`). Belegt per `git log v4.0.1..HEAD` auf FanOutEngine, VolumeTracker,
  SlotGains, DelayLine, EngineController.
- Der IOProc-Rechenweg (Tap lesen, `targetSV`, Schreiben) ist seit 4.0.1 unveraendert; geaendert hat sich nur
  die Berechnung von `slotAppliesVol`. `.mutedWhenTapped` stammt aus dem ersten v4-Commit `671f202`, ebenso
  die 200-ms-Wartezeit (`git log -S`).
- Folgerung, plausibel: Die Luecke und eine eventuelle Tap-Downmix-Daempfung bestehen seit 4.0.0
  unveraendert. Der Melder hat beides schon in Build 11 gemeldet (Erstmeldung: beide Paare, Spike).

### 3.7 Beim Lesen gefundene Defekte (gemeldet, nicht behoben)

| Nr. | Befund | Beleg | Richtung |
|---|---|---|---|
| D1 | Im Software-Modus wird der App-Regler nicht gespeichert. Jeder Start und jeder volle Neustart erzeugt einen neuen Tracker mit `softwareVolume = 1.0`. Hat der Nutzer den Regler gesenkt, spielt die App nach einem Geraeteereignis ploetzlich mit 100 %. | `VolumeTracker.swift:97`, `582-588`; `FanOutEngine.swift:290-294`, `759-760`; `EngineController.swift:398`, `429-432` | **laut**. Sichtbar (Regler zeigt dann 100 %), aber ohne Rueckfrage |
| D2 | Luecke mit Originalpfad auch beim vollen Neustart (Tap wird zerstoert und neu erzeugt) | `EngineController.swift:429-432`, `FanOutEngine.swift:752-756`, `283` | laut, wenn App-Pfad leiser als Original |
| D3 | Falsche Ursachenangabe zum Boost | CASE-004-B Abschnitt 3 und 4; `CHANGELOG.md:86`; `RELEASE_NOTES.md:169`; Store-Text `13-appstore-texte.md`, What's New Absatz 2 | Dokumentation |
| D4 | Erster Callback nach jedem Aufbau ohne Einblendung (harter Einsatz, moegliches Knacken) | `FanOutEngine.swift:934`, `1102` | kosmetisch, kein Pegel |
| D5 | `kAudioTapPropertyFormat` wird nie gelesen; das Format des Taps (Kanalzahl, Rate, Float) ist nur angenommen | `FanOutEngine.swift:996-1014` | Diagnose-Luecke |

### 3.8 Testabdeckung und Luecken

- `VolumeScalingTests.swift` (19 Tests) und `VolumeControlChannelsTests.swift` (22 Tests) pruefen reine
  Funktionen: `computeSlotAppliesVol`, `effectiveVolume`, `slotTargetSV`, `resolveVolumeControl`,
  `resolveMuteElement`. Kein Test beruehrt den IOProc-Block, den Tap oder einen echten Puffer (Suche nach
  `makeDirectIOBlock`, `ioOutputData`, `AudioHardwareCreateProcessTap` in `Tests/`: kein Treffer).
- Luecke T1: kein Test des Render-Blocks mit synthetischem Signal (Eingang bekannt, Ausgangspegel pro Slot
  pruefen). `makeDirectIOBlock` ist `private`.
- Luecke T2: kein Test, der Lautstaerke am echten Ausgang misst; die Meldung ist mit Unit-Tests grundsaetzlich
  nicht abbildbar (Tap-Downmix, Originalpfad in der Luecke sind Betriebssystemverhalten).
- Luecke T3: kein Test der Reihenfolge Abbau, Wartezeit, Aufbau in Bezug auf den Originalpfad.
- Luecke T4: kein Test fuer D1 (Software-Regler ueberlebt Neustart nicht).
- Die Hoerprobe zu Build 13 (`11`, E6 bis E8) lief mit der NI Audio 4 DJ als Systemausgabe, ohne Referenz
  und ohne Messung. Sie konnte weder den Software-Modus noch eine konstante Daempfung pruefen.

---

## 4. Hypothesen-Rangliste

### 4.1 Boost beim Hinzufuegen/Entfernen

| Hypothese | Wahrscheinlichkeit | Beleg | Was sie widerlegen wuerde |
|---|---|---|---|
| B-1 Originalpfad in der Luecke (`.mutedWhenTapped`, Tap ungelesen) | **85 %** | belegt: `FanOutEngine.swift:376`, `317-318`, `712-741`, `685`; `CATapDescription.h:26-28`; Dauer laut Kommentar `:308` | Loopback zeigt waehrend Add/Remove nur Stille oder App-Pegel; oder 5&6 spielen in der Sekunde weiter |
| B-2 kurze Ueberlappung Original plus App an den Raendern der Luecke (Summe bis +6 dB) | 5 % | plausibel, ungeprueft | Zeitverlauf zeigt flaches Plateau auf Originalpegel |
| B-3 Faktor springt (Solo-Reihenfolge, Gain-Seed) | 5 % | `EngineController.swift:602`, `616`; nur bei Solo | Melder nutzt kein Solo |
| B-4 anderes (SR-Wechsel, Treiber) | 5 % | unbekannt | |

### 4.2 Konstante Daempfung um ca. 10 dB

| Hypothese | Wahrscheinlichkeit | Begruendung | Was sie widerlegen wuerde |
|---|---|---|---|
| H-A Stereo-Downmix des globalen Taps daempft, wenn das Standardgeraet mehr als 2 Kanaele hat | **35 %** | Passt zu allen Merkmalen: konstant, unabhaengig von Paarzahl, Lautstaerke und Per-Ausgang-Regler; erklaert, warum die Messung zu CASE-004 an Stereo-Geraeten bei 100 % Unity zeigte; 1/3 je Seite ergaebe -9,54 dB. Header sagt nur "Mix all processes to a stereo stream" (`CATapDescription.h:58-61`). Koeffizienten unbekannt | Diagnose-Test-App: Tap-RMS einer -23,01-dBFS-Datei identisch fuer MacBook-Lautsprecher und KA6 MK2 als Standardgeraet |
| H-B Hauptregler der App im Software-Modus unter 100 % | 20 % | KA6 ohne Hardware-Regler: die Lautstaerketasten wirken nicht, der Melder regelt ueber die App. "Output-Slider auf 100 %" meint vielleicht nur die Geraetekarten. Gegen H-B: jeder Start setzt auf 100 % (D1) | Melder bestaetigt Hauptregler 100 % und Daempfung bleibt |
| H-C KA6 ist nicht Standardgeraet, bekommt `vol` eines anderen Standardgeraets linear | 15 % | -10 dB bei 32 % Systemlautstaerke. Gegen H-C: dann haette die KA6 in der Luecke Stille, keinen Boost | Melder: KA6 ist Sound Output; oder Daempfung aendert sich nicht mit der Systemlautstaerke |
| H-D geraete- oder treiberspezifisch (KA6 MK1 mit NI-Treiber, Treiber-Lautstaerke, Modus im Aggregate, SPDIF) | 15 % | Modell und Treiber des Melders unbekannt; seine Erstmeldung nannte 20 dB | Gleiches Ergebnis an der KA6 MK2 des Entwicklers |
| H-E keine echte konstante Daempfung; Lautheitsvergleich ohne Referenz | 10 % | Melder schaetzt ausdruecklich ohne Kalibrierung; der Boost liefert aber einen direkten Vergleich, das spricht gegen H-E | kalibrierte Messung zeigt 0 dB |
| H-F unentdeckter Rechenfehler der App (z. B. R-D vol² bei ID-Abweichung) | 5 % | im Software-Modus nicht erreichbar | Instrumentierung: Slot-RMS gleich Tap-RMS plus `20*log10(targetSV)` |

Summe 100 %. Die Prozentwerte sind begruendete Einschaetzungen, keine Messung.

---

## 5. Loesungsdesign

Grundsatz: erst messen, dann bauen. Jede Aenderung darf hoechstens leiser oder kuerzer werden als
heute, nie lauter oder laenger ("im Zweifel leiser").

### 5.1 Reproduktion und Messung durch den Entwickler (vor jeder Code-Aenderung)

**Sicherheit vor jeder Messung:** Lautsprecher und Kopfhoerer von der KA6 abziehen oder den Frontregler
ganz zu; Direct Monitoring der KA6 aus (sonst Rueckkopplung ueber das Loopback-Kabel); Testsignal nur mit
-20 dBFS Spitze. Gemessen wird ueber Instrumentierung und Aufnahme, nicht ueber das Ohr.

**Testsignal erzeugen** (Spitze -20 dBFS, RMS -23,01 dBFS, 1 kHz, Stereo, 48 kHz, 20 s):

```
ffmpeg -hide_banner -f lavfi -i "aevalsrc=0.1*sin(2*PI*1000*t)|0.1*sin(2*PI*1000*t):s=48000:d=20" -c:a pcm_f32le /private/tmp/arn-meas/sine1k_m20pk.wav
ffmpeg -hide_banner -i /private/tmp/arn-meas/sine1k_m20pk.wav -af astats=measure_perchannel=none -f null /dev/null
```

Wiedergabe: `afplay /private/tmp/arn-meas/sine1k_m20pk.wav` (spielt auf das Standardgeraet).

**Messung M1, lautlos, Tap-Pegel je Standardgeraet (prueft H-A, H-F):** mit der Diagnose-Test-App
(5.2). Standardgeraet nacheinander KA6 MK2 (nichts angeschlossen), NI Audio 4 DJ (nichts angeschlossen),
MacBook-Lautsprecher (Lautstaerke auf einer Stufe; der Tap greift vor der Hardware-Lautstaerke ab,
plausibel nach 3.2). App-Hauptregler 100 %, Per-Ausgang-Regler 100 %, ein Paar. Erwartung ohne H-A: Tap-RMS
-23,0 dBFS plus/minus 0,2 dB auf allen drei Geraeten.

**Messung M2, Ende-zu-Ende per Loopback (prueft H-A bis H-F gemeinsam und B-1):**

- Digital (bevorzugt, falls die KA6 MK2 S/PDIF-Ein- und Ausgang hat; die 6 Ausgabekanaele in `15:105`
  sprechen dafuer, am Geraet pruefen): Koaxialkabel S/PDIF-Out auf S/PDIF-In. Bitgenau, kein Analogregler.
  App routet 1&2 und 5&6. Aufnahme des S/PDIF-Eingangs, Vergleich mit dem bekannten Dateipegel
  (-23,01 dBFS RMS).
- Analog: Line-Out 1/2 auf Line-In 1/2, Frontregler und Gain-Regler waehrend der ganzen Messung nicht
  bewegen. Vergleich App aus (Originalpfad) gegen App an.
- Aufnahme (Terminal braucht Mikrofonfreigabe):

```
ffmpeg -hide_banner -f avfoundation -list_devices true -i ""
ffmpeg -hide_banner -f avfoundation -i ":<Index der KA6>" -t 40 -c:a pcm_f32le /private/tmp/arn-meas/rec_<fall>.wav
```

- Kanalwahl fuer S/PDIF-In (Kanalnummern am Geraet pruefen):
  `ffmpeg -i rec.wav -af "pan=stereo|c0=c4|c1=c5" -c:a pcm_f32le rec_spdif.wav`

**Messung M3, Zeitverlauf beim Hinzufuegen/Entfernen (prueft B-1):** Aufnahme wie M2 laufen lassen,
waehrend `afplay` spielt, nach 10 s ein Paar hinzufuegen, nach 20 s entfernen. Auswertung mit dem Skript
unten. Erwartung bei B-1: auf 1/2 ein Abschnitt von ca. 0,5 bis 1 s auf Originalpegel, auf 5/6 im
selben Abschnitt Stille.

**Messung M4, Gegenprobe H-C:** KA6 als fremdes Ziel, MacBook-Lautsprecher als Standardgeraet,
Systemlautstaerke 30 %, 50 %, 100 %. Erwartung: -10,5 / -6,0 / 0 dB auf der KA6 (rein rechnerisch).

**Messung M5, Gegenprobe H-B und D1:** Software-Modus, App-Regler 32 %, dann Stop und Start, dann ein
voller Neustart (z. B. Standardgeraet wechseln und StableOutput zuruecksetzen lassen). Erwartung nach D1:
nach Start bzw. Neustart wieder 0 dB.

**Auswerte-Skript** (Python 3 mit numpy, beides auf dem Entwickler-Mac vorhanden; Datei z. B.
`/private/tmp/arn-meas/levels.py`, nicht ins Repo):

```python
import sys, subprocess, numpy as np
path = sys.argv[1]; win_ms = float(sys.argv[2]) if len(sys.argv) > 2 else 50.0
raw = subprocess.run(["ffmpeg", "-v", "error", "-i", path, "-f", "f32le", "-ac", "2", "-ar", "48000", "pipe:1"],
                     check=True, capture_output=True).stdout
x = np.frombuffer(raw, dtype=np.float32).reshape(-1, 2)
n = int(48000 * win_ms / 1000)
def db(v): return 20 * np.log10(max(v, 1e-9))
prev = None
for i in range(0, len(x)-n, n):
    seg = x[i:i + n]
    l, r = (db(np.sqrt(np.mean(seg[:, c] ** 2))) for c in (0, 1))
    flag = ""
    if prev is not None and abs(l-prev) > 3: flag = "  <== Sprung %.1f dB" % (l-prev)
    print("%7.2f s  L %7.2f dBFS  R %7.2f dBFS%s" % (i / 48000, l, r, flag))
    prev = l
print("Gesamt RMS L %.2f dBFS, R %.2f dBFS" % (db(np.sqrt(np.mean(x[:, 0] ** 2))), db(np.sqrt(np.mean(x[:, 1] ** 2)))))
```

Aufruf: `python3 -I /private/tmp/arn-meas/levels.py /private/tmp/arn-meas/rec_spdif.wav 50`

### 5.2 Diagnose-Instrumentierung (Test-App, ohne Verhaltensaenderung)

Nur in einer Test-App (eigener Bundle-Name wie bei den frueheren "TEST"-Apps), hinter einem
Compile-Flag `ARN_LEVEL_DIAG`, das im Release-Schema nicht gesetzt ist. Kein Schreibzugriff auf Audio,
keine Allokation und kein Logging im IOProc. Kategorie `LevelDiag`, Subsystem fest
`com.mauriciomorkun.audiorouternow`.

| Nr. | Was | Ort | Wie |
|---|---|---|---|
| I1 | Tap-Beschreibung und Tap-Format nach `createTap` | `FanOutEngine.swift` nach `:386` | `kAudioTapPropertyFormat` lesen (`AudioHardware.h:2018-2021`): Rate, Kanaele, Flags; dazu `muteBehavior`, `isMixdown`, `isMono` der Beschreibung |
| I2 | Standardgeraet beim Aufbau | `FanOutEngine.swift` nach `:619` | UID-Praefix, Kanalzahl, bevorzugtes Stereopaar (`kAudioDevicePropertyPreferredChannelsForStereo`), Kanal-Layout-Tag, `volumeControl`, `vol`, Gains, `slotAppliesVol`, `targetSV` je Slot |
| I3 | Pegel pro Sekunde | neue Datei `LevelDiag.swift` im Kit (RT-Box wie `PeakMeters`), Aufnahme im IOProc nach dem Schreiben | Summe der Quadrate und Framezahl fuer Tap L/R (vor `vol`) und je Slot fuer die geschriebenen Samples; `EngineController.poll()` liest einmal pro Sekunde, rechnet dBFS, loggt `tap=-23.01 slot0=-23.01 (sv=1.000) slot1=...` |
| I4 | Zeitstempel Warm-Restart | `FanOutEngine.swift:313-332`, `685` | T0 Eintritt `updateOutputs`, T1 nach `teardownAggregate`, T2 nach Wartezeit, T3 nach `AudioHardwareCreateAggregateDevice`, T4 nach `AudioDeviceStart`, T5 erster Callback (RT schreibt `mach_absolute_time` einmalig in eine atomare Box); Log: Luecke = T5 minus T0 |
| I5 | Software-Regler | `VolumeTracker.swift:582-588`, `:461-464` | Log bei Setzen und bei Tracker-Start, damit D1 sichtbar wird |

Auslesen (rueckwirkend, `log stream` zeigt nur neue Eintraege):

```
/usr/bin/log show --last 15m --info --debug --predicate 'subsystem == "com.mauriciomorkun.audiorouternow" AND category == "LevelDiag"'
```

Entscheidungstabelle:

| Messwert | Folgerung |
|---|---|
| I3 Tap-RMS gleich auf Stereo- und 6-Kanal-Standardgeraet (plus/minus 0,2 dB) | H-A verworfen |
| I3 Tap-RMS auf KA6 rund 9,5 dB (oder ein anderer fester Wert) unter MacBook | H-A bestaetigt, der Wert verraet die Matrix |
| I3 Slot-RMS gleich Tap-RMS plus `20*log10(sv)` | App-Arithmetik korrekt, H-F verworfen |
| I2 `vol` unter 1 bei Einstellung des Melders | H-B (Software) oder H-C (fremdes Ziel) |
| M3 Plateau auf Originalpegel, Dauer etwa T5 minus T0, 5/6 still | B-1 bestaetigt |
| M3 mit Testvariante `.muted` (5.3): Stille statt Plateau | Fix B1 wirksam |

### 5.3 Loesung fuer den Boost (B-1)

| Option | Aenderung | Wirkung | Risiko | Bewertung |
|---|---|---|---|---|
| **B1** | `muteBehavior = .muted` statt `.mutedWhenTapped` (`FanOutEngine.swift:376`) | Luecke wird Stille statt Originalpfad | Bei verweigerter Audio-Aufnahme (TCC) eventuell gar kein Ton statt Originalton (ungeprueft); haengt die App mit lebendem Tap, bleibt das System still (leise Richtung); nach Absturz sollte der private Tap mit dem Prozess verschwinden (ungeprueft, testen mit Beenden per Aktivitaetsanzeige) | **empfohlen nach Messung**, kleinste Aenderung, leise Richtung |
| B2 | Nur fuer die Dauer des Warm-Restarts auf `.muted` umschalten, ueber `kAudioTapPropertyDescription` (laut `AudioHardware.h:2015-2017` setzbar), nach `AudioDeviceStart` zurueck | wie B1, ausserhalb des Umbaus unveraendert | mehr Zustaende, Rueckschalten muss auch im Fehlerpfad sicher sein; Wirkung des Setzens zur Laufzeit ungeprueft | Alternative, falls B1 beim TCC-Fall schlecht ausfaellt |
| B3 | Neues Aggregate aufbauen, bevor das alte abgebaut wird | keine Luecke | zwei IOProcs auf einem Tap (K1, doppeltes Audio, laut) | **verworfen** |
| B4 | Nur Wartezeit 200 ms verkuerzen | Luecke kuerzer | bleibt laut, Settle-Grund (`:318`) unbekannt | verworfen als alleinige Massnahme |

D2 (voller Neustart) wird von B1 nur teilweise erfasst: zwischen Zerstoeren und Neuanlegen des Taps gibt
es keinen Tap. Vollstaendig nur, wenn `restartRouting` den Tap behaelt. Groesserer Eingriff, Empfehlung
4.2, im Plan als offene Entscheidung.

### 5.4 Loesung fuer die Daempfung (abhaengig vom Messergebnis)

| Ergebnis | Loesung | Abwaegung |
|---|---|---|
| H-A bestaetigt | L1: Tap auf den Ausgabestrom des Standardgeraets (`initExcludingProcesses:andDeviceUID:withStream:`, `CATapDescription.h:99-111`) und das bevorzugte Stereopaar uebernehmen; Tap bei Wechsel des Standardgeraets neu anlegen | groesserer Umbau (Tap haengt dann am Geraet), Verhalten des Mixdowns auch dort zu messen. **Hebt den Pegel fuer alle betroffenen Nutzer um ca. 10 dB** (Gehoerschutz, siehe Risiken). Empfehlung: 4.2, mit Warnhinweis und Messung; nicht unter Zeitdruck in 4.1.1 |
| H-A bestaetigt | L2: festen Ausgleichsfaktor einbauen | **verworfen**: geraten, Koeffizienten nicht dokumentiert, koennte ueber 0 dBFS heben |
| H-B | kein Code-Fehler; UI-Hinweis "App volume" im Software-Modus, Antwort an den Melder | D1 getrennt bewerten: Speichern des Software-Reglers ist eine Aenderung in die leise Richtung (verhindert Sprung auf 100 %) |
| H-C | Verhalten erklaeren (fremde Ziele folgen der Systemlautstaerke linear, 3.2); Option "Systemlautstaerke nicht anwenden" pro Geraet fuer 4.2 im BACKLOG | keine Aenderung in 4.1.1 |
| H-D | Daten des Melders noetig (Modell, Treiber, Log) | nicht lokal loesbar |

### 5.5 Tests

- T1 Render-Test: `makeDirectIOBlock` testbar machen (Sichtbarkeit `internal`, kein Verhaltenswechsel),
  synthetische `AudioBufferList` mit -20-dBFS-Sinus als Tap, interleaved und non-interleaved Ausgaenge,
  Faelle Software-Modus (vol 1.0 und 0.32), `.main`, fremdes Ziel, Mute, Solo. Pruefung: Ausgangs-RMS je
  Slot gleich Eingangs-RMS plus `20*log10(targetSV)` auf 0,01 dB, Kanaele ausserhalb des Slots unberuehrt.
- T2 Reine Funktion fuer die Mute-Wahl des Taps (falls B2), mit Tests fuer Erfolgs- und Fehlerpfad.
- T3 Test fuer D1, falls der Software-Regler gespeichert wird (Wert ueberlebt Tracker-Neuanlage, Standard
  bei unbekanntem Geraet leise).
- Signalpfad am Geraet bleibt Messung (M2, M3), kein Unit-Test kann Tap-Downmix oder Originalpfad pruefen.

---

## 6. Ausfuehrungsplan

Ablauf je Schritt nach `.claude/CLAUDE.md`: Brainstorm, Plan, Umsetzung, Audit (Opus), Planung des
Update-Ablaufs durch Fable, Umsetzung Opus, eigenstaendiger Audit, hoechstens 3 Durchlaeufe.

| Nr. | Ziel | Dateien | Aenderung | Verifikation (Messung) | Rueckfall | Abbruch | Aufwand | haengt ab von | wer |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Einreichung 4.1.1 anhalten, Melder nicht mit "Fix"-Text anschreiben | keine | Entscheidung | Bestaetigung Entwickler | keiner noetig | | 5 min | | Entwickler |
| 1 | Rueckfrage an den Melder senden | keine (Text Abschnitt 7) | E-Mail | Antworten liegen vor | | keine Antwort in 7 Tagen: mit lokalen Daten weiter | 10 min | | Entwickler, Melder |
| 2 | Diagnose-Test-App bauen | Branch `diag/level-4.1.1` (nicht mergen), `FanOutEngine.swift`, neu `LevelDiag.swift`, `EngineController.swift`, `VolumeTracker.swift`, Schema mit `ARN_LEVEL_DIAG` | I1 bis I5 (5.2) | Release-Build ohne Flag byte-gleiches Verhalten: `swift test`, `xcodebuild test` gruen; Diff zeigt nur `#if ARN_LEVEL_DIAG`-Bloecke | Branch verwerfen | Instrumentierung veraendert Audio (I3 Slot-RMS ungleich Erwartung bei sv 1.0) | 0,5 bis 1 Tag | 0 | Opus, Audit |
| 3 | Messungen M1 bis M5 | Scratch `/private/tmp/arn-meas/` | keine | Protokoll mit Zahlen, Logauszuegen und Skriptausgaben in `docs/v4.1.1/18-messprotokoll.md` (Nachtrag 12.12.2026: umbenannt, siehe `docs/v4.1.2/README.md`) | | Messkette nicht stabil (Referenz ohne App weicht ueber 0,5 dB zwischen zwei Laeufen ab) | 2 bis 3 h | 2 | **nur Entwickler am Geraet** |
| 4 | Auswertung, Entscheidung | `18-messprotokoll.md` (Nachtrag 12.12.2026: umbenannt, siehe `docs/v4.1.2/README.md`), dieses Dokument nachfuehren, `feedback/CASE-004-B_*.md` (lokal) | Hypothesen bestaetigen oder verwerfen | Entscheidungstabelle 5.2 | | Ergebnis widerspricht allen Hypothesen: zurueck zu Analyse, Melder um Aufnahme bitten | 1 h | 1, 3 | Opus, Entwickler |
| 5 | Fix Boost (B1, sonst B2) | `FanOutEngine.swift:376` (B1) oder `:310-339` plus reine Funktion (B2), Tests | eine Zeile (B1) bzw. kleine Zustandslogik (B2) | M3 wiederholt: kein Abschnitt ueber App-Pegel waehrend Add/Remove (Skript: kein Sprung nach oben ueber 1 dB); Luecke ist Stille; TCC-verweigert-Fall und Beenden der App gepruefte Ergebnisse protokolliert | Commit umkehren | TCC-Fall ergibt dauerhaft Stille ohne Hinweis und B2 nicht machbar | B1 2 h inkl. Pruefung, B2 1 Tag | 4 | Opus, Audit, Entwickler misst |
| 6 | Daempfung je nach Ergebnis | siehe 5.4 | H-A: nur Plan fuer 4.2 plus BACKLOG; H-B: UI-Hinweis optional; D1: Entscheidung | M2 nach Aenderung: App-Pfad gleich Original plus/minus 0,5 dB, oder dokumentierter Grund | | Aenderung macht irgendeinen Fall lauter als Original | 0 bis 3 Tage | 4 | Fable Plan, Opus, Audit |
| 7 | Render-Test T1 (unabhaengig vom Ergebnis sinnvoll) | `FanOutEngine.swift` (Sichtbarkeit), neu `RenderBlockLevelTests.swift` | Test | Test schlaegt an, wenn man `vol * g` statt `targetSV` einbaut (Mutationsprobe) | | | 0,5 Tag | 2 (Kenntnis des Blocks) | Opus |
| 8 | Doku | `CHANGELOG.md`, `RELEASE_NOTES.md`, `v4/ARCHITECTURE.md`, `docs/v4.1.1/README.md`, `10`, `11`, `13`, `16`, `feedback/README.md`, `feedback/CASE-004-B_*.md` | D3 korrigieren, neue Ursache, Known limits | Audit gegen Code; grep auf verbotene Zeichen und Namen | | | 2 h | 4 bis 6 | Opus, Audit |
| 9 | Build 14 | `v4/project.yml` bzw. Build-Nummer, Archiv | Build 13 auf 14 | Preflight `v4/scripts/preflight.sh` ohne Abbruch, Archiv 4.1.1 (14), Test-App mit M3 | | Preflight bricht ab | 1 h | 5, 8 | Entwickler (Archiv, Upload) |
| 10 | TestFlight Build 14, Melder mit Messbitte | App Store Connect | Upload, Beta-Pruefung, "What to Test" neu | Rueckmeldung des Melders mit Werten | | Melder meldet erneut unveraendert: 4.1.1 ohne Pegelversprechen veroeffentlichen, Thema 4.2 | 1 bis 3 Tage Wartezeit | 9 | Entwickler, Melder |
| 11 | Einreichung 4.1.1 | App Store Connect | Version anlegen, Build 14, Texte nach Abschnitt 9 | Pruefliste `13`, Abschnitt 4 | | | 30 min | 10 oder Entscheidung | **nur auf Anweisung** |

Reihenfolge: 0 und 1 sofort und parallel; 2, dann 3; 4 nach 3 (und 1, falls Antworten da); 5 bis 8 nach 4;
9 bis 11 nacheinander. Schritt 7 kann parallel zu 3 laufen.

Ehrliche Einschaetzung: Den Boost-Mechanismus kann der Entwickler mit ca. 85 % Wahrscheinlichkeit lokal
nachstellen und mit B1 abstellen. Die Ursache der Daempfung laesst sich ohne Daten des Melders mit etwa
50 % lokalisieren (H-A ist lokal pruefbar, H-B und H-C nicht). Mit seinen fuenf Antworten steigt das auf
etwa 80 %; kalibrierte Messungen des Melders braucht es nur, wenn M1 bis M3 an der KA6 MK2 unauffaellig
sind (dann H-D).

### 6.1 Risiken

| Nr. | Risiko | Gegenmassnahme |
|---|---|---|
| R1 | Ein Fix der Daempfung (H-A) macht die App fuer betroffene Nutzer ca. 10 dB lauter; wer den Verstaerker hochgedreht hat, bekommt einen Sprung (Gehoerschutz) | nicht in 4.1.1; in 4.2 mit deutlichem Hinweis in "What's New" und Einblendung beim Start |
| R2 | `.muted` (B1) fuehrt in Fehlerzustaenden zu Stille ohne Erklaerung (TCC verweigert, App haengt) | Pruefung in Schritt 5 protokollieren; sonst B2 |
| R3 | Erneute Fehldiagnose und erneut ein Versprechen im Store-Text | Store-Text erst nach Messung; nur gemessene Aussagen |
| R4 | Messkette selbst verfaelscht (Frontregler bewegt, Direct Monitoring an, falsche Kanaele) | digitale Loopback bevorzugen; Referenzlauf ohne App vor und nach jeder Serie |
| R5 | Unterschied KA6 MK1/MK2 oder Treiber: lokal unauffaellig, beim Melder nicht | Frage 2 und Log des Melders |
| R6 | D1 bleibt bestehen und erzeugt einen lauten Sprung nach Geraeteereignissen | Entscheidung in Schritt 6, Speichern des Reglers ist leise Richtung |

---

## 7. Rueckfrage an den Melder (zum Kopieren)

Absaetze absichtlich einzeilig. Betreff-Vorschlag: "AudioRouterNow: a few quick questions about the level drop"

---

Hi, thank you very much for testing build 13 and for the clear description. It helped a lot. Your observation that the level goes back to the original level for about one second when you add or remove a pair is a very useful clue, and we now have a concrete idea what happens during that second.

Before we change anything, we would like to make sure we look at the right cause. Could you answer a few quick questions? No measuring equipment is needed for these.

1. While AudioRouterNow is routing, which device is selected under System Settings > Sound > Output: the Komplete Audio 6, the Mac Studio speakers, or something else?

2. Is your Komplete Audio 6 the first model (MK1) or the MK2? Without AudioRouterNow running, do the volume keys of the Mac change the level of the Komplete Audio 6, or do they do nothing?

3. At the top of the AudioRouterNow panel there is one main volume slider (above the device cards). What percentage does it show? Could you set it to 100 % and tell us whether the drop of about 10 dB is still there?

4. Does the size of the drop change when you change the Mac's system volume (for example 30 %, 60 %, 100 %)?

5. Are "Exclusive routing" and "Lock output device" switched on or off?

6. During the one second when the level goes up after adding or removing a pair: do outputs 5&6 (S/PDIF) keep playing in that second, or do they go silent while outputs 1&2 get louder?

7. Optional: if you are comfortable with Terminal, this command saves the app's log of the last 30 minutes to your desktop. It contains no audio, only technical messages. Please send the file: /usr/bin/log show --last 30m --info --predicate 'subsystem == "com.mauriciomorkun.audiorouternow"' > ~/Desktop/arn-log.txt

8. Optional, only if you like to measure: play a 1 kHz sine at -20 dBFS (we can send you a test file), record outputs 1&2 and 5&6 once with AudioRouterNow stopped and once with it routing, and record one moment where you add or remove a pair. Please keep your amplifier or headphones at a safe low level for this.

Thank you again for your patience and for the careful testing. We will not release a version that claims to fix this until we have measured it ourselves.

---

## 8. Offene Fragen

An den Entwickler:

1. Hat die KA6 MK2 S/PDIF-Ein- und Ausgang, und ist ein Koaxialkabel vorhanden (digitale Loopback, M2)?
2. Freigabe fuer die Diagnose-Test-App auf einem eigenen Branch, der nicht gemergt wird (Schritt 2)?
3. Einreichung 4.1.1: anhalten bis nach Schritt 4 (empfohlen), oder Build 13 mit korrigierten Texten ohne
   Pegelaussage einreichen und den Pegel in 4.1.2 oder 4.2 behandeln (Abschnitt 9)?
4. D1 (Software-Regler springt auf 100 %): in 4.1.1 beheben (leise Richtung) oder BACKLOG?
5. D2 (Luecke beim vollen Neustart): BACKLOG 4.2?
6. Liegt der genaue Wortlaut der zweiten Rueckmeldung vor (fuer die lokale Akte, nicht fuer Git)?

An den Melder: Abschnitt 7, Fragen 1 bis 6, dazu optional 7 und 8.

Unbekannt bleibt bis zur Messung: Downmix-Verhalten des globalen Taps bei 6 Kanaelen, Dauer der Luecke im
Einzelnen, Verhalten von `.muted` bei verweigerter Aufnahmefreigabe, Modell und Treiber der KA6 des Melders.

---

## 9. Auswirkungen auf Store-Texte und Release

Stand der Einreichung: Build 13 hochgeladen, vom Melder bereits getestet; Version 4.1.1 fuer App Review
nicht angelegt und nicht eingereicht (`13-appstore-texte.md`, "Lage am 09.12.2026").

| Text | Stelle | Problem | Massnahme |
|---|---|---|---|
| What's New, Absatz 2 | "the second pair was turned down twice ..." | gilt nur fuer Standardgeraete mit Hauptregler (`FanOutEngine.swift:1467-1468`); der Melder ist laut Rueckmeldung nicht dieser Fall, der Text liest sich aber wie seine Meldung | Satz auf den Mechanismus beschraenken und als Teilfall kennzeichnen, oder streichen |
| What's New, Absatz 2 | "This also removes a cause we found for a short burst of louder sound" | **am Code widerlegt** (2.2, 2.3) | streichen; mit Build 14 und B1 ersetzen durch belegte Aussage nach Messung M3 |
| What's New, Absatz 3 | Kanalregler, Mute | belegt, betrifft den Melder vermutlich nicht | kann bleiben |
| Review-Notiz, Punkt 1 | doppelter Faktor | Mechanismus korrekt beschrieben | kann bleiben; falls B1 kommt, einen Satz zur Tap-Stummschaltung ergaenzen |
| What to Test | "This build should fix the volume of a second channel pair ..." | fuer Build 14 falsch ausgerichtet | neu: Messbitte (Abschnitt 7, Punkt 8) und Hinweis auf niedrige Lautstaerke |
| CHANGELOG | `CHANGELOG.md:81`, `:86` | wie oben, D3 | korrigieren in Schritt 8 |
| RELEASE_NOTES | `RELEASE_NOTES.md:169` | D3 | korrigieren |
| ARCHITECTURE | `v4/ARCHITECTURE.md:134` | Annahme "Nutzermeldung zu CASE-004-B" als Grundlage | Hinweis, dass die Meldung inzwischen anders lautet |

Release-Varianten:

- **R1 (empfohlen):** 4.1.1 anhalten, Schritte 1 bis 9, Build 14 mit B1 (falls M3 B-1 bestaetigt) und
  korrigierten Texten, Melder testet Build 14 mit Messbitte, dann Einreichung auf Anweisung. Vorteil: der
  Boost ist ein Sprung nach oben und damit ein Gehoerschutzthema; ein Fix in die leise Richtung ist klein.
- **R2:** Build 13 mit korrigierten Texten einreichen (Tahoe-Fix und Hauptregler-Fix sind in sich richtig),
  Boost und Daempfung in 4.1.2. Vorteil: Tahoe-Fix frueher; Nachteil: der Melder bekommt ein Update ohne
  Besserung, und die bekannte Luecke bleibt.

Push, Tag, Merge, Upload und Einreichung nur auf ausdrueckliche Anweisung.

---

## Pruefung vor dem Commit

Suche in dieser Datei am 2026-12-11 vor dem Commit (`grep`):

- Gedankenstrich, Doppelbindestrich und En-Dash jeweils mit Leerzeichen, auch Bindestrich mit Leerzeichen
  auf beiden Seiten: 0 Treffer (zwei Treffer im Python-Skript wurden vor dem Commit entfernt).
- Vorname und Nachname des Melders, Ortsangabe aus der Akte, E-Mail-Zeichen: 0 Treffer.
- Namen und Handles der uebrigen Support- und Forenkontakte: 0 Treffer. Einziger Treffer der Suche nach
  dem Entwicklernamen ist das feste Log-Subsystem `com.mauriciomorkun.audiorouternow` (eigene Kennung).
- Python-Skript nach der Korrektur mit `python3 -I -m py_compile` geprueft.
