# v4.1.1: Texte fuer App Store Connect (Fassung "Weg A")

> **Notiz 12.12.2026: eingereichte und veroeffentlichte Fassung.** Die Texte in den Abschnitten 1 bis 3
> sind die Fassung nach den Commits `a36d29b` bis `5bd20dc` und wurden so eingereicht (Angabe des
> Entwicklers). Version 4.1.1 (Build 13) ist veroeffentlicht 12.12.2026. Die Texte unten bleiben
> unveraendert; die Lagebeschreibung "nicht angelegt und nicht eingereicht" ist damit ueberholt.
> Chronik: [`18-release-protokoll.md`](18-release-protokoll.md).

Stand: 2026-12-11. Fassung fuer Version 4.1.1 mit dem unveraenderten **Build 13**, vom Entwickler vor
dem Eintragen zu lesen. Nur belegte Aussagen, keine Namen, keine Superlative, kein Versprechen eines
Fixes oder eines Datums. Die Fassung vom 09.12.2026 ist ueberholt und darf nicht eingetragen werden.

Lage am 11.12.2026:

- **Entscheidung des Entwicklers (11.12.2026): Weg A.** Version 4.1.1 wird mit dem unveraenderten
  Build 13 zur App Review eingereicht, im Wesentlichen wegen der behobenen Bedienoberflaeche (Tahoe).
  Die Pegelprobleme aus der zweiten Rueckmeldung des Audio-Melders (CASE-004-B) sind in Build 13
  **nicht** behoben. Der Fix fuer die Luecke beim Neuaufbau und die Untersuchung der Pegelabsenkung
  sind als 4.1.2 vorgesehen (`docs/v4.1.2/README.md`), ohne Zusage.
- Grundlage: `17-analyse-feedback-2-und-plan.md`, Abschnitte 1, 3, 4 und 9 (Release-Variante R2).
- Hoerprobe Build 13 (08.12.2026): E6, E7, E8 ok, Aussage des Entwicklers, nicht gemessen, nur am
  NI Audio 4 DJ (Geraet mit Hauptregler). E5, E9, E10 nicht belegt (`11-geraetetest-checkliste.md`,
  Teil E-neu).
- Build 13 ist am 08.12.2026 um 20:19 zu App Store Connect hochgeladen. Rueckmeldung des Audio-Melders
  zu Build 13 vom 11.12.2026: Absenkung und kurzer Ruecksprung auf den Originalpegel unveraendert.
- Die Version 4.1.1 fuer App Review ist **nicht angelegt und nicht eingereicht**. Einreichung nur auf
  ausdrueckliche Anweisung des Entwicklers, Release manuell.

Quellen: `17-analyse-feedback-2-und-plan.md`, `CHANGELOG.md` und `RELEASE_NOTES.md` (Abschnitt 4.1.1),
`11` (Teil E-neu), Code mit Zeilen in der Belegtabelle (Abschnitt 6), Stand HEAD `5be071a`.

## 0. Aenderungen gegenueber der Fassung vom 09.12.2026 (Weg A)

