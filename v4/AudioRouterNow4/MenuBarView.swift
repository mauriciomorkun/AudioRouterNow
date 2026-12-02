//
//  MenuBarView.swift
//  AudioRouterNow4
//
//  Phase 3 (UI-Layer, Konzept 4B "Fusion Prominent Wave + Accordion Expand"):
//  Container-View, animierter Wellen-Header, Status-Bar, Volume-Slider,
//  Accordion-Geräteliste, State-Button und Footer.
//
//  Copyright 2026 Mauricio Moraïs da Cunha. Apache License 2.0.
//

import SwiftUI
import AudioRouterKit

/// Wurzel-View des Menu-Bar-Panels (Konzept 4B „Fusion Prominent Wave +
/// Accordion Expand").
///
/// Komponiert von oben nach unten: animierter Wellen-Header, Status-Bar,
/// optionale TCC-/Fehler-Hinweise, Volume-Slider (nur aktiv), Accordion-
/// Geräteliste sowie Start/Stop-Button und Footer. Die effektive UI-Phase wird
/// aus `controller.status` + `controller.isStarting` zu einem ``ARNUIState``
/// verdichtet und steuert, welche Sektionen erscheinen.
///
/// - Note: `.fixedSize(…vertical: true)` ist notwendig, weil ein
///   `MenuBarExtra(.window)`-Panel sonst keine korrekte Inhaltshöhe erhält.
struct MenuBarView: View {

    /// Der geteilte Engine-Controller (injiziert von ``AudioRouterNowApp``).
    @EnvironmentObject var controller: EngineController

