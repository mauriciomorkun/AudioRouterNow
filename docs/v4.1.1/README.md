# AudioRouterNow v4.1.1: Arbeitsaufzeichnung

> **STATUS (12.12.2026): 4.1.1 (Build 13) veroeffentlicht 12.12.2026 im Mac App Store.** Quelle: Angabe des Entwicklers (Freigabe in App Store Connect) und iTunes-Lookup der GB-Storefront (4.1.1, `currentVersionReleaseDate` 2026-12-12T09:32:14Z); DE und US zeigten zu diesem Zeitpunkt noch 4.1 (Cache, Propagation nicht belegt).
> **Noch offen (nicht erledigt):** Push, Tag `v4.1.1`, Merge nach `main`, GitHub Release, Benachrichtigung von UI-Melder und Audio-Melder, Landing Page, Aufraeumung. Liste: [`../v4.1.2/README.md`](../v4.1.2/README.md), Abschnitt 0.
> **Erstes To-do der naechsten Session: [`16-uebergabe-naechste-session.md`](16-uebergabe-naechste-session.md)**
> - Release-Protokoll: [`18-release-protokoll.md`](18-release-protokoll.md), Lehren: [`19-lessons-learned.md`](19-lessons-learned.md).
> - Der Fall des Audio-Melders (CASE-004-B) ist in 4.1.1 **nicht** behoben, Folgeversion 4.1.2 geplant.
> - Hoerprobe Build 13: E6 bis E8 ok (08.12.2026, nicht gemessen); E5, E9, E10 nicht belegt.
> - Audio-Melder zu Build 13 (11.12.2026): Absenkung und kurzer Ruecksprung auf den Originalpegel unveraendert. Analyse: [`17-analyse-feedback-2-und-plan.md`](17-analyse-feedback-2-und-plan.md).
> - **Weg A beschlossen (11.12.2026):** 4.1.1 mit unveraendertem Build 13 und ehrlichen Texten (Known issues) zur App Review, im Wesentlichen wegen der UI-Fixes. Einreichung nur auf Anweisung, Release manuell. Texte: [`13-appstore-texte.md`](13-appstore-texte.md).
> - Fix der Luecke beim Neuaufbau und Untersuchung der Pegelabsenkung: als 4.1.2 vorgesehen, ohne Zusage ([`../v4.1.2/README.md`](../v4.1.2/README.md)).

Stand: 2026-12-12 (vorher 2026-12-11)
Branch: `fix/tahoe-ui-v4.1.1` (lokal, nicht gepusht; enthaelt `fix/case-004-multi-pair-offset`), darauf
`release/4.1.1` mit Version 4.1.1 (13) und Archiv (lokal, nicht gepusht, kein Tag)
Basis: `origin/main` = `82999c3` (v4.1, Build 11, released 2026-11-26)

v4.1.1 ist ein Bugfix-Update: Tahoe-UI-Bugs (UI-Melder), CASE-004-B nur als Teilfall Hauptregler;
der Fall des Audio-Melders ist nicht behoben (siehe Zeile "CASE-004-B" in der Tabelle unten und
Bericht 17). Kontaktdaten der Melder stehen nicht im Repo, nur in den lokalen Ablagen.

---

## Status der Loesung

