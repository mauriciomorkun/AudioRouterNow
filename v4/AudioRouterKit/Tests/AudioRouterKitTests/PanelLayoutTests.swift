//
//  PanelLayoutTests.swift
//  AudioRouterKitTests
//
//  Bug 1b (v4.1.1): Regressionstests fuer die Panel-Layout-Bausteine
//  (`FooterArrangement`, `PanelColumn`, seit dem Audit-Fix D auch
//  `WidthReservingStack` an der Support-Pille). Gemessen wird mit echten AppKit-
//  gestuetzten Steuerelementen in einem `NSHostingController` bzw. per
//  Pixelmessung an `ImageRenderer`-Bildern, nicht mit Schaetzwerten.
//
//  Die Slots sind eine Nachbildung von `FooterRow` (App-Target,
//  RoutingControls.swift): gleiche Steuerelemente, Schriftgroessen, Abstaende,
//  Prioritaeten und Text-Verhalten. Wird `FooterRow` geaendert, diese
//  Nachbildung mitziehen. Plan: docs/v4.1.1/02-plan-footer-layout.md.
//

import AppKit
import SwiftUI
import Testing
@testable import AudioRouterKit

/// Breite, die dem Footer im 320-pt-Panel zusteht (320 - 2 x 14 = 292).
private let footerBudget: CGFloat = PanelMetrics.contentWidth
/// Toleranz fuer Rundung der Layout-Engine (Pixelraster).
private let tolerance: CGFloat = 0.5

/// Nachbildung des Inhalts der Support-Pille (`FooterRow.supportPillContent`):
/// Icon plus Wort, `open` = Tip Jar offen. `closeWord` erlaubt einen
/// Lokalisierungsfall mit laengerem Wort.
@MainActor
private func supportPillContent(open: Bool, fontSize: CGFloat = 11,
                                closeWord: String = "Close") -> some View {
    HStack(spacing: 4) {
        Image(systemName: open ? "xmark" : "heart.fill")
            .font(.system(size: fontSize - 1, weight: .semibold))
        Text(verbatim: open ? closeWord : "Support")
            .font(.system(size: fontSize, weight: .medium))
            .lineLimit(1)
            .fixedSize(horizontal: true, vertical: false)
    }
}

/// Nachbildung der Support-Pille aus `FooterRow`. `reserved` = mit
/// ``WidthReservingStack`` wie in der App (v4.1.1); `false` = Stand vor v4.1.1
/// (Gegenprobe).
@MainActor
private func supportPill(open: Bool, reserved: Bool = true, fontSize: CGFloat = 11,
                         closeWord: String = "Close") -> some View {
    Button {} label: {
        Group {
            if reserved {
                WidthReservingStack {
                    supportPillContent(open: open, fontSize: fontSize, closeWord: closeWord)
                } reserving: {
                    supportPillContent(open: false, fontSize: fontSize, closeWord: closeWord)
                    supportPillContent(open: true, fontSize: fontSize, closeWord: closeWord)
                }
            } else {
                supportPillContent(open: open, fontSize: fontSize, closeWord: closeWord)
            }
        }
        .padding(.horizontal, 8)
        .frame(minHeight: 22)
        .background(Capsule().fill(Color.green.opacity(0.1)))
    }
    .buttonStyle(.plain)
}

/// Nachbildung der Footer-Slots aus `FooterRow`. `fontSize` simuliert
/// groessere Schrift (Standard 11 pt wie in der App, Icons 1 pt groesser).
/// `tipJarOpen` schaltet die Support-Pille auf "Close".
@MainActor
private func footer(fontSize: CGFloat = 11, tipJarOpen: Bool = false) -> some View {
    FooterArrangement {
        Toggle("Launch at Login", isOn: .constant(true))
            .toggleStyle(.checkbox).font(.system(size: fontSize))
            .lineLimit(1)
            .minimumScaleFactor(0.75)
    } support: {
        supportPill(open: tipJarOpen, fontSize: fontSize)
    } icons: {
        Button {} label: { Image(systemName: "lock.open").font(.system(size: fontSize + 1)) }
            .buttonStyle(.plain)
        Button {} label: { Image(systemName: "speaker.slash.circle").font(.system(size: fontSize + 1)) }
            .buttonStyle(.plain)
        Button {} label: { Image(systemName: "ladybug").font(.system(size: fontSize + 1)) }
            .buttonStyle(.plain)
    } quit: {
        Button("Quit") {}
            .buttonStyle(.plain).font(.system(size: fontSize))
            .lineLimit(1)
            .fixedSize(horizontal: true, vertical: false)
    }
}