    var body: some View {
        let ui = ARNUIState(status: controller.status, isStarting: controller.isStarting)
        VStack(alignment: .leading, spacing: 0) {

            // ── Wellen-Header ────────────────────────────────────────────
            WaveHeaderView(state: ui, clock: controller.waveClock)

            // ── Status-Bar ───────────────────────────────────────────────
            statusBar(ui)

            // ── Grosser Start/Stop-Knopf oben (C2) ───────────────────────
            // Der breite Routing-Knopf (frueher im Footer) sitzt jetzt direkt unter
            // der Statuszeile, ausserhalb des ScrollViews. So ist er bei langer
            // Geraeteliste immer sichtbar und erhaelt im Tab-Fokus frueh die Reihe
            // (der Tab-Weg war der Workaround fuer die betroffenen Nutzer). Gleiche
            // Optik und gleiche Aktion wie bisher (`RoutingButton`); die kompakte
            // Pille steht zusaetzlich im Footer.
            RoutingButton(state: ui)
                .padding(.horizontal, 14)
                .padding(.top, 2)
                .padding(.bottom, 8)

            // ── TCC-Warnung (unverändert übernommen) ─────────────────────
            if controller.isSuspectedTCCDenied {
                tccWarningSection
                    .padding(.horizontal, 14)
                    .padding(.bottom, 8)
            }

            // ── Fehler (unverändert übernommen) ──────────────────────────
            if case .error(let e) = controller.status {
                errorSection(e)
                    .padding(.horizontal, 14)
                    .padding(.bottom, 8)
            }

            // ── Ausgabenlimit-Meldung (NT-D5) ────────────────────────────
            if let notice = controller.outputLimitNotice {
                limitNoticeSection(notice)
                    .padding(.horizontal, 14)
                    .padding(.bottom, 8)
            }

            // ── Volume-Slider (nur ACTIVE) ───────────────────────────────
            if ui == .active {
                VolumeRow()
                    .padding(.horizontal, 14)
                    .padding(.vertical, 6)
                Divider()
            }

            // ── Geräteliste (IDLE: Auswahl-Checkboxen · ACTIVE: Accordion) ─
            // P1: In einen ScrollView gekapselt, damit lange Listen (BlackHole
            // 64ch + Interface = 45+ Zeilen) das Panel nicht ueber den Bildschirm
            // hinaus wachsen lassen. `maxHeight: 400` deckelt die Hoehe, wodurch
            // das `.fixedSize(vertical: true)` am Root-VStack wieder eine endliche
            // ideale Hoehe berechnen kann (Header + Status-Bar + min(Inhalt, 400)
            // + Divider + Footer). Footer bleibt BEWUSST ausserhalb des ScrollViews.
            ScrollView(.vertical) {
                deviceListSection(ui)
            }
            .frame(maxHeight: 400)
            // Scroller ausblenden: der Overlay-Scroller lag rechts innerhalb der
            // ScrollView-Bounds und verdeckte die rechten 14 pt Padding, während
            // links die vollen 14 pt sichtbar blieben. Das wirkte asymmetrisch
            // eingerückt (UI-Melder, Tahoe 26.7.3). Der Overlay-Scroller reserviert
            // keine Layoutbreite; Ausblenden stellt die Symmetrie her, Scrollen
            // per Trackpad/Rad bleibt möglich. ScrollView-Bounds, maxHeight und
            // der Footer außerhalb des ScrollViews bleiben unverändert.
            // `.never` statt `.hidden`: `.hidden` kann auf Tahoe in bestimmten
            // Situationen den Indikator noch zeigen, `.never` unterdrueckt ihn absolut.
            .scrollIndicators(.never)
            // Trailing-Inset neutralisieren: `.scrollIndicators(.never)` versteckt
            // auf Tahoe nur die Sichtbarkeit des Scrollers, entfernt aber nicht den
            // Platz, den die ScrollView fuer ihn am rechten Rand reserviert. Dieser
            // Inset schob den gesamten Inhalt nach links (rechts breiter als links,
            // UI-Melder, Tahoe 26.7.3). `.contentMargins` setzt den reservierten Rand
            // auf 0, ohne das eigene `.padding(.horizontal, 14)` der Zeilen anzutasten.
            .contentMargins(.trailing, 0, for: .scrollContent)
            .contentMargins(.leading, 0, for: .scrollContent)

            Divider()

            // ── Footer (C3) ──────────────────────────────────────────────
            // Der grosse Start/Stop-Knopf sitzt oben (siehe oben) und ist der
            // einzige Start/Stop-Knopf. Die frueher hier stehende kompakte Pille
            // ist entfernt (C3); der Footer traegt die aufgeraeumten Elemente in
            // einer Reihe: Launch at Login, Support (als Mint-Pille), Lock,
            // Exclusive, Bug und Quit. Keine weitere Funktion entfernt. Die
            // Hover-Erklaerungen sind eigene SwiftUI-Bubbles (kein `.help`), siehe
            // `FooterRow`.
            FooterRow()
                .padding(14)
        }
        .frame(width: 320)
        // Bug-Fix: MenuBarExtra(.window)-Panel erhält sonst keine korrekte
        // Inhaltshöhe, fixedSize erzwingt die ideale vertikale Größe.
        .fixedSize(horizontal: false, vertical: true)
        .onAppear {
            // W5: SMAppService-Status bei jedem Öffnen neu spiegeln
            // (Onboarding registriert direkt; User kann in Systemeinstellungen entfernen).
            controller.refreshLaunchAtLoginStatus()
            // Geräteliste beim Öffnen sofort auffrischen, statt bis zum nächsten
            // Durchlauf des 3-Sekunden-Polls unten zu warten.
            controller.refreshAvailableDevices()
        }
        .task {
            controller.refreshAvailableDevices()
            while !Task.isCancelled {
                try? await Task.sleep(nanoseconds: 3_000_000_000)
                // CASE-003, Anmerkung: dieser .task überlebt das Schliessen des
                // Panels, der View-Baum wird nicht abgebaut. Die Enumeration läuft
                // also auch dann alle 3 s, wenn niemand hinsieht. Ein Gate darauf
                // gab es in einer Zwischenfassung, es hing an der Sichtbarkeit des
                // Panel-Fensters und wurde wieder entfernt: diese liess sich weder
                // über den Key-Status noch über occlusionState zuverlässig
                // bestimmen, und ein Gate, das fälschlich sperrt, friert die
                // Geräteliste ein. Alle 3 s zu enumerieren ist der geringere
                // Schaden und entspricht dem Verhalten von 4.0.0.
                controller.refreshAvailableDevices()
            }
        }
    }

    // MARK: Geräteliste

