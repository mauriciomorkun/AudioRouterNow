# v4.1.1: Release-Vorbereitung bis zum Archiv

Stand: 2026-12-07, Nachtrag Build 13 in Abschnitt 9 (die Abschnitte 1 bis 8 beschreiben Build 12)

> Nachtrag 12.12.2026: Build 13 (Archiv aus `29130cb`, Abschnitt 9) ist als 4.1.1 veroeffentlicht
> 12.12.2026. Chronik: [`18-release-protokoll.md`](18-release-protokoll.md).

Stand 07.12.2026 (Verlauf): Branch `release/4.1.1` (lokal, nicht gepusht, kein Tag), abgezweigt vom bereinigten Stand von
`fix/tahoe-ui-v4.1.1` (`614424e`). Nicht erfolgt und nur auf Anweisung des Entwicklers: Upload,
Eintragen der Texte, Einreichung, Tag, Merge nach `main`, Push.

## 1. Pruefung vor dem Versionssprung: build-abhaengige Migrationen

**Launch-at-Login-Reset (belegt am Code, beabsichtigt):** Die Einwilligung gilt nur, wenn
`arn.v4.launchAtLoginExplicitlyOptedIn == true` und die gespeicherte Build-Nummer
(`arn.v4.launchAtLoginConsentBuildNumber`) gleich `CFBundleVersion` ist
(`v4/AudioRouterNow4/EngineController.swift`, `hasValidLaunchAtLoginConsent`, Zeile 135 bis 139).
`ensureLoginItemCompliance()` laeuft als Erstes in `init()` und deregistriert sonst das
Login-Item (Zeile 266 bis 283). Der Sprung von Build 11 auf 12 schaltet "Launch at Login" daher
fuer alle Bestandsnutzer ab, die es in 4.1 eingeschaltet hatten.

Beabsichtigt laut `docs/v4.1/09-final-report.md`, Abschnitt 12.5 (Entscheidung des Entwicklers
vom 23.11.2026): Bindung an die Build-Nummer bei jedem Update, nicht nur beim Sprung 10 auf 11.
Deshalb kein Halt vor dem Archiv. Der Hinweis steht in `CHANGELOG.md`, `RELEASE_NOTES.md` und im
Vorschlag fuer "What's New" und die Review-Notiz (`13-appstore-texte.md`).

**Weitere versions- oder buildabhaengige Pfade:** keine gefunden. Suche nach `infoDictionary`,
`CFBundleVersion`, `CFBundleShortVersionString`, Migrations- und Versionsschluesseln in `v4/`:
Der einzige weitere Leser ist `openBugReport` (Version und Build nur als Text im Mail-Entwurf).
Der Diff `origin/main..release/4.1.1` aendert keine UserDefaults-Schluessel, keine Entitlements,
keine `Info.plist` und kein `PrivacyInfo.xcprivacy`.

## 2. Versionssprung

`v4/Configs/AudioRouterNow4.xcconfig`: `MARKETING_VERSION = 4.1.1`, `CURRENT_PROJECT_VERSION = 12`
(Commit `76003b7`). Das ist die einzige Versionsquelle: `project.yml` und `project.pbxproj`
enthalten keine Versionswerte (Preflight Punkt 2), ein `xcodegen generate` war nicht noetig und
wurde nicht ausgefuehrt. Signierung unveraendert (`CODE_SIGN_STYLE: Automatic` in `project.yml`,
Team-ID in der gitignorierten `Configs/Signing.local.xcconfig`).

## 3. Menueleisten-Icon (Befund und Behebung)

