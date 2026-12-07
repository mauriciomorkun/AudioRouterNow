# v4.1.1: Offene Punkte

Stand: 2026-12-07 (vorher 2026-12-06)
Quellen: `04`, `05`, `08`, `09` (Audits), Pruefprotokoll der Historien-Bereinigung (ausserhalb des
Repos). Diese Datei haelt fest, was offen ist und was erledigt wurde.

## Uebersicht

| Nr. | Punkt | Status | Wer |
|---|---|---|---|
| 1 | Geraetetest UI und Hoerprobe CASE-004-B | offen | Nutzer, UI-Melder |
| 2 | W2 Lautstaerke weiterer Kanalpaare (Geraete ohne Hauptregler) | offen, wartet auf TestFlight | Audio-Melder, danach Entwicklung |
| 3 | Push des Branches | offen, erst nach Punkt 1 | Nutzer |
| 4 | Nit-Punkte aus den Audits | teils erledigt, Rest bewusst belassen | siehe Tabelle |
| 5 | Marketing-Grenzfaelle in `docs/v4.1/README.md` | Entscheidung offen | Nutzer |
| 6 | CHANGELOG und RELEASE_NOTES | Entwurf CHANGELOG liegt vor, RELEASE_NOTES bei Release | Release |
| 7 | Aufraeumliste lokaler Altdaten | offen, erst nach Push | Nutzer |
| 8 | Gepushte Altlasten | bekannt, nicht angefasst | Nutzer |

---

## 1. Geraetetest

Checkliste mit Sollwerten und Ergebnisfeldern: [`11-geraetetest-checkliste.md`](11-geraetetest-checkliste.md).
Kern: Pixelmasse am Mac des UI-Melders (Tahoe 26.7.3, Panel 638 px: Waveform 47 bis 685 px,
Cards 75 bis 657 px), Zustaende, Bedienungshilfen, Add-device-Menue, Hoerprobe CASE-004-B.
Bug 1b gilt erst nach dieser Pruefung als bestaetigt.

---

## 2. W2: Lautstaerke auf weiteren Kanalpaaren bei Geraeten mit Lautstaerke nur pro Kanal

### Worum es geht (einfach erklaert)

Seit dem Fix fuer CASE-004-B bekommt jedes Kanalpaar auf dem Standard-Ausgabegeraet den
Faktor 1.0, wenn das Geraet eine eigene Hardware-Lautstaerke hat. Die App verlaesst sich
dann darauf, dass die Hardware die Lautstaerke fuer das ganze Geraet regelt, also fuer
jedes Paar. Das stimmt, wenn das Geraet einen Hauptregler hat (Element 0,
`kAudioObjectPropertyElementMain`).

Manche Geraete haben aber keinen Hauptregler, sondern nur Regler pro Kanal. Dann sucht die
App ersatzweise den Regler von Kanal 1 und stellt Kanal 1 und 2 ein. Die Kanaele 3/4,
5/6 usw. werden von der Hardware dann vermutlich nicht leiser. Trotzdem bekommen diese
Paare in Software den Faktor 1.0, also gar keine Abschwaechung.

### Belegstellen im Code

| Stelle | Inhalt |
|---|---|
| `v4/AudioRouterKit/Sources/AudioRouterKit/FanOutEngine.swift:1442` | `computeSlotAppliesVol`: Faktor 1.0 fuer jeden Slot mit `uid == defaultOutputUID`, `channelOffset` wird ignoriert |
| `v4/AudioRouterKit/Sources/AudioRouterKit/FanOutEngine.swift:1415` | Kommentar: `kAudioDevicePropertyVolumeScalar` sei der "GERAETEWEITE" Pegel. Gilt nur fuer Element 0, nicht belegt fuer den Kanal-Fallback |
| `v4/AudioRouterKit/Sources/AudioRouterKit/VolumeTracker.swift:297-313` | `findVolumeElement`: erst Element 0, sonst Element 1 |
| `v4/AudioRouterKit/Sources/AudioRouterKit/VolumeTracker.swift:468-471` | Schreiben: bei Element 1 zusaetzlich Element 2, weitere Kanaele nicht |

### Fehlerszenario