| Stelle | Vorher | Jetzt | Grund |
|---|---|---|---|
| What's New, Aufmacher | "fixes a volume problem with multi-channel interfaces and a layout problem on macOS Tahoe" | Tahoe-Layout zuerst, Lautstaerke als Aenderung, nicht als behobenes Problem | Die gemeldeten Pegelprobleme sind in Build 13 nicht behoben (`17`, Abschnitt 1, Punkte 1 und 7) |
| What's New, Satz zum kurzen lauteren Moment | "This also removes a cause we found for a short burst of louder sound ..." | gestrichen, stattdessen Known issue | Am Code widerlegt: Ursache ist die Luecke beim Neuaufbau mit `.mutedWhenTapped` (`17`, Abschnitte 2.3, 3.7 D3) |
| What's New, Absatz Kanalregler | "When in doubt, the app now plays such a pair quieter rather than too loud." | gestrichen | Fuer den Aufbau des Absatzes nicht noetig; Vorsichtsregel bleibt in CHANGELOG und RELEASE_NOTES |
| What's New, neuer Absatz | fehlte | "Known issues, not fixed in this update" mit Pegelabsenkung und kurzem Originalsignal | Ehrliche Angabe nach Weg A |
| Review-Notiz | Lautstaerke als Punkt 1 | UI zuerst, Lautstaerke mit Geltungsbereich, Known issue in zwei Saetzen | wie oben |
| What to Test | "This build should fix the volume of a second channel pair ..." | Fokus Tahoe-Layout, Lautstaerke nur fuer Interfaces mit Hauptregler, Hinweis auf die zwei bekannten Punkte | Build 13 behebt den Fall des Audio-Melders nicht |
| Klickfolge, Pruefliste | Entscheidung "jetzt oder nach Rueckmeldung" offen | Weg A beschlossen, Einreichung nur auf Anweisung | Entscheidung vom 11.12.2026 |
| Known issue 1 (WN, RN, WtT), Nachtrag Audit 11.12.2026 | "on some interfaces without a hardware volume control" | "on some multi-channel interfaces" | Reglerart beim Geraet des Melders nie geprueft (`17`, Abschnitt 2.2); H-A trifft jedes Mehrkanal-Standardgeraet, auch mit Hauptregler (`17`, Abschnitt 3.3); H-C haengt nicht vom Regler ab |
| WN, WtT, Nachtrag Audit 11.12.2026 | "centred", "a second routed pair of it" | "centered" (US-Schreibweise), "a second routed pair on that interface" | Einheitliche Schreibweise, eindeutiger Bezug. Ob die Store-Seite en-US oder en-GB fuehrt, entscheidet der Entwickler |

Gegenueber 4.1 (`docs/v4.1/06-appstore-texts.md`) aendern sich nur "What's New", die Review-Notiz und
"What to Test". Promotional Text, Description, Keywords und Screenshots bleiben (Abschnitt 5).

## 1. "What's New" (Versionshinweise, max. 4000 Zeichen)

Absaetze sind absichtlich einzeilig. So einfuegen, zwischen den Absaetzen nur eine Leerzeile.

---

This update fixes the panel layout on macOS Tahoe and changes how the volume is applied on some multi-channel interfaces.

On macOS Tahoe the panel content is now centered. It no longer sits closer to the left edge, the waveform reaches both edges, and the title in the header stays readable.

The device cards now show "Latency" and "Buffer" in English.

Volume: if your sound output is an interface with a main hardware volume control, a second routed pair on that interface (for example outputs 5&6) is no longer turned down twice. Every pair now follows the interface's volume control once. On interfaces that only have a volume control per channel, pairs above 1&2 keep following the system volume in software, and a mute on channel 1 now silences every pair.

Known issues, not fixed in this update: on some multi-channel interfaces, the routed sound can be clearly quieter than the original signal. When you add or remove an output pair or device during playback, the original signal can be heard at its normal level for about a second. We are looking into both.

Note: "Launch at Login" is reset by this update, as with every update. The consent is tied to the exact build it was granted for. If you had it turned on, open the app and check "Launch at Login" in the footer to re-enable it.

---

Laenge: 1297 Zeichen einschliesslich Leerzeilen (gezaehlt am 11.12.2026 nach den Audit-Korrekturen, Python `len` des Blocks zwischen den Trennlinien), weit unter 4000. Belege je Satz: Abschnitt 6.

## 2. Review-Notiz (App Review Information, Notes; nicht oeffentlich)

Absaetze absichtlich einzeilig, wie Abschnitt 1.

---

This is a bug fix update. No new features, no new permissions, no change to the entitlements.

1. Layout on macOS Tahoe: the footer requested more width than the 320 pt panel, which shifted the panel content to the left. The panel width is fixed and the footer switches to a tighter row or two rows when space runs out. Test coverage in PanelLayoutTests.swift.

2. Two German labels on the device cards were translated to English ("Latency" and "Buffer").

3. Volume, limited to two cases: on a multi-channel interface with a main volume control that is the system output, a second routed channel pair received the system volume twice; every pair of such a device now follows the device's hardware volume once. On devices with volume controls per channel only, pairs above channels 1 and 2 keep getting the system volume in software, and a mute on channel 1 now silences every pair. Test coverage in VolumeScalingTests.swift and VolumeControlChannelsTests.swift.

Known issue, not changed in this build: on some multi-channel interfaces the routed level can be clearly lower than the original signal; the cause is not yet known. When an output is added or removed during playback, the original signal can be audible for about a second; both points are under investigation.

