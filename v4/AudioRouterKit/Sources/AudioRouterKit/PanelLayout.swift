//
//  PanelLayout.swift
//  AudioRouterKit
//
//  Bug 1b (v4.1.1): Layout-Bausteine des Menu-Bar-Panels, die ohne App-
//  Bootstrap testbar sein muessen. Sie liegen bewusst im Paket (einziges
//  Test-Target des Projekts, gleiche Begruendung wie `FooterTips` und
//  `WaveformGeometry`). Sie kennen weder Controller noch Texte der App: die
//  Knoepfe kommen als Slots aus `FooterRow` (App-Target).
//
//  Hintergrund: Der Footer meldete frueher eine Idealbreite ueber den 292 pt,
//  die ihm im 320-pt-Panel zustehen. Der Root-VStack wurde dadurch breiter als
//  das Panel und `.frame(width: 320)` zentrierte ihn, aller Inhalt rutschte nach
//  links. Plan und Messungen: docs/v4.1.1/02-plan-footer-layout.md.
//
//  Copyright 2026 Mauricio Moraïs da Cunha. Apache License 2.0.
//

import SwiftUI

// MARK: - PanelMetrics

/// Feste Masse des Menu-Bar-Panels (eine Quelle der Wahrheit).
public enum PanelMetrics {
    /// Breite des Panels in pt.
    public static let width: CGFloat = 320
    /// Seitlicher Innenabstand der Panel-Inhalte in pt.
    public static let contentInset: CGFloat = 14
    /// Breite, die Inhalten mit seitlichem Innenabstand zusteht (292 pt).
    public static var contentWidth: CGFloat { width - 2 * contentInset }
}

// MARK: - PanelColumn

/// Senkrechte Spalte mit fester Breite, Ersatz fuer
/// `VStack(alignment: .leading, spacing: 0)` plus `.frame(width:)`.
///
/// Unterschied zum VStack: Die Spalte ist immer genau ``width`` breit, auch wenn
/// ein Kind breiter meldet. Ein zu breites Kind ragt nach rechts hinaus, die
/// Geschwister bleiben an ihrer Stelle. Beim VStack wurde der ganze Stapel so
/// breit wie das breiteste Kind und `.frame(width:)` zentrierte ihn, wodurch
/// ALLE Kinder nach links rutschten (Bug 1b).
///
/// Hoehe: intrinsisch. Jedes Kind bekommt `width x nil` vorgeschlagen, also
/// genau das, was der VStack unter `.fixedSize(horizontal: false, vertical: true)`
/// vorschlug; die Spaltenhoehe ist die Summe. Eine ScrollView mit
/// `.frame(maxHeight:)` meldet damit wie bisher min(Inhalt, maxHeight). Eine von
/// aussen vorgeschlagene Hoehe wird bewusst nicht verteilt (wie beim bisherigen
/// `fixedSize`), damit die Fensterhoehe des Panels unveraendert aus dem Inhalt
/// folgt. Kein `sizeThatFits(.unspecified)` auf den Kindern: die Breite ist
/// immer vorgegeben.
///
/// Abstand zwischen Kindern: 0 (wie `VStack(spacing: 0)`). Ausrichtung: links.
public struct PanelColumn: Layout {
    /// Feste Breite der Spalte.
    public let width: CGFloat

    public init(width: CGFloat = PanelMetrics.width) {
        self.width = width
    }

    /// Vorschlag an jedes Kind: feste Breite, Hoehe nach Bedarf.
    private var childProposal: ProposedViewSize {
        ProposedViewSize(width: width, height: nil)
    }

    public func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews,
                             cache: inout ()) -> CGSize {
        let height = subviews.reduce(CGFloat.zero) { sum, subview in
            sum + subview.sizeThatFits(childProposal).height
        }
        return CGSize(width: width, height: height)
    }

    public func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize,
                              subviews: Subviews, cache: inout ()) {
        var y = bounds.minY
        for subview in subviews {
            let height = subview.sizeThatFits(childProposal).height
            // Konkrete Hoehe beim Platzieren, damit z.B. die ScrollView genau
            // die gemessene Hoehe erhaelt.
            subview.place(at: CGPoint(x: bounds.minX, y: y),
                          anchor: .topLeading,
                          proposal: ProposedViewSize(width: width, height: height))
            y += height
        }
    }
}

// MARK: - FooterRowStyle

/// Abstaende einer einzeiligen Footer-Reihe.
public struct FooterRowStyle: Sendable, Equatable {
    /// Abstand zwischen den Elementen der Reihe.
    public let spacing: CGFloat
    /// Mindestlaenge des flexiblen Abstands zwischen Support und Icon-Gruppe.
    public let spacerMinLength: CGFloat

    public init(spacing: CGFloat, spacerMinLength: CGFloat) {
        self.spacing = spacing
        self.spacerMinLength = spacerMinLength
    }

    /// Normale Reihe (C3). Idealbreite bei Standardschrift ca. 288 pt
    /// (gemessen, Nachbildung), also innerhalb von 292 pt. Ein Abstand von 10 pt
    /// (Stand 4.1) ergab ca. 312 pt und haette nie gepasst.
    public static let regular = FooterRowStyle(spacing: 6, spacerMinLength: 4)