/// Groesse, die eine View bei vorgeschlagener Breite meldet (Hoehe frei).
@MainActor
private func reportedSize(_ view: some View, width: CGFloat) -> CGSize {
    _ = NSApplication.shared
    let host = NSHostingController(rootView: view)
    return host.sizeThatFits(in: CGSize(width: width, height: 10_000))
}

@Suite("PanelLayout: FooterArrangement")
@MainActor
struct FooterArrangementTests {

    /// Hoehe einer einzelnen Reihe bei Standardschrift (reichlich Platz,
    /// also sicher Variante A).
    private var singleRowHeight: CGFloat {
        reportedSize(footer(), width: 10_000).height
    }

    @Test("Standardschrift: eine Reihe, Breite innerhalb von 292 pt")
    func defaultFitsOneRow() {
        let size = reportedSize(footer(), width: footerBudget)
        #expect(size.width <= footerBudget + tolerance)
        #expect(abs(size.height - singleRowHeight) <= tolerance,
                "Bei Standardschrift muss die einzeilige Variante gewaehlt werden")
    }

    @Test("Idealbreite der einzeiligen Variante bei Standardschrift hoechstens 292 pt")
    func idealWidthOfRegularRowFitsBudget() {
        _ = NSApplication.shared
        let ideal = NSHostingView(rootView: footer().fixedSize()).fittingSize
        #expect(ideal.width <= footerBudget + tolerance)
        #expect(abs(ideal.height - singleRowHeight) <= tolerance)
    }

    @Test("Gemeldete Breite ueberschreitet nie den Vorschlag",
          arguments: [CGFloat(11), 13, 15, 18, 22])
    func neverWiderThanProposal(fontSize: CGFloat) {
        for width in [footerBudget, 260, 220, 180] {
            let size = reportedSize(footer(fontSize: fontSize), width: width)
            #expect(size.width <= width + tolerance,
                    "Schrift \(fontSize) pt, Vorschlag \(width) pt: gemeldet \(size.width) pt")
        }
    }

    @Test("Grosse Schrift: Ausweichen auf zwei Reihen")
    func largeFontUsesTwoRows() {
        let size = reportedSize(footer(fontSize: 18), width: footerBudget)
        #expect(size.width <= footerBudget + tolerance)
        #expect(size.height > singleRowHeight * 1.5,
                "Erwartet zwei Reihen, gemeldete Hoehe \(size.height) pt")
    }
}

// MARK: - Support-Pille (WidthReservingStack)

/// Idealbreite einer View (ohne Vorschlag).
@MainActor
private func idealWidth(_ view: some View) -> CGFloat {
    _ = NSApplication.shared
    return NSHostingView(rootView: view.fixedSize()).fittingSize.width
}

@Suite("PanelLayout: Support-Pille mit stabiler Breite")
@MainActor
struct SupportPillWidthTests {