| Punkt | Stand |
|---|---|
| CASE-004-B (zweites Kanalpaar ca. 20 dB leiser, Spike) | Nachtrag 11.12.2026: Fix gilt nur fuer Geraete mit Hauptregler (E6 bis E8 ok am NI Audio 4 DJ, 08.12.2026); der Fall des Audio-Melders ist mit Build 13 **nicht** behoben, der Spike ist die Luecke beim Neuaufbau (`17`), Folgeversion 4.1.2. Aeltere Angaben: die Hoerprobe vom Vormittag (Build vor der W2-Absicherung) hat den Zweig wahrscheinlich nicht beruehrt (Komplete Audio 6 ohne Hardware-Regler bzw. Soundkarte nicht Systemausgabe, `15`, Abschnitt 4); neue Hoerprobe `11`, E5 bis E11. Hoerprobe auf dem Entwickler-Mac am 07.12.2026: laut Entwickler keine Auffaelligkeiten ("mir ist bei der hörprobe nichts aufgefallen."), Einzelschritte nicht gemessen oder protokolliert (Screenshot: Paare Ch1-2 und Ch3-4, Systemlautstaerke 31 %) |
| Bug 1a (Waveform-Rand), Bug 2 (Titel), Icon | behoben und committet; Vergleich vom 07.12.2026 auf dem Entwickler-Mac: 4.1.1 zeigt Waveform 48 bis 683 px (bis an beide Raender) und lesbaren Titel; uebrige Sichtpruefung offen |
| Bug 1b (Inhalt nach links verschoben) | Ursache gemessen (Footer-Ueberbreite) und behoben in `7ea5075`. Auf dem Entwickler-Mac am 07.12.2026 reproduziert und behoben: Store-Version 4.1 zeigt Cards-Rand 9/47 px und einen dunklen Streifen rechts an Waveform und Trennlinien, Test-Build 4.1.1 zeigt 28/28 px (gleicher Mac, gleiches Geraet; Messung `evidence/geraet-2026-12-07-messung.txt`). Der Mac des UI-Melders bleibt ungeprueft |
| Tests am Stand `29130cb` (Build 13) | 81 swift-testing (13 Suites) plus 155 XCTest gruen, `xcodebuild test` 236 Tests (07.12.2026, `14`, Abschnitt 9). Frueherer Stand `b85c87d`: 81 plus 133 |
| Audits | Selbst-Audit plus je ein unabhaengiger Audit fuer L1 bis L3 und fuer die Audit-Fixes A bis D |
| Historie | unpushed Commits von Klarnamen und E-Mail-Adressen bereinigt und unabhaengig geprueft; Melder-Kuerzel am 07.12.2026 durch Rollenbezeichnungen ersetzt (`12-melder-rollenbezeichnungen.md`) |
| W2 (Geraete nur mit Kanalreglern) | im Code abgesichert in Build 13 (`4b8d7e2`), Plan `15-plan-w2-kanalregler.md`, durch Unit-Tests belegt, am Geraet nicht geprueft; Restrisiken R-A bis R-F in `16` |
| Versionsbump, Archiv | erledigt 07.12.2026 auf `release/4.1.1`: 4.1.1 (13), Tests 81 plus 155 gruen, signiertes Archiv "AudioRouterNow4 07-12-2026, 11.44" im Organizer, Preflight ohne Abbruch (`14-release-vorbereitung.md`); das Archiv mit Build 12 (10.53) ist ueberholt und liegt noch im Organizer |
| Upload, Einreichung, Push, Merge, Tag | Upload Build 13 erledigt 08.12.2026, 20:19; veroeffentlicht 12.12.2026 (Datum der Einreichung und der Freigabe durch Apple nicht im Repo belegt); Push, Merge, Tag offen, nur auf Anweisung des Nutzers; ob Build 12 hochgeladen wurde, ist unbekannt; Reste der Checkliste siehe `11` |
| NI-Geraete am Entwickler-Mac | Komplete Audio 6 MK2 am 07.12.2026 nicht am USB-Bus (`16`, Schritt 0); Zusammenhang mit der App nicht belegt |
| Bestaetigung durch den UI-Melder | seit der Veroeffentlichung (12.12.2026) moeglich; Benachrichtigung offen (Mail sendet der Entwickler), Rueckmeldung offen |

---

## Dokumente