    /// IDLE/ERROR: alle verfügbaren Geräte als togglebare Checkbox-Zeilen
    /// (plus nicht mehr verbundene, aber noch konfigurierte Geräte, 
    /// damit stale Configs entfernbar bleiben).
    /// STARTING/ACTIVE: laufende Outputs als Accordion-Cards + AddDeviceRow.
    @ViewBuilder
    private func deviceListSection(_ ui: ARNUIState) -> some View {
        VStack(spacing: 8) {
            switch ui {
            case .idle, .error:
                ForEach(controller.availableDevices, id: \.uid) { device in
                    DeviceSelectionRow(
                        uid: device.uid,
                        name: device.name,
                        channelCount: device.channelCount)
                }
                // Konfigurierte, aber aktuell getrennte Geräte weiterhin
                // anzeigen, damit sie abgewählt werden können.
                ForEach(staleConfigs, id: \.self) { cfg in
                    DeviceCardView(state: ui, config: cfg)
                }
            case .starting, .active:
                ForEach(controller.outputConfigs, id: \.self) { cfg in
                    DeviceCardView(state: ui, config: cfg)
                }
                AddDeviceRow()
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
    }

    /// Ausgewählte Outputs, deren Gerät gerade nicht verbunden ist.
    private var staleConfigs: [OutputConfig] {
        controller.outputConfigs.filter { cfg in
            !controller.availableDevices.contains { $0.uid == cfg.uid }
        }
    }

    // MARK: Status-Bar (inline, §4.4)

    /// Status-Zeile: Puls-Punkt (Farbe/Animation je Phase) + Text; im Aktiv-
    /// Zustand zusätzlich der monospaced Callback-Zähler.
    private func statusBar(_ ui: ARNUIState) -> some View {
        // C2: Der Start/Stop-Knopf ist jetzt der grosse Knopf direkt oberhalb
        // (siehe `body`, Abschnitt "Grosser Start/Stop-Knopf oben"). Die Statuszeile
        // zeigt nur noch Punkt, Status-Text und (aktiv) die Callback-Anzeige. Die
        // kompakte Pille sitzt im Footer (`FooterRow`). Der grosse Knopf liegt wie
        // die Statuszeile ausserhalb des ScrollViews und ist damit auch bei langer
        // Geraeteliste immer sichtbar (das war der Grund fuer den oberen Knopf).
        HStack(spacing: 7) {
            PulsingDot(color: dotColor(ui), pulsing: ui == .active || ui == .starting)
            Text(statusText(ui))
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(.secondary)
            Spacer()
            if ui == .active {
                Text("CBs \(controller.totalCallbacks)")
                    .font(.system(size: 10, design: .monospaced))
                    .foregroundStyle(.tertiary)
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 8)
    }

    /// Farbe des Status-Punkts je Phase (aktiv: mint bei Audio, sonst gelb).
    private func dotColor(_ ui: ARNUIState) -> Color {
        switch ui {
        case .idle:     return ARNColor.statusDotIdle
        case .starting: return ARNColor.accent
        case .active:   return controller.hasReceivedAudio ? ARNColor.accent : .yellow
        case .error:    return .red
        }
    }

    /// Lokalisierter Status-Text je Phase (inkl. Geräte-Zählung im Aktiv-Zustand).
    private func statusText(_ ui: ARNUIState) -> String {
        switch ui {
        case .idle:     return "No routing active"
        case .starting: return "Connecting devices…"
        case .active:
            let n = controller.outputConfigs.count
            return controller.hasReceivedAudio
                ? "Routing → \(n) device\(n == 1 ? "" : "s")"
                : "Waiting for audio…"
        case .error:    return "Error"
        }
    }

    // MARK: TCC-Warnung (unverändert aus dem Ist-Stand)

    private var tccWarningSection: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(alignment: .top, spacing: 6) {
                Image(systemName: "exclamationmark.triangle.fill")
                    .foregroundStyle(.orange)
                    .font(.caption)
                Text("System Audio Recording permission missing")
                    .font(.caption)
                    .foregroundStyle(.orange)
            }
            Text("Either grant permission in System Settings, or the current source plays DRM-protected content (Apple Music, Netflix, TV+). macOS does not expose DRM audio to any app.")
                .font(.caption2)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
            Button("Open System Settings →") {
                controller.openTCCSettings()
            }
            .font(.caption)
        }
    }

    // MARK: Fehler (unverändert aus dem Ist-Stand)

    @ViewBuilder
    private func errorSection(_ error: RouterError) -> some View {
        HStack(alignment: .top, spacing: 6) {
            Image(systemName: "xmark.circle.fill")
                .foregroundStyle(.red)
                .font(.caption)
            Text(error.localizedDescription)
                .font(.caption)
                .foregroundStyle(.red)
                .lineLimit(3)
        }
    }

    // MARK: Ausgabenlimit-Meldung (NT-D5)

    @ViewBuilder
    private func limitNoticeSection(_ text: String) -> some View {
        HStack(alignment: .top, spacing: 6) {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundStyle(.orange)
                .font(.caption)
            Text(text)
                .font(.caption)
                .foregroundStyle(.orange)
                .lineLimit(3)
        }
    }
}