To test routing you need to allow audio recording when macOS asks. The app uses the Process Tap API to read system audio. Nothing is recorded or stored; the audio is passed straight to the selected output devices.

Steps to test:
1. Open the app from the menu bar icon.
2. Allow audio recording when prompted.
3. Select one or more output devices.
4. Play any audio. It should come out of all selected devices.

Note on "Launch at Login": this update resets that setting. The consent is tied to the exact build number it was granted for, so that an app update can never silently keep launching the app. This is the same mechanism reviewed and accepted in builds 10 and 11. Working as intended under Guideline 2.4.5(iii).

Contact: dev@mauriciomorkun.com

---

Belege: Abschnitt 6. Launch at Login: Mechanismus seit Build 7 (Commit `b0d42fc`), in 4.0.1 (Build 10)
und 4.1 (Build 11) freigegeben.

## 3. "What to Test" (TestFlight, Build 13)

In App Store Connect unter TestFlight, Build 13, Feld "What to Test" (Test-Informationen). Gilt nur fuer
Tester, nicht fuer den Store. Build 13 liegt bereits in der Beta-Pruefung. **Ist dort schon der alte
Text ("This build should fix the volume of a second channel pair ...") eingetragen, kann das Feld
nachtraeglich bearbeitet werden; den alten Text durch diesen ersetzen.**

---

Build 13 mainly fixes the panel layout on macOS Tahoe. Please check that the panel content is centered, the waveform reaches both edges and the title in the header is readable.

Volume, only if your sound output is an interface with a main hardware volume control (Audio MIDI Setup shows a main volume slider for its output): route two of its pairs (for example 1&2 and 3&4) and compare them at about 20 %, 50 % and 100 % system volume, with the volume keys and with the mute key.

Two known issues are not fixed in this build: on some multi-channel interfaces the routed sound can be clearly quieter than the original signal, and when you add or remove an output pair or device during playback the original signal can be heard at its normal level for about a second. Any further observations on these two points are welcome.

Please start at a low volume and keep your amplifier or headphones at a safe level. If something is off, use the bug report button in the app and mention your interface model.

---

Belege: Pruefschritte aus `10-offene-punkte.md`, Abschnitt 2, "Testplan"; Bug-Report-Knopf seit 4.0.1;
Audio-MIDI-Setup als Weg zum Erkennen des Hauptreglers wie in `10`, Abschnitt 2, Checkliste.

## 4. Klickfolge in App Store Connect (Version 4.1.1 anlegen, Einreichung nur auf Anweisung)

Vom Entwickler auszufuehren. Beschriftungen nach dem Stand der 4.1-Einreichung, koennen leicht
abweichen. Nichts einreichen, bevor der Entwickler es ausdruecklich anweist.

1. App Store Connect, "Apps", AudioRouterNow.
2. Reiter "Distribution". Links unter "macOS App" das Plus-Zeichen neben der Plattform (bzw.
   "Version oder Plattform hinzufuegen"), Versionsnummer **4.1.1** eingeben, anlegen.
3. Seite der Version 4.1.1 oeffnen:
   - "What's New in This Version": Text aus Abschnitt 1. Absaetze sind absichtlich einzeilig, so
     einfuegen, nur Leerzeilen zwischen Absaetzen.
   - Gibt es neben Englisch weitere Sprachen (Lokalisierungen) der Store-Seite, braucht jede ihr
     eigenes "What's New".
   - Promotional Text, Description, Keywords, Screenshots, Support- und Marketing-URL: nicht
     aendern (werden aus 4.1 uebernommen, kurz pruefen, dass sie dastehen).
4. Abschnitt "Build": "Add Build" bzw. Plus, **Build 13** waehlen. Steht dort auch ein Build 12:
   nicht waehlen. Erscheint eine Frage zur Verschluesselung (Export Compliance): Info.plist hat
   `ITSAppUsesNonExemptEncryption = false`, also "keine nicht-ausgenommene Verschluesselung" waehlen.
5. "App Review Information": Notes mit dem Text aus Abschnitt 2 ersetzen, Kontaktdaten pruefen,
   "Sign-in required" aus (die App hat kein Konto).
