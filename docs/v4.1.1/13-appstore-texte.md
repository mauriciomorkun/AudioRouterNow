# v4.1.1: Texte fuer App Store Connect (endgueltige Fassung)

Stand: 2026-12-09. Endgueltige Fassung fuer Version 4.1.1 (Build 13), vom Entwickler vor dem
Eintragen zu lesen. Nur belegte Aussagen, keine Namen, keine Superlative.

Lage am 09.12.2026:

- Hoerprobe Build 13 erledigt (08.12.2026): E6, E7, E8 ok, Aussage des Entwicklers, nicht
  gemessen, nur am NI Audio 4 DJ (Geraet mit Hauptregler). E5, E9, E10 nicht belegt
  (`11-geraetetest-checkliste.md`, Teil E).
- Build 13 ist am 08.12.2026 um 20:19 zu App Store Connect hochgeladen, die TestFlight-Beta-Pruefung
  laeuft (externe Gruppe, "Waiting for Review"). Die App-Review-Einreichung ist offen.
- Die Version 4.1.1 fuer die App-Store-Pruefung (App Review) ist **noch nicht angelegt und nicht
  eingereicht**. Beta-Pruefung und App Review sind getrennte Vorgaenge. Ob sofort oder erst nach
  der Rueckmeldung des Audio-Melders eingereicht wird, entscheidet der Entwickler (bisherige
  Empfehlung: nach der Rueckmeldung, Release manuell).

Quellen: `CHANGELOG.md` und `RELEASE_NOTES.md` (Abschnitt 4.1.1), `10-offene-punkte.md`
(Abschnitte 1a und 2), `11` (Teil E), `15`, `16` (Restrisiken R-A bis R-F), Code
`v4/AudioRouterKit/Sources/AudioRouterKit/FanOutEngine.swift` (`computeSlotAppliesVol`,
`effectiveVolume`, Aufrufstelle von `defaultVolumeControlSnapshot`) und `VolumeTracker.swift`
(`resolveVolumeControl`, `resolveMuteElement`, `readEffectiveVolume`), verglichen mit Tag `v4.1`.

## 0. Aenderungen gegenueber der Fassung vom 07.12.2026 (Audit)

| Stelle | Vorher | Jetzt | Beleg |
|---|---|---|---|
| What's New, Absatz 2, erster Satz | "Two channel pairs on one interface play at the same level again." | gestrichen | Gleicher Pegel ist nicht gemessen, nur an einem Geraet gehoert (E6). Bei Geraeten mit Kanalreglern kann ein hoeheres Paar laut CHANGELOG ("Known limits") bis ca. 20 dB leiser sein |
| What's New, Absatz 2 | "with its own volume control" | "with a main volume control", Mechanismus statt Wirkung | Der CASE-004-B-Fix greift nur im Fall `.main` (`computeSlotAppliesVol`) |
| What's New, Spike-Satz | "The cause ... has been addressed as well." | "This also removes a cause we found for ..." | CHANGELOG: "removes the cause found ... (covered by unit tests; not confirmed on a device)"; E9 nicht belegt |
| What's New, Absatz 3 | "pairs above 1&2 now follow the system volume" | ersetzt durch Mute- und Vorsichts-Satz | Irrefuehrend gegen die Store-Version 4.1: dort bekamen hoehere Paare schon `vol` in Software (Tag `v4.1`: Faktor 1.0 nur fuer `uid == default && channelOffset == 0`). Neu gegenueber 4.1 ist das Lesen des Mute auf Kanal 1 (`resolveMuteElement`) und die Daempfung in unklaren Faellen |
| What's New, Absatz 3 | Vorsichts-Satz ohne Geltungsbereich | auf Geraete mit Kanalreglern begrenzt | Beim Hauptregler beruht Faktor 1.0 auf der Annahme R-A und wird nicht vorsichtig entschieden (R-B), dort waere "in doubt ... down" nicht belegt |
| What's New, Tahoe-Absatz | "centred again" | "centred" | Auf Tahoe war das Panel in 4.1 verschoben, ein frueherer zentrierter Zustand auf Tahoe ist nicht belegt |
| Review-Notiz, Punkt 1 | ohne Mute | Mute auf Kanal 1 ergaenzt | `readEffectiveVolume`, `effectiveVolume` |
| Alle drei Textbloecke (Audit 09.12., M1) | harte Zeilenumbrueche nach etwa 80 Zeichen | jeder Absatz eine Zeile | Store-Felder uebernehmen Zeilenumbrueche wortgetreu |
| What to Test (M2) | ohne Vorsichtshinweis | Hinweis auf niedrige Lautstaerke und sicheren Pegel ergaenzt | Fehler im Lautstaerkepfad kann laut ausfallen; Tester hoeren mit eigenem Verstaerker oder Kopfhoerer |
| What's New, Absatz 3 (N1) | "muting now silences every pair. In unclear cases the app turns a pair down rather than up." | Mute auf die Paare oberhalb 1&2 bezogen, Vorsicht als "quieter rather than too loud" | Paar 1&2 wurde schon in 4.1 ueber Element 0 bzw. die Hardware stummgeschaltet; neu ist der Mute auf Kanal 1 fuer die hoeheren Paare |
| Review-Notiz, Punkt 1 (N2) | "when two channel pairs ... With a main volume control, every pair of the system output device" | Geltungsbereich (Hauptregler, Systemausgabe) im ersten Satz | Der doppelte Faktor betraf nur den Fall `.main` |

