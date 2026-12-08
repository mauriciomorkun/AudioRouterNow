# v4.1.1: Plan W2, Software-Daempfung bei Geraeten mit Kanalreglern

Stand: 2026-12-07. Freigabe des Entwicklers fuer die Code-Aenderung: "vorher absichern".
Bezug: `10-offene-punkte.md` Abschnitt 2 (W2), `feedback/CASE-004*.md` (lokal), `v4/ARCHITECTURE.md`
Abschnitt VolumeTracker.

## 1. Ausgangslage (am Code gelesen)

- `FanOutEngine.computeSlotAppliesVol`: jeder Slot mit `uid == defaultOutputUID` bekommt Faktor
  1.0, sobald `VolumeTracker.defaultDeviceHasHardwareVolume` wahr ist. `channelOffset` wird
  ignoriert (CASE-004-B).
- `VolumeTracker.findVolumeElement`: erst Element 0 (Hauptregler), sonst Element 1. Gelesen wird
  nur dieses eine Element, daraus entsteht `vol`. Geschrieben (eigener Regler der App) wird
  Element 0, oder Element 1 plus Element 2. Hoehere Kanaele schreibt die App nie.
- Mute wird nur auf Element 0 gelesen und nur dort per Listener verfolgt.
- SDK-Header `AudioToolbox/AudioHardwareService.h`, `kAudioHardwareServiceDeviceProperty_VirtualMainVolume`
  (dieser Wert steht hinter den Lautstaerketasten): ohne echten Hauptregler wirkt er auf die
  Kanalregler "identified by the device's preferred multi-channel layout (or preferred stereo pair
  if the device is stereo only)" und haelt die Balance zwischen ihnen. Welche Kanaele das sind,
  haengt also vom Geraet ab und ist fuer die App nicht verlaesslich vorhersagbar.
- Folgerung: Bei Kanalreglern ist nur fuer Kanal 1 belegt, dass seine Hardware genau `vol`
  anwendet (`vol` ist sein gelesener Wert). Kanal 2 folgt, wenn er einen einstellbaren Regler hat
  (die App spiegelt ihre Schreibzugriffe dorthin, das System haelt die Balance). Fuer Kanal 3 und
  hoeher ist nichts belegt: je nach Layout und je nachdem, wer die Lautstaerke gesetzt hat, steht
  ihre Hardware auf `vol`, auf einem alten Wert oder auf 1.0.

## 2. Brainstorm: Faelle und Risiken

| Fall | Heute (Build 12) | Ziel |
|---|---|---|
| Hauptregler (Element 0), Paar 1/2 und 3/4+ | alle 1.0 | unveraendert alle 1.0 |
| Nur Kanalregler, Paar 1/2 (Kanal 2 einstellbar) | 1.0 | 1.0 (kein Doppeln) |
| Nur Kanalregler, Paar 3/4+ | 1.0, eventuell ungedaempft (W2) | `vol` in Software |
| Nur Kanalregler, Kanal 2 ohne einstellbaren Regler | 1.0 | `vol` (Kanal 1 dann vol², leise Richtung) |
| Slot mischt geregelte und ungeregelte Kanaele (ungerader Offset, z. B. Kanal 2/3) | 1.0 | `vol` (geregelter Kanal leise, nie laut) |
| Mono-Geraet (1 Kanal), Kanalregler auf Kanal 1 | 1.0 | 1.0 (nur Kanal 1 wird beschrieben) |
| Kanalzahl nicht lesbar | 1.0 | beide Kanaele des Slots gefordert (vorsichtig) |
| Geraet ohne Hardware-Lautstaerke (Software-Modus) | alle `vol` | unveraendert |
| Nicht-Standard-Ausgaben | `vol` | unveraendert |
| Tracker-Geraet passt nicht zum gelesenen Standardgeraet (Wechsel zur Laufzeit, Wettlauf) | Bool des Trackers, ungeprueft | `vol` fuer alle Slots (vorsichtig) |
| Kein Tracker (nil) | `?? true`, `vol` ist 1.0 | unveraendert (Faktor irrelevant, `vol` 1.0) |
| Core-Audio-Abfragefehler bei Element 2 oder Kanalzahl | nicht abgefragt | gilt als "nicht geregelt" bzw. vorsichtig |
| Stummschaltung ueber Element 0 | `vol` 0, alle Slots still | unveraendert |
| Stummschaltung nur pro Kanal (kein Element-0-Mute) | nicht gesehen, Paar 3/4+ hoerbar | Mute von Element 1 lesen und verfolgen, `vol` 0, alle Paare still |
| Stummschaltung ohne Mute-Regler (macOS schreibt Skalar 0) | `vol` 0 ueber den Mute-Zweig | unveraendert |