6. "Version Release": **"Manually release this version"**. Phased Release (stufenweise Verteilung
   der automatischen Updates) bewusst entscheiden, an oder aus; Beschriftung im Portal ungeprueft.
7. Oben rechts "Save". Damit ist nichts eingereicht.
8. Erst auf ausdrueckliche Anweisung und nach den Pruefpunkten unten: "Add for Review", dann in der
   Review-Uebersicht "Submit to App Review" bzw. "Submit for Review".

Vor dem Einreichen (Schritt 8) pruefen:

- [ ] Ausdrueckliche Anweisung des Entwicklers zur Einreichung liegt vor (Weg A ist beschlossen, die
      Einreichung selbst nicht).
- [ ] Ausgewaehlt ist Build **13**, Versionsnummer **4.1.1**.
- [ ] Release-Modus "Manually release this version".
- [ ] Texte aus Abschnitt 1 und 2 dieser Fassung (11.12.2026) eingetragen, nicht die vom 09.12.2026;
      ohne langen Gedankenstrich und ohne Doppelbindestrich als Ersatz.
- [ ] Altersfreigabe-Bereich **nicht oeffnen** (Pflicht erst ab 15.01.2027, `.claude/CLAUDE.md`).
      Verlangt App Store Connect die Altersfreigabe als Bedingung fuer die Einreichung, dort
      anhalten und neu entscheiden.
- [ ] Export-Compliance: sollte entfallen (`ITSAppUsesNonExemptEncryption = false` in
      `v4/AudioRouterNow4/Info.plist`). Fragt das Portal trotzdem: "keine nicht-ausgenommene
      Verschluesselung" waehlen (Schritt 4).
- [ ] Phased Release bewusst entschieden (Schritt 6).
- [ ] "What to Test" fuer Build 13 in TestFlight auf den Text aus Abschnitt 3 gebracht.
- [ ] Moeglichst vorher in TestFlight (Build 13): Trinkgelder erscheinen mit Preis (`16`, Schritt 5).
- [ ] Offene Layout-Punkte bewertet (B4 Bildlaufleisten "Immer", B6 groessere Schrift, B3 lange
      Liste, `16`, Schritt 2) und Anmeldeobjekte geprueft (`16`, Schritt 3).

## 5. Weitere Felder

- Promotional Text, Description, Keywords, Screenshots: fuer 4.1.1 keine Aenderung noetig. Die
  Screenshots zeigen die 4.1-Oberflaeche, die sich durch 4.1.1 nur in der Zentrierung und den
  zwei Kartenbeschriftungen unterscheidet (Annahme: kein Grund fuer neue Bilder; Entscheidung
  beim Entwickler). ASO-Aenderungen (Subtitle, Keywords) gehoeren nicht in dieses Update.
- Release: "Manually release this version".
- Export-Compliance: siehe Pruefliste in Abschnitt 4.
- Kontaktadresse in der Review-Notiz wie in `docs/v4.1/06-appstore-texts.md`, Abschnitt 2.

## 6. Belegtabelle (jede Aussage der Texte)

Zeilen am Stand `5be071a`. Status: **belegt** (Code oder Test), **gehoert** (Hoerversuch am
Entwicklergeraet, nicht gemessen), **gemeldet** (Rueckmeldung des Audio-Melders, nicht gemessen),
**Annahme**.