1. Ein Audio-Interface hat Lautstaerke nur pro Kanal (kein Element 0).
2. Es ist das Standard-Ausgabegeraet, Paar 1/2 und Paar 3/4 (oder hoeher) sind aktiv.
3. Systemlautstaerke 20 %: Paar 1/2 wird von der Hardware leiser gestellt.
4. Paar 3/4 bekommt Faktor 1.0 und keine Hardware-Abschwaechung: es spielt voll.

Das ist die laute Fehlerrichtung (zu laut statt zu leise). Am Geraet ungeprueft, daher eine
Annahme.

### Geplanter Fix (noch nicht umgesetzt)

- Faktor 1.0 fuer Slots mit `channelOffset != 0` nur dann, wenn das gefundene
  Lautstaerke-Element das Haupt-Element `kAudioObjectPropertyElementMain` ist. Beim
  Kanal-Fallback bekommen weitere Paare wieder `vol` in Software.
- Dazu muss `VolumeTracker` das gefundene Element nach aussen geben (heute `private`).
- Kommentar `FanOutEngine.swift:1415` als Annahme kennzeichnen ("geraeteweit, sofern das
  Geraet Element 0 exponiert; fuer den Kanal-Fallback nicht belegt").
- Unit-Test fuer beide Faelle (Element 0 und Element 1).

### Testplan

Der Fix wird erst nach dem Beta-Test ueber TestFlight entschieden und umgesetzt. Nur der
Beta-Tester (Audio-Melder, CASE-004-B) hat das passende Geraet. Erst wenn sein Befund
vorliegt, ist klar, ob sein Interface Element 0 hat und ob W2 ihn betrifft.

Checkliste fuer den Tester:

- [ ] Geraet nennen lassen (Hersteller, Modell, Firmware, Anschluss).
- [ ] Optional: Ausgabe von Audio-MIDI-Setup, Reiter "Ausgang" (zeigt, ob es einen
      Hauptregler oder nur Kanalregler gibt).
- [ ] Systemlautstaerke 20 %: Paar 1/2 gegen Paar 3/4 und hoeher, gleich laut?
- [ ] Systemlautstaerke 50 %: derselbe Vergleich.
- [ ] Systemlautstaerke 100 %: derselbe Vergleich.
- [ ] Lautstaerketasten der Tastatur: werden alle Paare gleichmaessig leiser und lauter?
- [ ] Ergebnis mit Datum und Build-Nummer in der lokalen Fallakte festhalten.

---

## 3. Push-Entscheidung

- Der Branch `fix/tahoe-ui-v4.1.1` ist lokal, `origin/main` steht auf `82999c3`.
- Push erst, wenn die Fixes am Geraet bestaetigt sind (vor allem die UI-Fixes), und nur auf
  Anweisung des Nutzers.
- Nur einzeln per Refspec, vorher als Probelauf:
  `git push --dry-run origin refs/heads/fix/tahoe-ui-v4.1.1:refs/heads/fix/tahoe-ui-v4.1.1`
- Nie `--all`, `--mirror`, `--tags`, `--force`, `--follow-tags`. Die lokalen Tags v3.4.0 und
  v3.4.2 weichen von GitHub ab; `--all` wuerde weitere lokale Branches veroeffentlichen.
- `fix/case-004-multi-pair-offset` ist im Branch enthalten und muss nicht separat gepusht werden.

---

## 4. Nit-Punkte aus den Audits (Stand)

| Punkt | Quelle | Status |
|---|---|---|
| N1 Tests der Support-Pille teils tautologisch, App-Code selbst nicht getestet | `09` | bewusst belassen (Begruendung `EngineController`) |
| N2 "0 Warnungen" ungenau, Clean-Build zeigt vorbestehende Warnung `FanOutEngine.swift:514` | `09` | bekannt, nicht Teil von v4.1.1 |
| N3 Veraltete Aussage "noch nicht gepusht" in `docs/v4.1/README.md` | `09`, `05` CR6 | erledigt (07.12.2026), durch `git ls-remote` und `git merge-base --is-ancestor` belegt |
| N4 Pseudonym schwach (Vorname in Branchname, Kommentaren, Nachrichten) | `09` | erledigt: Branch umbenannt, Historie und Kommentare bereinigt (06./07.12.2026, `99003c1`) |
| N5 `.serena/` ungetrackt, nicht ignoriert | `09` | offen, Nutzerentscheid (Eintrag in `.gitignore`); bis dahin nur benannte Dateien adden |
| N6 Kommentar `DeviceCardView.swift:399-401` laenger als noetig | `09` | kosmetisch, belassen |
| N7 Neue Dateien beim Commit mitnehmen | `09` | erledigt, `PanelLayout.swift` und `PanelLayoutTests.swift` in `f34ecd2` |
| CR9 "widerlegt" ohne Messung in `v4/ARCHITECTURE.md` | `05` | erledigt (07.12.2026), als Nutzermeldung plus offene Hoerprobe formuliert, W2 verlinkt |
| Selbst-Audit N1 bis N8 (Paddings, doppelte Messung, Nachbildung in Tests u.a.) | `04` | bewusst belassen, Begruendung in `04` |
| Offen-Liste 1 bis 4 der Selbst-Pruefung 2 (Namen in Audio-Code, Historie, Branchname, README) | `08` | erledigt durch Historien-Bereinigung, `99003c1` und N3 |

---

## 5. Marketing-Grenzfaelle in `docs/v4.1/README.md` (Nutzerentscheid)

Projektregel: keine Kampagnen-Details in oeffentlichen Dateien. Die folgenden Stellen wurden NICHT
geaendert, nur festgehalten:

- Tracking-Ereignisliste im Abschnitt "Landing Page E1-E8 Redesign" (ca. :225).
- Pfad `docs/marketing/video-v2/...` im Abschnitt "Erklaervideo auf Full HD 1080p" (ca. :234).
- Zeile "Buffer-Kampagne: 11 Posts ..." (ca. :209, schon committet und gepusht in `f7cb494`).

Optionen: kuerzen, in eine gitignorierte Datei verschieben oder belassen. Der fruehere Marketing-Block wurde
bereits entfernt (Audit-Fix B, `07-audit-fixes-log.md`).

---

## 6. CHANGELOG und RELEASE_NOTES

- `CHANGELOG.md`: Abschnitt `[4.1.1], unreleased` als Entwurf angelegt (07.12.2026), Konvention
  wie beim vorbereiteten Eintrag 3.4.5. Bei Release datieren und gegen das Ergebnis des
  Geraetetests pruefen (Aussagen zu Bug 1a, 1b und CASE-004-B sind noch nicht am Geraet belegt).
- `RELEASE_NOTES.md`: kein Entwurf; nach bisheriger Praxis entsteht der Abschnitt mit dem Release.
  Gehoert zur Release-Vorbereitung.
- Kein Versionsbump bisher (Build 11 auf 12 und Version 4.1.1 erst in `release/4.1.1`).

---

## 7. Aufraeumliste fuer lokale Altdaten

Erst NACH erfolgreichem Push und einigen stabilen Tagen. Betrifft nur lokale Daten (nie gepusht),
die noch Klarnamen enthalten. Reihenfolge laut Pruefprotokoll der Historien-Bereinigung:

1. Push ausfuehren, danach `git ls-remote origin` pruefen.
2. `git reflog expire --expire=now --expire-unreachable=now --all` und `git gc --prune=now`;
   danach darf das alte Spitzen-Objekt nicht mehr auffindbar sein.
3. Leeren Ordner `.git/refs/arn-rewrite` entfernen.
4. Arbeitsordner der Bereinigung ausserhalb des Repos loeschen (Backup-Bundle, Kopien,
   Suchbegriffe, Regeln, Funde).
5. `v4/AudioRouterKit/.build` loeschen (wird neu gebaut).
6. Ueber die Patchdateien der Zwischenstaende (liegen ausserhalb des Repos) entscheiden:
   behalten mit `chmod 600` oder loeschen.
7. Time Machine: Sicherungen mit dem alten Repo-Stand (01. bis 07.12.2026) bewusst akzeptieren
   oder gezielt loeschen.
8. Optional `.serena/` in `.gitignore` (siehe N5).

---

## 8. Gepushte Altlasten (bekannt, nicht angefasst)

Diese Daten sind bereits auf GitHub und wurden bewusst nicht veraendert (ein Umschreiben waere ein
Force-Push und nur per Nutzerentscheid moeglich):

- Der oeffentliche Forums-Handle des Forenkontakts (kein Klarname) in mehreren gepushten Diffs und Commit-Nachrichten.
- Der Handle eines Kontakts auf X (X-Kontakt) in gepushter Doku.
- Der Vorname eines Support-Kontakts in `docs/v4.1/13-doc-inventory.md` (Commit `189b6d8`, entfernt in `b237cf0`).