Risiken:
- R1 Zu leise statt zu laut: Bei Kanalreglern, deren Layout die Kanaele 3/4 mitregelt (Tasten),
  bekommt Paar 3/4 `vol` zusaetzlich zur Hardware, also vol². Bewusst akzeptiert (Vorgabe: zu leise
  ist akzeptabel, zu laut nicht).
- R2 Bevorzugtes Stereopaar nicht 1/2: dann bewegen die Tasten Kanal 1 eventuell nicht, `vol`
  bleibt stehen. Das ist ein "Tasten wirken nicht"-Fall, keine laute Fehlerrichtung, und besteht
  schon heute. Nicht Teil dieses Fixes, festgehalten.
- R3 Mute auf nur einem Kanal (Kanal 1) stummt nach dem Fix alle Paare. Strenger als vorher,
  leise Richtung.
- R4 Echtzeitpfad: keine Aenderung im IOProc. Die neue Entscheidung faellt beim Aufbau
  (`buildAndStartAggregate`, MainActor) und landet wie bisher im Wert-Array `slotAppliesVol`.
- R5 Wirkung am Geraet nicht pruefbar: Am Entwickler-Mac hat kein Geraet nur Kanalregler
  (Abschnitt 4). Der neue Zweig ist dort durch Unit-Tests belegt, nicht am Ohr.

## 3. Plan (Umsetzung strikt danach)

1. `VolumeTracker.swift`
   - Neuer Typ `DefaultVolumeControl` (Sendable, Equatable): `.software`, `.main`,
     `.channels(Set<Int>)` mit den nachweislich hardwaregeregelten Kanaelen (1-basiert).
   - Reine Funktion `resolveVolumeControl(hasMainVolume:hasChannel1Volume:channel2Settable:)`.
     Element 0 schlaegt alles, sonst Kanal 1 (plus Kanal 2 nur wenn einstellbar), sonst Software.
   - In `updateDevice` den Zustand einmal pro Geraetewechsel ermitteln (Queue des Trackers, nie im
     IOProc), zusammen mit der Geraete-ID speichern.
   - Neue Abfrage `defaultVolumeControlSnapshot` (Geraete-ID plus Zustand), wie die bestehende
     `defaultDeviceHasHardwareVolume` per `queue.sync`.
   - Mute: reine Funktion `resolveMuteElement(hasMainMute:hasChannel1Mute:)`. Element 0, sonst
     Element 1, sonst keines. Lesen und Listener nutzen dieses Element; Entfernen des Listeners mit
     demselben Element.
2. `FanOutEngine.swift`
   - Neue reine Funktion `computeSlotAppliesVol(outputs:defaultOutputUID:defaultVolumeControl:defaultChannelCount:)`.
     Faktor 1.0 nur, wenn alle tatsaechlich beschriebenen Kanaele des Slots (Offset+1, Offset+2,
     begrenzt auf die Kanalzahl) in der Menge der geregelten Kanaele liegen. Leere Kanalmenge oder
     negativer Offset: `vol`.
   - Die alte Signatur mit `defaultHasHardwareVolume: Bool` bleibt als Huelle (true = `.main`,
     false = `.software`), damit die bestehenden Tests unveraendert das Hauptregler-Verhalten
     pruefen.
   - Aufrufstelle: Snapshot holen; passt die Geraete-ID nicht zu `deviceIDForUID(defaultOutputUID)`,
     wird `.channels([])` verwendet (alle Default-Slots `vol`). Kanalzahl ueber das vorhandene
     `outputChannelCount(for:)`. Ohne Tracker bleibt es bei `.main` (bisheriges `?? true`).
   - Kommentar an `computeSlotAppliesVol` korrigieren: geraeteweit nur mit Element 0 belegt.