| Aussage (Text) | Beleg | Status |
|---|---|---|
| Panel-Inhalt auf Tahoe zentriert, nicht mehr links (WN, RN 1, WtT) | `PanelLayout.swift:26` (Breite 320), `:54` (`PanelColumn`), `:196` (`ViewThatFits`); `PanelLayoutTests.swift`; Messung 28/28 px gegen 9/47 px in 4.1 (`evidence/geraet-2026-12-07-messung.txt`) | belegt (Standardschrift, macOS 26.7.3); engere und zweireihige Fussleiste nur Unit-Tests |
| Wellenform bis an beide Raender, Titel lesbar (WN, WtT) | CHANGELOG 4.1.1 (Messung Wellenform volle Breite, feste helle Titelfarbe); `WaveformGeometryTests` | belegt |
| "Latency" und "Buffer" (WN, RN 2) | `DeviceCardView.swift:258`, `:260` | belegt |
| Hauptregler: zweites Paar nicht mehr doppelt abgesenkt, jedes Paar folgt dem Regler einmal (WN, RN 3, WtT) | `FanOutEngine.swift:1462-1467` (Fall `.main` ergibt Faktor 1.0 fuer jedes Paar des Standardgeraets); `VolumeScalingTests.swift:55`, `:72`, `:255`, `:339`; `VolumeControlChannelsTests.swift:67`; Hoerprobe E6 bis E8 am NI Audio 4 DJ (`11`, Teil E-neu) | belegt (Code, Tests), gehoert an einem Geraet; dass der Hauptregler alle Kanaele regelt, ist Annahme R-A (`16`) |
| Nur Kanalregler: Paare ueber 1&2 weiter mit Systemlautstaerke in Software (WN, RN 3) | `FanOutEngine.swift:1468-1473`; `VolumeTracker.swift:381-388`; `VolumeControlChannelsTests.swift:85`; in 4.1 ebenso (`13` Fassung 09.12., Tag `v4.1`), daher "keep" | belegt (Code, Tests); kein solches Geraet getestet |
| Mute auf Kanal 1 schaltet alle Paare stumm (WN, RN 3) | `VolumeTracker.swift:394-401` (Mute auf Kanal 1, wenn Element 0 fehlt); `FanOutEngine.swift:1527-1529` (`vol <= 0` schlaegt jede Zuordnung); `VolumeControlChannelsTests.swift:58`, `:150` | belegt (Code, Tests); Test schwach (R-E, R-F in `16`), kein solches Geraet getestet |
| Kein Versprechen gleicher Pegel | bewusst weggelassen: gleiche Lautstaerke zweier Paare ist nicht gemessen | entfaellt |
| Known issue 1: bei manchen Mehrkanal-Interfaces deutlich leiser als das Original (WN, RN, WtT); bewusst ohne Eingrenzung auf eine Reglerart, denn die Reglerart beim Geraet des Melders ist nie geprueft (`17`, Abschnitt 2.2), H-A traefe jedes Mehrkanal-Standardgeraet auch mit Hauptregler (`17`, Abschnitt 3.3), H-C haengt nicht vom Regler ab | Rueckmeldung des Audio-Melders zu Build 13 (11.12.2026), Schaetzung ca. 10 dB ungemessen; im Software-Modus hat Build 13 am Pegel nichts geaendert (`FanOutEngine.swift:1465-1466`, `17`, Abschnitt 1, Punkt 1); Ursache offen (H-A bis H-F, `17`, Abschnitt 4.2) | gemeldet; Zahl bewusst nicht genannt |
| Known issue 2: beim Hinzufuegen oder Entfernen etwa eine Sekunde Originalsignal (WN, RN, WtT) | `FanOutEngine.swift:376` (`.mutedWhenTapped`), `:317-318` (Abbau, 200 ms Wartezeit), `CATapDescription.h:26-28` (ungelesener Tap geht an die Hardware); Dauer laut Code-Kommentar `FanOutEngine.swift:308` ("~0.5-1 s") und Meldung; voller Neustart ebenso (D2, `17`, Abschnitt 3.7) | Mechanismus belegt (Code, SDK-Header), Dauer gemeldet und im Kommentar genannt, nicht gemessen; hoerbar lauter nur, wenn der App-Pfad leiser ist als das Original |
| "We are looking into both" / "under investigation" | Plan `17`, Abschnitte 5 und 6; `docs/v4.1.2/README.md` | belegt als Plan; kein Datum, keine Zusage |
| Aufnahmeberechtigung, Process Tap (RN) | `FanOutEngine.swift:364-386` (Tap-Erzeugung) | belegt |
| Launch-at-Login-Reset je Build (WN, RN) | `EngineController.swift:135` (`hasValidLaunchAtLoginConsent`); Build 13 laut `v4/Configs/AudioRouterNow4.xcconfig:7` | belegt; in Build 10 und 11 akzeptiert (`docs/v4.1/09-final-report.md`, Abschnitt 12.5) |
| Export-Compliance "keine nicht-ausgenommene Verschluesselung" | `v4/AudioRouterNow4/Info.plist:35-36` | belegt |

Abkuerzungen: WN = What's New, RN = Review-Notiz (Punkt), WtT = What to Test.