Gegenueber 4.1 (`docs/v4.1/06-appstore-texts.md`) aendert sich nur "What's New", die Review-Notiz
und "What to Test". Promotional Text, Description, Keywords und Screenshots bleiben (Abschnitt 5).

## 1. "What's New" (Versionshinweise, max. 4000 Zeichen)

Absaetze sind absichtlich einzeilig. So einfuegen, zwischen den Absaetzen nur eine Leerzeile.

---

This update fixes a volume problem with multi-channel interfaces and a layout problem on macOS Tahoe.

When you route to two pairs of the same interface (for example outputs 1&2 and 5&6) and that interface is your sound output with a main volume control, the second pair was turned down twice and could sound much quieter. It now follows the interface's volume control once, like the first pair. This also removes a cause we found for a short burst of louder sound when adding or removing such a pair.

On interfaces that only have a volume control per channel, a mute on the interface now also silences the pairs above 1&2. When in doubt, the app now plays such a pair quieter rather than too loud.

The panel content is centred on macOS Tahoe. It no longer sits closer to the left edge, the waveform reaches both edges, and the header title stays readable.

The device cards now show "Latency" and "Buffer" in English.

Note: "Launch at Login" is reset by this update, as with every update. The consent is tied to the exact build it was granted for. If you had it turned on, open the app and check "Launch at Login" in the footer to re-enable it.

---

Laenge: rund 1100 Zeichen, weit unter 4000.

Belege je Satz:

| Satz | Beleg | Einordnung |
|---|---|---|
| "fixes a volume problem ... and a layout problem on macOS Tahoe" | CHANGELOG, Fixed | belegt |
| "second pair was turned down twice and could sound much quieter" | CHANGELOG ("up to about 20 dB quieter at low system volume"), Tag `v4.1`: hoeheres Paar des Standardgeraets bekam `vol` zusaetzlich zum Hauptregler | belegt (Code, Rechnung) |
| "It now follows the interface's volume control once, like the first pair." | `computeSlotAppliesVol`, Fall `.main`: alle Paare des Standardgeraets Faktor 1.0; Unit-Tests; E6 bis E8 am NI Audio 4 DJ gehoert | Code belegt; Wirkung auf alle Kanaele beruht auf R-A, an einem Geraet gehoert, nicht gemessen |
| "removes a cause we found for a short burst of louder sound" | CHANGELOG ("removes the cause found ... not confirmed on a device") | abgeschwaecht: "a cause we found", keine Zusage zur Wirkung |
| "a mute on the interface now also silences the pairs above 1&2" (Kanalregler) | `resolveMuteElement` liest Mute auf Kanal 1, wenn Element 0 fehlt; Kanal-Mute wird als `vol = 0` codiert, `effectiveVolume` gibt dann fuer jedes Paar 0. In 4.1 wurde Mute nur auf Element 0 gelesen | Code belegt; Testabdeckung schwach (R-E, R-F); kein solches Geraet getestet |
| "When in doubt, the app now plays such a pair quieter rather than too loud" (Kanalregler) | `computeSlotAppliesVol`, Fall `.channels`: unbekannte oder ungeregelte Kanaele ergeben `vol`; Geraete-ID passt nicht: `.channels([])`, also `vol` fuer alle Paare | Code belegt, Unit-Tests |
| Tahoe-Absatz | CHANGELOG: 28/28 px gemessen auf macOS 26.7.3 (4.1: 9/47 px), Wellenform volle Breite gemessen, Titel in fester heller Farbe | belegt fuer Standard-Textgroesse; engere und zweireihige Fussleiste nur Unit-Tests |
| "Latency" und "Buffer" | CHANGELOG | belegt |
| Launch-at-Login-Hinweis | `EngineController.hasValidLaunchAtLoginConsent` (Zustimmung je Build-Nummer) | belegt |

## 2. Review-Notiz (nicht oeffentlich, fuer den Reviewer)

Absaetze absichtlich einzeilig, wie Abschnitt 1.

---

This is a bug fix update. No new features, no new permissions, no change to the entitlements.

1. Volume: on a multi-channel interface with a main volume control that was the system output, a second routed channel pair received the system volume twice. Every pair of such a device now follows the device's hardware volume once. On devices with volume controls per channel only, pairs that the hardware does not provably control get the system volume in software, and a mute on channel 1 now silences every pair. Test coverage in VolumeScalingTests.swift and VolumeControlChannelsTests.swift.

2. Layout on macOS Tahoe: the footer requested more width than the 320 pt panel, which shifted the panel content to the left. The panel width is fixed and the footer switches to a tighter row or two rows when space runs out. Test coverage in PanelLayoutTests.swift.

3. Two German labels on the device cards were translated to English.

To test routing you need to allow audio recording when macOS asks. The app uses the Process Tap API to read system audio. Nothing is recorded or stored; the audio is passed straight to the selected output devices.

Steps to test:
1. Open the app from the menu bar icon.
2. Allow audio recording when prompted.
3. Select one or more output devices.
4. Play any audio. It should come out of all selected devices.

Note on "Launch at Login": this update resets that setting. The consent is tied to the exact build number it was granted for, so that an app update can never silently keep launching the app. This is the same mechanism reviewed and accepted in builds 10 and 11. Working as intended under Guideline 2.4.5(iii).

Contact: dev@mauriciomorkun.com

---

Belege: Punkt 1 wie Abschnitt 1; Testdateien vorhanden unter `v4/AudioRouterKit/Tests/`. Punkt 2:
CHANGELOG (Tahoe-Absatz), `PanelLayoutTests.swift`. Launch at Login: Mechanismus seit Build 7
(Commit `b0d42fc`), in 4.0.1 (Build 10) und 4.1 (Build 11) freigegeben.

## 3. "What to Test" (TestFlight, Build 13)

In App Store Connect unter TestFlight, Build 13, Feld "What to Test" (Test-Informationen). Gilt
nur fuer Tester, nicht fuer den Store.

---

This build should fix the volume of a second channel pair on the same multi-channel interface. Please start at a low volume and keep your amplifier or headphones at a safe level. Set the interface as your sound output, route two of its pairs (for example 1&2 and 3&4) and compare them at about 20 %, 50 % and 100 % system volume, with the volume keys and with the mute key. On macOS Tahoe, please also check that the panel content is centred. If something is off, use the bug report button in the app and mention your interface model.

---