    @Test("Pille ist offen und geschlossen gleich breit, Breite der breiteren Variante",
          arguments: [CGFloat(11), 13, 15])
    func sameWidthInBothStates(fontSize: CGFloat) {
        let closed = idealWidth(supportPill(open: false, fontSize: fontSize))
        let open = idealWidth(supportPill(open: true, fontSize: fontSize))
        #expect(closed == open, "Schrift \(fontSize) pt: Support \(closed) pt, Close \(open) pt")
        let widest = max(idealWidth(supportPill(open: false, reserved: false, fontSize: fontSize)),
                         idealWidth(supportPill(open: true, reserved: false, fontSize: fontSize)))
        #expect(abs(closed - widest) <= tolerance,
                "Reservierte Breite \(closed) pt, breiteste Variante \(widest) pt")
    }

    @Test("Gegenprobe: ohne Breitenhalter sind die Zustaende verschieden breit")
    func withoutReservationWidthsDiffer() {
        let closed = idealWidth(supportPill(open: false, reserved: false))
        let open = idealWidth(supportPill(open: true, reserved: false))
        #expect(abs(closed - open) > 1,
                "Erwartet unterschiedliche Breiten, gemessen \(closed) und \(open) pt")
    }

    @Test("Lokalisierung: das laengere Wort bestimmt die Breite, nicht fest 'Support'")
    func longerLocalizedWordWins() {
        let word = "Unterstuetzung schliessen"
        let closed = idealWidth(supportPill(open: false, closeWord: word))
        let open = idealWidth(supportPill(open: true, closeWord: word))
        let openPlain = idealWidth(supportPill(open: true, reserved: false, closeWord: word))
        let closedPlain = idealWidth(supportPill(open: false, reserved: false, closeWord: word))
        #expect(openPlain > closedPlain, "Vorbedingung: Lokalisierungswort ist laenger")
        #expect(closed == open)
        #expect(abs(closed - openPlain) <= tolerance)
    }

    @Test("Footer waehlt offen und geschlossen dieselbe Anordnung",
          arguments: [CGFloat(11), 12, 12.5, 13, 15, 18])
    func footerArrangementIndependentOfTipJar(fontSize: CGFloat) {
        for width in [footerBudget, 260, 220] {
            let closed = reportedSize(footer(fontSize: fontSize, tipJarOpen: false), width: width)
            let open = reportedSize(footer(fontSize: fontSize, tipJarOpen: true), width: width)
            #expect(closed == open,
                    "Schrift \(fontSize) pt, Vorschlag \(width) pt: zu \(closed), offen \(open)")
        }
    }
}

// MARK: - PanelColumn

/// Bildpunkte einer Zeile eines `ImageRenderer`-Bildes als RGBA8.
@MainActor
private struct RenderedImage {
    let width: Int
    let height: Int
    private let pixels: [UInt8]

    init(_ view: some View, scale: CGFloat) {
        let renderer = ImageRenderer(content: view)
        renderer.scale = scale
        guard let cg = renderer.cgImage else {
            Issue.record("ImageRenderer lieferte kein Bild")
            width = 0; height = 0; pixels = []
            return
        }
        width = cg.width
        height = cg.height
        var buffer = [UInt8](repeating: 0, count: width * height * 4)
        buffer.withUnsafeMutableBytes { raw in
            let ctx = CGContext(data: raw.baseAddress, width: cg.width, height: cg.height,
                                bitsPerComponent: 8, bytesPerRow: cg.width * 4,
                                space: CGColorSpaceCreateDeviceRGB(),
                                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)
            ctx?.draw(cg, in: CGRect(x: 0, y: 0, width: cg.width, height: cg.height))
        }
        pixels = buffer
    }

    /// Ob der Bildpunkt (x, y) ueberwiegend blau ist (Zeile 0 = oben).
    func isBlue(x: Int, y: Int) -> Bool {
        let i = (y * width + x) * 4
        return pixels[i + 2] > 180 && pixels[i] < 80 && pixels[i + 1] < 80
    }

    /// Linker und rechter Rand (in Bildpunkten) der blauen Flaeche in Zeile y.
    func blueMargins(row y: Int) -> (left: Int, right: Int)? {
        guard let first = (0..<width).first(where: { isBlue(x: $0, y: y) }),
              let last = (0..<width).last(where: { isBlue(x: $0, y: y) }) else { return nil }
        return (first, width - 1 - last)
    }
}

/// Ueberbreites Kind (wie frueher der Footer) plus ein Geschwister mit
/// seitlichem Innenabstand (wie Cards, Start/Stop-Knopf, Volume-Slider).
@ViewBuilder
private var overflowProbe: some View {
    // Reine RGB-Farben (nicht die System-Farben), damit die Pixelschwelle greift.
    Color(red: 1, green: 0, blue: 0).frame(width: 400, height: 10)
    Color(red: 0, green: 0, blue: 1).frame(height: 10).padding(.horizontal, PanelMetrics.contentInset)
}

@Suite("PanelLayout: PanelColumn")
@MainActor
struct PanelColumnTests {