| Datei | Zweck |
|---|---|
| [`00-overview.md`](00-overview.md) | Uebersicht beider Fixes, Ursachen, Status, Schritte bis zum Release |
| [`01-bug1b-fix-log.md`](01-bug1b-fix-log.md) | Verlauf Bug 1b: 8 wirkungslose Versuche, Versuch 9 (Ursache), Lehren |
| [`02-plan-footer-layout.md`](02-plan-footer-layout.md) | Ist-Analyse mit Messung und Plan L1, L2, L3, Sollwerte fuer den Geraetetest |
| [`03-implementation-log.md`](03-implementation-log.md) | Umsetzung L1 bis L3, Testzahlen je Stufe, Pixelmessung vorher/nachher |
| [`04-self-audit.md`](04-self-audit.md) | Selbst-Audit der Umsetzung (Befunde W1, W2, N1 bis N8) |
| [`05-audit-all-skills.md`](05-audit-all-skills.md) | Unabhaengiger Audit mit allen Review-Skills (W1 bis W3, N1 bis N13, CR1 bis CR11) |
| [`06-plan-audit-fixes.md`](06-plan-audit-fixes.md) | Plan der Audit-Fixes A bis D |
| [`07-audit-fixes-log.md`](07-audit-fixes-log.md) | Protokoll der Audit-Fixes A bis D |
| [`08-self-audit-2.md`](08-self-audit-2.md) | Selbst-Pruefung der Audit-Fixes |
| [`09-audit-fixes-independent.md`](09-audit-fixes-independent.md) | Unabhaengiger Audit der Audit-Fixes (W1, W2, N1 bis N7) |
| [`10-offene-punkte.md`](10-offene-punkte.md) | Alle offenen Punkte geordnet: Geraetetest, W2, Push, Nits, Marketing-Grenzfaelle, Aufraeumliste, Altlasten |
| [`11-geraetetest-checkliste.md`](11-geraetetest-checkliste.md) | Checkliste fuer den Test am Geraet mit Sollwerten und Ergebnisfeldern |
| [`12-melder-rollenbezeichnungen.md`](12-melder-rollenbezeichnungen.md) | Ersetzung der Melder-Kuerzel und weiterer Kontakt-Kuerzel durch Rollenbezeichnungen in der ungepushten Historie, Zuordnung alter zu neuen Hashes (zwei Durchgaenge) |
| [`13-appstore-texte.md`](13-appstore-texte.md) | "What's New", Review-Notiz, "What to Test" fuer 4.1.1 mit Build 13 (Fassung Weg A, Englisch), Belegtabelle |
| [`14-release-vorbereitung.md`](14-release-vorbereitung.md) | Pruefung build-abhaengiger Migrationen (Launch-at-Login-Reset), Versionssprung, Icon-Befund, Tests, Archiv, Preflight, Upload-Schritte (Abschnitte 1 bis 8 Build 12, Abschnitt 9 Build 13) |
| [`15-plan-w2-kanalregler.md`](15-plan-w2-kanalregler.md) | Plan und Fallliste der W2-Absicherung (Build 13), lesende Geraeteabfrage am Entwickler-Mac |
| [`16-uebergabe-naechste-session.md`](16-uebergabe-naechste-session.md) | **Erstes To-do der naechsten Session** mit Testschritten, Restrisiken Build 13, bereinigte Widersprueche |
| [`17-analyse-feedback-2-und-plan.md`](17-analyse-feedback-2-und-plan.md) | Analyse der zweiten Rueckmeldung des Audio-Melders, Hypothesen, Messplan, Ausfuehrungsplan |
| [`18-release-protokoll.md`](18-release-protokoll.md) | Chronik bis zur Veroeffentlichung am 12.12.2026 mit Belegen, Commit-Liste `main..release/4.1.1` |
| [`19-lessons-learned.md`](19-lessons-learned.md) | Was schief lief und welche Regeln daraus folgen |
| [`evidence/`](evidence/) | Pixelmessung (6 PNGs), Messwerte, Nachbildung des Footers, Render-Skript; Vergleich am Entwickler-Mac vom 07.12.2026 (zwei Screenshots ohne Metadaten, `geraet-2026-12-07-messung.txt`) |

Die Patchdateien der Zwischenstaende L1 bis L3 liegen ausserhalb des Repos (nicht versioniert).

---

## Commits (`origin/main..release/4.1.1`, chronologisch)