Belege: Pruefschritte aus `10-offene-punkte.md`, Abschnitt 2, "Testplan"; Bug-Report-Knopf seit
4.0.1. Laeuft die Beta-Pruefung schon mit einem anderen Text, reicht es, diesen Text vor dem
Einladen des Testers einzutragen.

## 4. Klickfolge in App Store Connect (Version 4.1.1 anlegen und einreichen)

Vom Entwickler auszufuehren. Beschriftungen nach dem Stand der 4.1-Einreichung, koennen leicht
abweichen.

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
   nicht waehlen. Die laufende TestFlight-Beta-Pruefung hindert die Auswahl nicht (Annahme,
   ungeprueft). Erscheint eine Frage zur Verschluesselung (Export Compliance): Info.plist hat
   `ITSAppUsesNonExemptEncryption = false`, also "keine nicht-ausgenommene Verschluesselung" waehlen.
5. "App Review Information": Notes mit dem Text aus Abschnitt 2 ersetzen, Kontaktdaten pruefen,
   "Sign-in required" aus (die App hat kein Konto).
6. "Version Release": **"Manually release this version"**. Phased Release (stufenweise Verteilung
   der automatischen Updates) bewusst entscheiden, an oder aus; Beschriftung im Portal ungeprueft.
7. Oben rechts "Save". Damit ist nichts eingereicht.
8. Erst nach den Pruefpunkten unten: "Add for Review", dann in der Review-Uebersicht
   "Submit to App Review" bzw. "Submit for Review".

Vor dem Einreichen (Schritt 8) pruefen:

- [ ] Entscheidung getroffen: jetzt einreichen oder erst nach der Rueckmeldung des Audio-Melders.
      Wird nach einer Einreichung ein Fehler gefunden, braucht es Build 14 und eine neue Pruefung;
      das manuelle Release verhindert nur, dass ein freigegebener Build ungewollt live geht.
- [ ] Ausgewaehlt ist Build **13**, Versionsnummer **4.1.1**.
- [ ] Release-Modus "Manually release this version".
- [ ] Texte eingetragen ohne langen Gedankenstrich und ohne Doppelbindestrich als Ersatz.
- [ ] Altersfreigabe-Bereich **nicht oeffnen** (Pflicht erst ab 15.01.2027, `.claude/CLAUDE.md`).
      Verlangt App Store Connect die Altersfreigabe als Bedingung fuer die Einreichung, dort
      anhalten und neu entscheiden.
- [ ] Export-Compliance: sollte entfallen (`ITSAppUsesNonExemptEncryption = false` in
      `v4/AudioRouterNow4/Info.plist`). Fragt das Portal trotzdem: "keine nicht-ausgenommene
      Verschluesselung" waehlen (Schritt 4).
- [ ] Phased Release bewusst entschieden (Schritt 6).
- [ ] Moeglichst vorher in TestFlight (Build 13): Trinkgelder erscheinen mit Preis (`16`, Schritt 5).
      Das geht schon vor dem Ende der Beta-Pruefung ueber interne Tester.
- [ ] Offene Layout-Punkte bewertet (B4 Bildlaufleisten "Immer", B6 groessere Schrift, B3 lange
      Liste, `16`, Schritt 2) und Anmeldeobjekte geprueft (`16`, Schritt 3).

## 5. Weitere Felder

- Promotional Text, Description, Keywords, Screenshots: fuer 4.1.1 keine Aenderung noetig. Die
  Screenshots zeigen die 4.1-Oberflaeche, die sich durch 4.1.1 nur in der Zentrierung und den
  zwei Kartenbeschriftungen unterscheidet (Annahme: kein Grund fuer neue Bilder; Entscheidung
  beim Entwickler). ASO-Aenderungen (Subtitle, Keywords) gehoeren nicht in dieses Update.
- Release: "Manually release this version" wie bei 4.1 (Empfehlung, Entscheidung beim
  Entwickler).
- Export-Compliance: siehe Pruefliste in Abschnitt 4.
- Kontaktadresse in der Review-Notiz wie in `docs/v4.1/06-appstore-texts.md`, Abschnitt 2.