    private let scale: CGFloat = 2

    @Test("Breite exakt 320 pt, auch mit ueberbreitem Kind und grossem Footer")
    func widthIsExactlyPanelWidth() {
        _ = NSApplication.shared
        let normal = NSHostingView(rootView: PanelColumn {
            Color.gray.frame(height: 10)
        }.fixedSize(horizontal: false, vertical: true)).fittingSize
        let overflow = NSHostingView(rootView: PanelColumn {
            overflowProbe
        }.fixedSize(horizontal: false, vertical: true)).fittingSize
        let bigFooter = NSHostingView(rootView: PanelColumn {
            footer(fontSize: 22).padding(PanelMetrics.contentInset)
        }.fixedSize(horizontal: false, vertical: true)).fittingSize
        #expect(normal.width == PanelMetrics.width)
        #expect(overflow.width == PanelMetrics.width)
        #expect(bigFooter.width == PanelMetrics.width)
    }

    @Test("Pixelmessung: Geschwister bleiben symmetrisch neben ueberbreitem Kind")
    func siblingsStaySymmetric() throws {
        let image = RenderedImage(PanelColumn { overflowProbe }, scale: scale)
        #expect(image.width == Int(PanelMetrics.width * scale))
        // Zeile in der Mitte des blauen Geschwisters (y = 15 pt).
        let margins = try #require(image.blueMargins(row: Int(15 * scale)))
        let expected = Int(PanelMetrics.contentInset * scale)
        #expect(margins.left == expected)
        #expect(margins.right == expected)
    }

    @Test("Gegenprobe: alter Aufbau (VStack plus frame) verschiebt die Geschwister")
    func oldStructureShowsTheBug() throws {
        let old = VStack(alignment: .leading, spacing: 0) { overflowProbe }
            .frame(width: PanelMetrics.width)
        let image = RenderedImage(old, scale: scale)
        let margins = try #require(image.blueMargins(row: Int(15 * scale)))
        // Der 400 pt breite Stapel wird zentriert: Versatz (400 - 320) / 2 = 40 pt
        // nach links, links bleibt kein Rand, rechts entsteht ein breiter Rand.
        #expect(margins.left < margins.right)
        #expect(margins.right - margins.left >= Int(40 * scale))
    }

    @Test("Hoehe ist die Summe der Kinder")
    func heightIsSumOfChildren() {
        _ = NSApplication.shared
        let size = NSHostingView(rootView: PanelColumn {
            Color.gray.frame(height: 10)
            Color.gray.frame(height: 20)
            Color.gray.frame(height: 30)
        }.fixedSize(horizontal: false, vertical: true)).fittingSize
        #expect(size == CGSize(width: PanelMetrics.width, height: 60))
    }

    @Test("ScrollView mit maxHeight 400: gleiche Hoehe wie bisher (VStack plus frame)",
          arguments: [3, 45])
    func scrollViewHeightUnchanged(rows: Int) {
        _ = NSApplication.shared
        @ViewBuilder func content() -> some View {
            ScrollView(.vertical) {
                VStack(spacing: 0) {
                    ForEach(0..<rows, id: \.self) { _ in Color.gray.frame(height: 30) }
                }
            }
            .frame(maxHeight: 400)
            Color.gray.frame(height: 50)
        }
        let new = NSHostingView(rootView: PanelColumn { content() }
            .fixedSize(horizontal: false, vertical: true)).fittingSize
        let old = NSHostingView(rootView: VStack(alignment: .leading, spacing: 0) { content() }
            .frame(width: PanelMetrics.width)
            .fixedSize(horizontal: false, vertical: true)).fittingSize
        let expected = min(CGFloat(rows) * 30, 400) + 50
        #expect(new == CGSize(width: PanelMetrics.width, height: expected))
        #expect(new == old)
    }

    @Test("Divider in der Spalte ist horizontal")
    func dividerIsHorizontal() {
        _ = NSApplication.shared
        let size = NSHostingView(rootView: PanelColumn { Divider() }
            .fixedSize(horizontal: false, vertical: true)).fittingSize
        #expect(size.width == PanelMetrics.width)
        #expect(size.height <= 2)
    }
}