| Hash | Betreff |
|---|---|
| `c1150cc` | fix(engine): apply device-wide hardware volume to all pairs of default device (CASE-004-B) |
| `a76cca8` | fix(audit): remove em-dashes from FanOutEngine.swift comments |
| `cbf3800` | fix(ui): resolve three Tahoe UI bugs from the UI reporter's report |
| `23e0a10` | fix(ui): stabilize header icon color against Tahoe Vibrancy |
| `6c4d30b` | fix(ui): fill waveform right edge by right-anchoring newest sample (Bug 1a) |
| `afeadea` | fix(ui): correct waveform scroll direction and fill right edge with lineWidth=step |
| `bbc34d2` | fix(ui): direct screen-coords waveform + full-width selector cards (Bug 1a+1b) |
| `d093f30` | fix(ui): force left-alignment on AddDeviceRow (.frame on Menu, not label) |
| `9381f95` | fix(ui): waveform clip+lineWidth und ScrollView contentMargins (Bug 1a+1b, Tahoe 26.7.3) |
| `4bd58cd` | fix(ui): NSScrollView-Introspection entfernt Scroller-Einschub (Bug 1b, Tahoe 26.7.3) |
| `ae472c5` | docs(v4.1.1): Fix-Log Bug 1b (Content-Alignment) mit 8 Versuchen und Debug-Plan |
| `7ea5075` | fix(ui): Footer-Ueberbreite verschob das Panel auf Tahoe (Bug 1b) |
| `b85c87d` | chore(engine): Melder-Verweise aus Kommentaren und Testnamen entfernt (CASE-004-B) |
| `4002a73` | docs(v4.1.1): Plan, Umsetzung, Audits und Belege zu Bug 1b |
| `22670bd` | docs(v4.1.1): Abschluss Bug 1b, Uebersicht, offene Punkte, Geraetetest-Checkliste |
| `eb740ed` | fix(ui): Kartenstatistik auf Englisch ("Latency", "Buffer") |
| `6be6e5b` | docs(v4.1.1): Verifikation am Entwickler-Mac, Restrisiko, Nebenbefunde |
| `eab2fc4` | docs(v4.1.1): Hash-Verweise nach Ersetzung der Melder-Kuerzel nachgefuehrt |
| `8729249` | docs(v4.1.1): Vergleich Store 4.1 gegen 4.1.1 am Entwickler-Mac |
| `614424e` | docs(v4.1.1): Kuerzel weiterer Kontakte ersetzt (Spitze von `fix/tahoe-ui-v4.1.1`) |
| `76003b7`, `e06e34e`, `8316a52`, `247af4f` | `release/4.1.1`: Version 4.1.1 (12), Menueleisten-Icon, Texte, Doku 14 |
| `4b8d7e2`, `a8dff91`, `29130cb`, `66cf6a7` | `release/4.1.1`: W2-Absicherung, Build 13, Texte, Doku (Archiv Build 13 aus `29130cb`) |
| (Folgecommits) | nur Doku, gruppiert in [`18-release-protokoll.md`](18-release-protokoll.md), Abschnitt 3 |

`fix/case-004-multi-pair-offset` zeigt auf `a76cca8`.

---

## Offene Punkte (Kurzfassung)

Reihenfolge fuer die naechste Session: [`16-uebergabe-naechste-session.md`](16-uebergabe-naechste-session.md).

1. Verifikation auf dem Entwickler-Mac teilweise erfolgt (07.12.2026): Vergleich Store 4.1 gegen 4.1.1
   (Bug 1b dort reproduziert und behoben), Pixelmasse Teil A ok, Hoerprobe am Vormittag laut
   Entwickler ohne Auffaelligkeiten (Einzelschritte nicht protokolliert, Build vor der W2-Absicherung,
   CASE-004-B-Zweig wahrscheinlich nicht beruehrt). Hoerprobe Build 13 am 08.12.2026: E6 bis E8 ok. Nicht geprueft: Idle, 45+ Zeilen,
   Bildlaufleisten "Immer", Tip Jar, groessere Schrift, Bedienungshilfen, Add-device-Menue,
   siehe [`11-geraetetest-checkliste.md`](11-geraetetest-checkliste.md).
2. W2 (Geraete ohne Hauptregler): in Build 13 abgesichert, Plan `15-plan-w2-kanalregler.md`; der TestFlight-Befund des Audio-Melders zeigt, welcher Zweig auf seinem Geraet greift.
3. Push nur auf Anweisung, einzeln per Refspec.
4. Marketing-Grenzfaelle in `docs/v4.1/README.md`: Nutzerentscheid.
5. Release-Schritte: `release/4.1.1`, Build 13, Version 4.1.1, CHANGELOG- und RELEASE_NOTES-Abschnitt,
   Archiv und Preflight erledigt (07.12.2026). Erledigt: Hoerprobe Build 13 (E6 bis E8), Upload (08.12.2026). Erledigt: Veroeffentlichung
   12.12.2026, CHANGELOG und RELEASE_NOTES datiert. Offen: Tag, Merge, Push, GitHub Release,
   Benachrichtigungen (Liste in `../v4.1.2/README.md`, Abschnitt 0).
6. Seit Veroeffentlichung (12.12.2026) offen: UI-Melder benachrichtigen und nachfragen, ob die Darstellung auf
   seinem Mac stimmt (erst dann ist Bug 1b auf seinem Geraet bestaetigt).
7. Nebenbefunde an den Device-Cards (Pegel, Latenz, Kanalchips, CBs-Zaehler, Kontrast) sind fuer
   4.2 vorgemerkt, siehe `10-offene-punkte.md`, Abschnitt 9. Ausnahme Punkt d (Sprache): in 4.1.1
   umgesetzt, die Card zeigt "Latency" und "Buffer" statt "Latenz" und "Puffer" (07.12.2026).

Details: [`10-offene-punkte.md`](10-offene-punkte.md).