3. Tests (XCTest, neue Datei `VolumeControlChannelsTests.swift`): alle Faelle der Tabelle in
   Abschnitt 2, soweit rein pruefbar, dazu die Verdrahtung ueber `slotTargetSV` (Paar 3/4 bekommt
   bei Kanalreglern 0.2 bei vol 0.2, Mute stummt alle Paare).
4. Doku: `v4/ARCHITECTURE.md`, `10` (W2), `11` (neue Hoerprobe-Punkte), `13`, `14`, CHANGELOG,
   RELEASE_NOTES, Store-Texte. Build 12 auf 13.
5. Pruefung: `swift test`, `xcodebuild test`, Archiv, Preflight, Archivpruefung, Test-App.

Nicht Teil: die App schreibt weiterhin nur Kanal 1/2 (kein Eingriff in Geraeteeinstellungen),
keine Lautstaerke-Abfragen im IOProc, keine Aenderung an Rampe, Freeze (CASE-007) oder Mute-Zweig
in `effectiveVolume`.

## 4. Lesende Geraeteabfrage am Entwickler-Mac (07.12.2026)

Kleines Skript im Scratchpad, nur `AudioObjectHasProperty`, `IsPropertySettable` und
`GetPropertyData`, nichts gesetzt. Ergebnis:

| Geraet | Kanaele | Lautstaerke-Elemente | Mute-Elemente | Zweig nach dem Fix |
|---|---|---|---|---|
| Komplete Audio 6 MK2 | 6 | keine | keine | Software-Modus (unveraendert) |
| NI Audio 4 DJ | 4 | Element 0 | Element 0 | Hauptregler (unveraendert) |
| MacBook-Pro-Lautsprecher | 2 | Element 0 | Element 0 | Hauptregler (unveraendert) |
| Externe Kopfhoerer | 2 | Element 0 | Element 0 | Hauptregler (unveraendert) |
| BenQ-Monitor | 2 | keine | keine | Software-Modus (unveraendert) |

Folgen:
- Auf der Komplete Audio 6 aendert der Fix nichts. Sie hat gar keinen Hardware-Regler, die App
  laeuft dort im Software-Modus, alle Paare bekommen `vol`, vor und nach dem Fix.
- Daraus folgt auch: Die Hoerprobe vom 07.12.2026 (zwei Paare derselben Soundkarte) hat den
  CASE-004-B-Zweig (Faktor 1.0 fuer weitere Paare) nicht beruehrt, falls die Komplete Audio 6
  die Soundkarte war. Sie belegt das Software-Verhalten, nicht den Fix fuer Geraete mit
  Hauptregler.
- Ein Geraet mit Hauptregler und mehreren Paaren ist die NI Audio 4 DJ (Kanaele 1/2 und 3/4).
  Mit ihr als Standardgeraet laesst sich der CASE-004-B-Zweig am Entwickler-Mac pruefen.
- Ein Geraet nur mit Kanalreglern ist nicht angeschlossen. Der neue W2-Zweig ist nur durch
  Unit-Tests belegt.

## 5. Ergebnis

Umgesetzt nach diesem Plan in `4b8d7e2` (Code und Tests), Build 13 in `a8dff91`, Texte in
`29130cb`. Pruefung, Archiv und Test-App: `14-release-vorbereitung.md`, Abschnitt 9. Abweichung
vom Plan: keine. Ergaenzt wurde nur `xcodegen generate`, damit die neue Testdatei auch im
Xcode-Testlauf enthalten ist.

Stand 07.12.2026, abends: Hoerprobe mit Build 13 (`11`, E5 bis E11) nicht durchgefuehrt. Risiko R1
(vol²) ist nicht nur "etwas leiser": die App daempft linear mit `vol`, ein zusaetzlich in
Hardware gedaempftes Paar liegt um 20·log10(vol) tiefer, ca. 10 dB bei 30 % und ca. 20 dB bei
10 %. Weitere Restrisiken aus dem Audit (R-A bis R-F): `16-uebergabe-naechste-session.md` und
`10-offene-punkte.md`, Abschnitt 2.