`ARNMenuBarIcon.pdf` war durch die Regel `*.pdf` in `.gitignore` nie getrackt, nur
`Contents.json`. Gemessen am 07.12.2026 mit einem Export per `git archive HEAD` (entspricht
einem Neuklon): Release-Build erfolgreich, `actool` warnt nur ("The file "ARNMenuBarIcon.pdf"
for the image set "ARNMenuBarIcon" does not exist."), `Assets.car` enthaelt kein
`ARNMenuBarIcon`. Ein Neuklon haette also eine App ohne sichtbares Menueleisten-Symbol gebaut,
ohne Build-Fehler.

Behebung: Datei gezielt per `git add -f` aufgenommen (Commit `e06e34e`, 800 Byte, eine Seite
Vektorgrafik, ohne Metadaten). Die Ignore-Regel bleibt. Im neuen Archiv ist `ARNMenuBarIcon` in
`Assets.car` enthalten (`assetutil --info`).

## 4. Tests (07.12.2026, Stand `release/4.1.1` mit Version 4.1.1 (12))

| Weg | Ergebnis |
|---|---|
| `swift test --package-path v4/AudioRouterKit` (Xcode-Toolchain, Scratch-Pfad ausserhalb des Repos) | 81 swift-testing in 13 Suites gruen, 133 XCTest gruen |
| `xcodebuild test`, Scheme `AudioRouterNow4`, Debug, ohne Signierung | TEST SUCCEEDED, 81 swift-testing und 133 XCTest gruen |

## 5. Archiv

- Gebaut am 07.12.2026, 10:53 Uhr, per `xcodebuild archive` (Release, `generic/platform=macOS`)
  aus HEAD `8316a52` bei sauberem Arbeitsbaum (nur das ungetrackte `.serena/`).
- Ablage im Organizer-Ordner: `~/Library/Developer/Xcode/Archives/2026-12-07/`, Name
  "AudioRouterNow4 07-12-2026, 10.53.xcarchive", 14 MB.
- Build-Ausgabe: `ARCHIVE SUCCEEDED`, eine Compiler-Warnung (`FanOutEngine.swift:514`,
  vorbestehend, N2 in `10-offene-punkte.md`).

Am Archiv geprueft:

| Pruefung | Ergebnis |
|---|---|
| Version, Build (App und Archiv-Info) | 4.1.1 (12) |
| Bundle-ID | `com.mauriciomorkun.audiorouternow` (Store-App, keine Test-Kennung) |
| `LSMinimumSystemVersion`, Kategorie, `LSUIElement` | 14.4, `public.app-category.utilities`, true |
| `ITSAppUsesNonExemptEncryption` | false |
| Architekturen | `x86_64 arm64` (universal, wie 4.1) |
| Signatur | `codesign --verify --deep --strict` gueltig, Hardened Runtime, "Apple Development" (wie bei 4.1; die Neusignierung fuer den Store uebernimmt die Verteilung im Organizer) |
| Entitlements | nur `com.apple.security.app-sandbox` und `com.apple.security.device.audio-input`, kein `get-task-allow` |
| dSYM | vorhanden |
| Menueleisten-Icon | `ARNMenuBarIcon` in `Assets.car` enthalten |
| Ressourcen | gleiche Liste wie im 4.1-Archiv vom 23.11.2026 (`AppIcon.icns`, `Assets.car`, `AudioRouterNow.storekit`, `PrivacyInfo.xcprivacy`, `README.md`) |
| Deutsche Beschriftungen | keine sichtbaren; deutsche Zeichenketten im Binary sind nur Log-Meldungen (`logger`); "Latency" und "Buffer" vorhanden |

## 6. Preflight (`v4/scripts/preflight.sh`)

Ergebnis: keine Abbruchgruende, 2 Warnungen.

- OK: kein zweiter Projektbaum, xcconfig 4.1.1 (12), keine zweite Versionsquelle, Tag `v4.1.1`
  existiert nicht, App Sandbox und Audio Input aktiv, Archiv ist 4.1.1 (12) und stammt aus `v4/`
  (122 Pfadverweise).
- Warnung "Nicht committete Aenderungen": einzige Ursache ist das ungetrackte `.serena/` (N5,
  Nutzerentscheid). Der Archiv-Stand ist eindeutig `8316a52`.
- Warnung "Commits sind noch nicht gepusht": erwartet, Push nur auf Anweisung.

## 7. Schritte fuer den Entwickler (Upload und danach)

> **Ueberholt (07.12.2026):** Diese Schritte nennen das Archiv 10.53 und Build 12. Massgeblich sind
> das Archiv "AudioRouterNow4 07-12-2026, 11.44" mit Build 13 (Abschnitt 9) und die Reihenfolge in
> `16-uebergabe-naechste-session.md` (Hoerprobe vor dem Upload).

1. Vorab: In Systemeinstellungen, Allgemein, Anmeldeobjekte pruefen, dass kein Test-Build als
   Anmeldeobjekt eingetragen ist (Hinweis aus `10-offene-punkte.md`, Abschnitt 9, ungeprueft).
2. Xcode, Window, Organizer, Archives: Archiv "AudioRouterNow4 07-12-2026, 10.53" waehlen.
   Kontrollieren, dass dort "4.1.1 (12)" steht.
3. "Distribute App", "App Store Connect", "Upload" (automatische Signierung belassen).
   Falls ein Hinweis zur Programmlizenz (PLA) erscheint: erst im Entwicklerkonto akzeptieren
   (Erfahrung aus 4.1, `docs/v4.1/28-release-runbook.md`, Abschnitt 8).
4. Auf die Verarbeitungs-Mail warten, danach in App Store Connect Version 4.1.1 anlegen,
   Build 12 waehlen, "What's New" und Review-Notiz aus `13-appstore-texte.md` eintragen,
   Release auf "Manually release this version".
5. Optional, empfohlen: TestFlight-Update-Test ueber die Store-Version 4.1 (wie S06 bei 4.1),
   insbesondere Einstellungen erhalten und Launch-at-Login-Reset.
6. Einreichen erst nach eigener Entscheidung. Danach: CHANGELOG-Datum, Tag `v4.1.1`, Merge,
   Push nach dem Muster aus `docs/v4.1/28-release-runbook.md` (S09, S13), nur auf Anweisung.

## 8. Offen (ehrlich)

- Checkliste `11-geraetetest-checkliste.md`: B1, B3 bis B6, C1 bis C4, D2, D3 nicht geprueft;
  E nur als Gesamtaussage mit altem Build, E5 bis E11 (Build 13) offen.
- W2 (Geraete ohne Hauptregler): in Build 13 abgesichert, siehe Abschnitt 9.
- Mac des UI-Melders ungeprueft; Rueckmeldung erst nach Veroeffentlichung moeglich.
- Das Archiv selbst wurde nicht gestartet (kein Lauf des Archiv-Binarys am Geraet).

## 9. Nachtrag: Build 13 mit W2-Absicherung (07.12.2026)

Ob Build 12 hochgeladen wurde, ist unbekannt (korrigiert am 07.12.2026, abends; die fruehere
Aussage "nie hochgeladen" war nicht belegt). Der Entwickler wurde gebeten, ihn nicht hochzuladen.
Beim Upload von Build 13 in App Store Connect nachsehen (`16`, Schritt 4). Nach dem W2-Fix (`4b8d7e2`, Plan `15-plan-w2-kanalregler.md`)
ist das Archiv mit Build 12 (10.53 Uhr) ueberholt und darf nicht verteilt werden. Massgeblich ist
das Archiv mit Build 13.

| Schritt | Ergebnis |
|---|---|
| Build-Nummer | `CURRENT_PROJECT_VERSION = 13`, Version bleibt 4.1.1 (`a8dff91`) |
| Xcode-Projekt | `xcodegen generate` fuer die neue Testdatei, Diff nur 4 Zeilen (Dateiverweis) |
| `swift test` (Xcode-Toolchain, Scratch-Pfad ausserhalb des Repos) | 81 swift-testing in 13 Suites gruen, 155 XCTest gruen (133 plus 22 neue) |
| `xcodebuild test`, Debug, ohne Signierung | TEST SUCCEEDED, 236 Tests (81 plus 155) |
| Mutationsprobe | alte Regel (Faktor 1.0 fuer alle Paare bei Kanalreglern) eingebaut: `VolumeControlChannelsTests` faellt um; danach zurueckgesetzt |
| Archiv | gebaut am 07.12.2026, 11.44 Uhr, aus HEAD `29130cb` bei sauberem Arbeitsbaum (nur `.serena/` ungetrackt); `~/Library/Developer/Xcode/Archives/2026-12-07/AudioRouterNow4 07-12-2026, 11.44.xcarchive`; `ARCHIVE SUCCEEDED`, nur die bekannte Warnung `FanOutEngine.swift:514` |

Am Archiv geprueft:

| Pruefung | Ergebnis |
|---|---|
| Version, Build (App und Archiv-Info) | 4.1.1 (13) |
| Bundle-ID | `com.mauriciomorkun.audiorouternow` |
| `LSMinimumSystemVersion`, Kategorie, `LSUIElement`, `ITSAppUsesNonExemptEncryption` | 14.4, `public.app-category.utilities`, true, false |
| Architekturen | `x86_64 arm64` |
| Signatur | `codesign --verify --deep --strict` gueltig, Hardened Runtime, "Apple Development" |
| Entitlements | nur `com.apple.security.app-sandbox` und `com.apple.security.device.audio-input`, kein `get-task-allow` |
| Icon | `CFBundleIconFile`/`CFBundleIconName` = AppIcon, `AppIcon.icns` vorhanden, `AppIcon` und `ARNMenuBarIcon` in `Assets.car` |
| Ressourcen, dSYM | gleiche Liste wie bei Build 12, dSYM vorhanden |

Preflight (`v4/scripts/preflight.sh`): keine Abbruchgruende, 2 Warnungen (ungetracktes `.serena/`,
Commits nicht gepusht). Archiv 4.1.1 (13) passt zur xcconfig, stammt aus `v4/`.

Test-App: `~/Desktop/AudioRouterNow 4.1.1 TEST.app` neu gebaut wie bisher (Release,
Bundle-ID `com.mauriciomorkun.audiorouternow.test`, Name "AudioRouterNow 4.1.1 TEST", signiert mit
"Apple Development", Hardened Runtime, Entitlements aus `AudioRouterNow4.entitlements`), Stand
4.1.1 (13). Die vorherige Test-App liegt im Scratchpad der Sitzung und lief beim Austausch noch
(nicht beendet). Fuer die Hoerprobe die laufende Test-App beenden und die neue starten.

Fuer den Upload gilt Abschnitt 7 unveraendert, aber mit dem Archiv "AudioRouterNow4 07-12-2026,
11.44" und Build 13. Vorher die Hoerprobe `11`, E5 bis E11.

Offen (ehrlich): Der W2-Zweig ist am Geraet nicht geprueft (kein Geraet nur mit Kanalreglern
vorhanden). Das Archiv-Binary selbst wurde nicht gestartet. Die Hoerprobe E5 bis E11 mit Build 13
ist nicht durchgefuehrt (Stand 07.12.2026, abends); am Abend war zudem keine NI-Soundkarte am
USB-Bus (`16`, Schritt 0). Restrisiken des Audits: `16`, Abschnitt "Restrisiken Build 13".
