# v4.1.1: Texte fuer App Store Connect (Vorschlag)

Stand: 2026-12-07, ueberarbeitet fuer Build 13 (vorher Build 12). Vorschlag, vom Entwickler vor
dem Eintragen zu pruefen. Nur belegte Aussagen, keine Namen, keine Superlative. W2 ist in Build 13
im Code abgesichert (`15-plan-w2-kanalregler.md`) und wird vorsichtig erwaehnt. Die Aussage zum
kurzen lauten Ton ist abgeschwaecht: belegt ist die beseitigte Ursache (Unit-Tests), nicht die
Wirkung am Geraet. Quellen: `CHANGELOG.md` und `RELEASE_NOTES.md` (Abschnitt 4.1.1),
`10-offene-punkte.md`, Abschnitte 1a und 2.

Nachtrag 07.12.2026 (abends): Texte geprueft, keine Aenderung noetig. "What's New" sagt nur
"turns a pair down rather than up" und nennt kein Ausmass; die verharmlosende Angabe "a little
quieter" stand nur in `RELEASE_NOTES.md` und ist dort korrigiert. Eintragen erst nach bestandener
Hoerprobe Build 13 (`16`, Schritt 1). Die Aussage "Two channel pairs on one interface play at the
same level again" beruht fuer Geraete mit Hauptregler auf der Annahme R-A (`16`); faellt E6
negativ aus, ist sie zu streichen.

## 1. "What's New" (Versionshinweise, max. 4000 Zeichen)

---

This update fixes a volume problem with multi-channel interfaces and a layout
problem on macOS Tahoe.

Two channel pairs on one interface play at the same level again. When you route
to two pairs of the same interface (for example outputs 1&2 and 5&6) and that
interface is your sound output with its own volume control, the second pair is no
longer turned down twice. The cause of a short burst of louder sound when adding
or removing a pair has been addressed as well.

On interfaces that only have a volume control per channel, pairs above 1&2 now
follow the system volume, and muting silences every pair. When in doubt the app
turns a pair down rather than up.

The panel is centred again on macOS Tahoe. The content no longer sits closer to
the left edge, the waveform reaches both edges, and the header title stays
readable.

The device cards now show "Latency" and "Buffer" in English.

Note: "Launch at Login" is reset by this update, as with every update. The
consent is tied to the exact build it was granted for. If you had it turned on,
open the app and check "Launch at Login" in the footer to re-enable it.

---

Laenge: rund 1100 Zeichen, weit unter 4000.

## 2. Review-Notiz (nicht oeffentlich, fuer den Reviewer)

---

This is a bug fix update. No new features, no new permissions, no change to the
entitlements.

1. Volume: when two channel pairs of the same multi-channel interface were routed
   and that interface was the system output, the second pair received the system
   volume twice. With a main volume control, every pair of the system output
   device now follows the device's hardware volume once. On devices with volume
   controls per channel only, pairs that the hardware does not provably control
   get the system volume in software. Test coverage in VolumeScalingTests.swift
   and VolumeControlChannelsTests.swift.

2. Layout on macOS Tahoe: the footer requested more width than the 320 pt panel,
   which shifted the panel content to the left. The panel width is fixed and the
   footer switches to a tighter row or two rows when space runs out. Test coverage
   in PanelLayoutTests.swift.

3. Two German labels on the device cards were translated to English.

To test routing you need to allow audio recording when macOS asks. The app uses
the Process Tap API to read system audio. Nothing is recorded or stored; the
audio is passed straight to the selected output devices.

Steps to test:
1. Open the app from the menu bar icon.
2. Allow audio recording when prompted.
3. Select one or more output devices.
4. Play any audio. It should come out of all selected devices.

Note on "Launch at Login": this update resets that setting. The consent is tied
to the exact build number it was granted for, so that an app update can never
silently keep launching the app. This is the same mechanism reviewed and
accepted in builds 10 and 11. Working as intended under Guideline 2.4.5(iii).

Contact: dev@mauriciomorkun.com

---

## 3. Weitere Felder

- Promotional Text, Description, Screenshots, Keywords: fuer 4.1.1 keine Aenderung noetig. Die
  Screenshots zeigen die 4.1-Oberflaeche, die sich durch 4.1.1 nur in der Zentrierung und den
  zwei Kartenbeschriftungen unterscheidet (Annahme: kein Grund fuer neue Bilder; Entscheidung
  beim Entwickler).
- Release: "Manually release this version" wie bei 4.1 (Empfehlung, Entscheidung beim
  Entwickler).
- Export-Compliance: `ITSAppUsesNonExemptEncryption` steht weiter in `v4/AudioRouterNow4/Info.plist`,
  die Frage sollte entfallen (Stand wie 4.1).
- Kontaktadresse in der Review-Notiz wie in `docs/v4.1/06-appstore-texts.md`, Abschnitt 2.
