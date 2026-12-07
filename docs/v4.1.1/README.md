# AudioRouterNow v4.1.1: Arbeitsaufzeichnung

Stand: 2026-12-07
Branch: `fix/tahoe-ui-v4.1.1` (lokal, nicht gepusht; enthaelt `fix/case-004-multi-pair-offset`)
Basis: `origin/main` = `82999c3` (v4.1, Build 11, released 2026-11-26)

v4.1.1 ist ein reines Bugfix-Update: CASE-004-B (Audio-Melder) und Tahoe-UI-Bugs
(UI-Melder). Kontaktdaten der Melder stehen nicht im Repo, nur in den lokalen Ablagen.

---

## Status der Loesung

| Punkt | Stand |
|---|---|
| CASE-004-B (zweites Kanalpaar ca. 20 dB leiser, Spike) | behoben und committet, Hoerprobe am Geraet offen |
| Bug 1a (Waveform-Rand), Bug 2 (Titel), Icon | behoben und committet, Sichtpruefung am Geraet offen |
| Bug 1b (Inhalt nach links verschoben) | Ursache gemessen (Footer-Ueberbreite) und behoben in `f34ecd2`, am Geraet NICHT bestaetigt |
| Tests am Stand `99003c1` | 81 swift-testing (13 Suites) plus 133 XCTest gruen, `xcodebuild build` ohne Signierung gruen (07.12.2026, sauberer Export per `git archive`) |
| Audits | Selbst-Audit plus je ein unabhaengiger Audit fuer L1 bis L3 und fuer die Audit-Fixes A bis D |
| Historie | unpushed Commits von Klarnamen und E-Mail-Adressen bereinigt und unabhaengig geprueft |
| Push, Merge, Versionsbump | offen, erst nach dem Geraetetest |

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
| [`evidence/`](evidence/) | Pixelmessung (6 PNGs), Messwerte, Nachbildung des Footers, Render-Skript |

Die Patchdateien der Zwischenstaende L1 bis L3 liegen ausserhalb des Repos (nicht versioniert).

---

## Commits (`origin/main..fix/tahoe-ui-v4.1.1`, chronologisch)

| Hash | Betreff |
|---|---|
| `09fdce4` | fix(engine): apply device-wide hardware volume to all pairs of default device (CASE-004-B) |
| `54edc64` | fix(audit): remove em-dashes from FanOutEngine.swift comments |
| `f97dcce` | fix(ui): resolve three Tahoe UI bugs from the UI reporter's report |
| `9425f2d` | fix(ui): stabilize header icon color against Tahoe Vibrancy |
| `4eff307` | fix(ui): fill waveform right edge by right-anchoring newest sample (Bug 1a) |
| `ad81943` | fix(ui): correct waveform scroll direction and fill right edge with lineWidth=step |
| `463766c` | fix(ui): direct screen-coords waveform + full-width selector cards (Bug 1a+1b) |
| `bb5b4a6` | fix(ui): force left-alignment on AddDeviceRow (.frame on Menu, not label) |
| `7890f92` | fix(ui): waveform clip+lineWidth und ScrollView contentMargins (Bug 1a+1b, Tahoe 26.7.3) |
| `b4081dc` | fix(ui): NSScrollView-Introspection entfernt Scroller-Einschub (Bug 1b, Tahoe 26.7.3) |
| `694db4b` | docs(v4.1.1): Fix-Log Bug 1b (Content-Alignment) mit 8 Versuchen und Debug-Plan |
| `f34ecd2` | fix(ui): Footer-Ueberbreite verschob das Panel auf Tahoe (Bug 1b) |
| `99003c1` | chore(engine): Melder-Verweise aus Kommentaren und Testnamen entfernt (CASE-004-B) |
| `c7cbe23` | docs(v4.1.1): Plan, Umsetzung, Audits und Belege zu Bug 1b |
| (dieser Commit) | docs(v4.1.1): Abschluss Bug 1b, Uebersicht, offene Punkte, Geraetetest-Checkliste (Hash per `git log`) |

`fix/case-004-multi-pair-offset` zeigt auf `54edc64`.

---

## Offene Punkte (Kurzfassung)

1. Geraetetest UI am Mac des UI-Melders und Hoerprobe CASE-004-B:
   [`11-geraetetest-checkliste.md`](11-geraetetest-checkliste.md).
2. W2 (Geraete ohne Hauptregler): wartet auf den TestFlight-Befund des Audio-Melders.
3. Push erst nach bestaetigtem Geraetetest, einzeln per Refspec.
4. Marketing-Grenzfaelle in `docs/v4.1/README.md`: Nutzerentscheid.
5. Release-Schritte: Merge in `release/4.1.1`, Build 12, Version 4.1.1, CHANGELOG datieren,
   RELEASE_NOTES, Archiv, Preflight, Upload, TestFlight, Einreichung, Benachrichtigungen.

Details: [`10-offene-punkte.md`](10-offene-punkte.md).