    /// Engere Reihe fuer etwas groessere Metrik (ca. 14 pt schmaler als `regular`).
    public static let compact = FooterRowStyle(spacing: 4, spacerMinLength: 2)

    /// Vertikaler Abstand zwischen den beiden Reihen der Zwei-Reihen-Variante.
    public static let rowGap: CGFloat = 6
}

// MARK: - WidthReservingStack

/// Zeigt `content` und reserviert dabei die Breite (und Hoehe) der breitesten
/// Variante aus `reserve`. Die Reserve-Varianten liegen unsichtbar im selben
/// ZStack (`.hidden()`, fuer VoiceOver ausgeblendet), der sichtbare Inhalt
/// steht zentriert darueber.
///
/// Zweck (v4.1.1, Audit N9/CR1): Die Support-Pille wechselt zwischen "Support"
/// und "Close". Ohne feste Breite aendert sich dabei die Idealbreite der
/// Footer-Reihe, und ``FooterArrangement`` kann nahe einer Schwelle die
/// Anordnung unter dem Zeiger wechseln. Da alle Varianten gemessen werden,
/// bestimmt automatisch das breitere Wort die Breite, auch bei einer kuenftigen
/// Lokalisierung; kein Wort ist fest eingetragen.
public struct WidthReservingStack<Content: View, Reserve: View>: View {
    private let content: Content
    private let reserve: Reserve

    /// - Parameters:
    ///   - content: sichtbarer Inhalt.
    ///   - reserve: alle Varianten, deren Breite reserviert werden soll
    ///     (typisch alle Zustaende des Inhalts, auch der sichtbare).
    public init(@ViewBuilder content: () -> Content,
                @ViewBuilder reserving reserve: () -> Reserve) {
        self.content = content()
        self.reserve = reserve()
    }

    public var body: some View {
        ZStack {
            ZStack { reserve }
                .hidden()
                .accessibilityHidden(true)
            content
        }
    }
}

// MARK: - FooterArrangement

/// Ordnet die Footer-Elemente an und waehlt per `ViewThatFits` die erste
/// Variante, deren Idealbreite in die vorgeschlagene Breite passt:
///
/// - A: eine Reihe, ``FooterRowStyle/regular`` (die C3-Reihe).
/// - B: eine Reihe, ``FooterRowStyle/compact``.
/// - C: zwei Reihen. Oben Launch at Login links und Support rechts, unten die
///   Icon-Gruppe und Quit rechtsbuendig. Passt auch C nicht, bekommt C den
///   Vorschlag trotzdem; dann schrumpft der Launch-Slot (in `FooterRow`
///   schrumpffaehig per `minimumScaleFactor`).
///
/// Reihenfolge der Elemente (auch fuer VoiceOver) ist in allen Varianten
/// gleich: Launch, Support, Icons, Quit. Support und Quit tragen die hoehere
/// Layout-Prioritaet, der Launch-Slot die niedrige (Standard).
///
/// Der Container setzt nur Struktur, Abstaende und Prioritaeten. Text-Verhalten
/// (Zeilenlimit, Skalierung, `fixedSize`), Hover und Accessibility liegen an
/// den Slots selbst.
public struct FooterArrangement<Launch: View, Support: View, Icons: View, Quit: View>: View {
    private let launch: Launch
    private let support: Support
    private let icons: Icons
    private let quit: Quit

    /// - Parameters:
    ///   - launch: Launch-at-Login-Toggle (schrumpffaehig).
    ///   - support: Support-Pille.
    ///   - icons: Icon-Knoepfe (mehrere Views, werden einzeln angeordnet).
    ///   - quit: Quit-Knopf.
    public init(
        @ViewBuilder launch: () -> Launch,
        @ViewBuilder support: () -> Support,
        @ViewBuilder icons: () -> Icons,
        @ViewBuilder quit: () -> Quit
    ) {
        self.launch = launch()
        self.support = support()
        self.icons = icons()
        self.quit = quit()
    }

    public var body: some View {
        ViewThatFits(in: .horizontal) {
            singleRow(.regular)
            singleRow(.compact)
            twoRows
        }
    }

    /// Einzeilige Reihe mit den Abstaenden aus `style`.
    private func singleRow(_ style: FooterRowStyle) -> some View {
        HStack(spacing: style.spacing) {
            launch
            support.layoutPriority(1)
            Spacer(minLength: style.spacerMinLength)
            icons
            quit.layoutPriority(1)
        }
        .frame(maxWidth: .infinity)
    }

    /// Zwei Reihen: oben Launch und Support, unten Icons und Quit rechtsbuendig.
    private var twoRows: some View {
        let style = FooterRowStyle.regular
        return VStack(alignment: .leading, spacing: FooterRowStyle.rowGap) {
            HStack(spacing: style.spacing) {
                launch
                Spacer(minLength: style.spacerMinLength)
                support.layoutPriority(1)
            }
            HStack(spacing: style.spacing) {
                Spacer(minLength: style.spacerMinLength)
                icons
                quit.layoutPriority(1)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
