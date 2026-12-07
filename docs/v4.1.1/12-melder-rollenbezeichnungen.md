# v4.1.1: Melder-Kuerzel durch Rollenbezeichnungen ersetzt

Stand: 2026-12-07

## Anlass

Die bisherigen Pseudonyme der beiden Melder waren Kuerzel aus Namensinitialen. Auf
Anweisung des Entwicklers (Option A) wurden sie im aktuellen Stand und in allen noch nie
gepushten Commits durch Rollenbezeichnungen ersetzt: "UI-Melder" und "Audio-Melder", in
englischen Commit-Nachrichten "UI reporter" und "audio reporter". Ein frueherer Testname
lautet in der Historie jetzt `testAudioReporterTwoPairsSameInterfaceBothSkipVolume` (seit
`b85c87d` heisst er `testAnalogAndSpdifPairsOnSameInterfaceBothSkipVolume`).

## Umfang

- Umgeschrieben: nur `origin/main..fix/tahoe-ui-v4.1.1` (17 Commits), darin
  `fix/case-004-multi-pair-offset`. Werkzeug: `git filter-repo --refs` mit Bereich ab
  `82999c3` (impliziert `--partial`: Remote, Reflog und uebrige Refs unberuehrt).
- Unveraendert (Hashes vorher und nachher verglichen): `main`, `origin/main`, alle Remote-Refs,
  alle Tags, die uebrigen lokalen Branches.
- Autor, Datum, Committer und Co-Author-Zeilen erhalten. Logik unveraendert, nur Text in
  Kommentaren, Doku, einem Testnamen und Commit-Nachrichten.
- Hash-Verweise in der Doku (`docs/v4.1.1/`), im Kommentar von `WaveformGeometry.swift` und
  in den lokalen Notizen auf die neuen Hashes umgestellt. Verweise in Commit-Nachrichten hat
  `git filter-repo` selbst umgestellt.

## Zuordnung alter zu neuen Hashes

| alt | neu | Betreff (gekuerzt) |
|---|---|---|
| `09fdce4` | `c1150cc` | fix(engine): device-wide hardware volume (CASE-004-B) |
| `54edc64` | `a76cca8` | fix(audit): remove em-dashes from FanOutEngine.swift comments |
| `f97dcce` | `cbf3800` | fix(ui): resolve three Tahoe UI bugs |
| `9425f2d` | `23e0a10` | fix(ui): stabilize header icon color |
| `4eff307` | `6c4d30b` | fix(ui): fill waveform right edge (Bug 1a) |
| `ad81943` | `afeadea` | fix(ui): correct waveform scroll direction |
| `463766c` | `bbc34d2` | fix(ui): direct screen-coords waveform |
| `bb5b4a6` | `d093f30` | fix(ui): force left-alignment on AddDeviceRow |
| `7890f92` | `9381f95` | fix(ui): waveform clip+lineWidth und contentMargins |
| `b4081dc` | `4bd58cd` | fix(ui): NSScrollView-Introspection |
| `694db4b` | `ae472c5` | docs(v4.1.1): Fix-Log Bug 1b |
| `f34ecd2` | `7ea5075` | fix(ui): Footer-Ueberbreite (Bug 1b) |
| `99003c1` | `b85c87d` | chore(engine): Melder-Verweise aus Kommentaren und Testnamen entfernt |
| `c7cbe23` | `4002a73` | docs(v4.1.1): Plan, Umsetzung, Audits und Belege |
| `f31829f` | `72092c9` | docs(v4.1.1): Abschluss Bug 1b |
| `8fa48bb` | `cfa00e9` | fix(ui): Kartenstatistik auf Englisch |
| `0f9cbab` | `3894389` | docs(v4.1.1): Verifikation am Entwickler-Mac |

Branches danach: `fix/case-004-multi-pair-offset` auf `a76cca8`, `fix/tahoe-ui-v4.1.1` auf
`3894389` plus den Folgecommit mit dieser Datei.

Hinweis zu historischen Aussagen: Tabellen in `07-audit-fixes-log.md`, `08-self-audit-2.md`
und `09-audit-fixes-independent.md` beschreiben den Stand vor den Bereinigungen. Die
umgestellten Hashes bezeichnen denselben logischen Commit; dessen heutige Fassung enthaelt
weder Klarnamen noch Kuerzel.

Backup vor der Umschreibung: Git-Bundle aller lokalen Refs ausserhalb des Repos (Pfad in den
lokalen Notizen).

## Zweite Ersetzung: Kuerzel weiterer Kontakte (07.12.2026)

Anlass: In `10-offene-punkte.md`, Abschnitt 8, standen noch drei Kuerzel aus Initialen fuer
weitere Kontakte (zwei Handles, ein Vorname). Auf Anweisung des Entwicklers durch
Rollenbezeichnungen ersetzt ("Forenkontakt", "X-Kontakt", "Support-Kontakt"), im Stand und in
der ungepushten Historie. Eine breite Suche (Rollenwort plus Grossbuchstabe, Zweier-Initialen,
alleinstehende Grossbuchstaben in Commit-Nachrichten und hinzugefuegten Zeilen) fand keine
weiteren Kuerzel.

- Werkzeug: `git filter-repo --refs 82999c3..fix/tahoe-ui-v4.1.1 --replace-text` (drei
  woertliche Ersetzungen, nur diese Datei). Je Commit ist der Unterschied zur alten Fassung auf
  diese drei Zeilen beschraenkt; Autor, Datum, Committer und Nachricht sind gleich.
- Unveraendert: alle Commits bis `4002a73`, damit auch `fix/case-004-multi-pair-offset`
  (`a76cca8`), `main`, `origin/main`, Remote-Refs, alle Tags, uebrige Branches.
- Backup vorher: Git-Bundle aller Refs (verifiziert) ausserhalb des Repos.

| alt | neu | Betreff (gekuerzt) |
|---|---|---|
| `72092c9` | `22670bd` | docs(v4.1.1): Abschluss Bug 1b |
| `cfa00e9` | `eb740ed` | fix(ui): Kartenstatistik auf Englisch |
| `3894389` | `6be6e5b` | docs(v4.1.1): Verifikation am Entwickler-Mac |
| `29768bd` | `eab2fc4` | docs(v4.1.1): Hash-Verweise nachgefuehrt |
| `9f30fb0` | `8729249` | docs(v4.1.1): Vergleich Store 4.1 gegen 4.1.1 |

Die Tabelle oben (erste Ersetzung) nennt fuer die ersten drei Zeilen noch die Zwischen-Hashes
`72092c9`, `cfa00e9` und `3894389`; gueltig sind die Hashes dieser Tabelle.
