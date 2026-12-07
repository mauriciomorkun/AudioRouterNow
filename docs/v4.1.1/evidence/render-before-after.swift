// Evidenz: Panel vor (VStack + frame(320) + Footer 4.1) und nach (PanelColumn +
// FooterArrangement) rendern, Pixel messen. Kompiliert zusammen mit
// AudioRouterKit/Sources/AudioRouterKit/PanelLayout.swift (echter Code).
import AppKit
import SwiftUI

let accent = Color(red: 0.24, green: 0.86, blue: 0.69)
let pureBlue = Color(red: 0, green: 0, blue: 1)
let pureGreen = Color(red: 0, green: 1, blue: 0)

struct Support: View {
    var size: CGFloat
    var body: some View {
        Button {} label: {
            HStack(spacing: 4) {
                Image(systemName: "heart.fill").font(.system(size: size - 1, weight: .semibold))
                Text("Support").font(.system(size: size, weight: .medium))
                    .lineLimit(1).fixedSize(horizontal: true, vertical: false)
            }
            .padding(.horizontal, 8).frame(minHeight: 22)
            .background(Capsule().fill(accent.opacity(0.2)))
        }.buttonStyle(.plain)
    }
}

struct Icon: View {
    let name: String; var size: CGFloat
    var body: some View { Button {} label: { Image(systemName: name).font(.system(size: size + 1)) }.buttonStyle(.plain) }
}

/// Footer wie in 4.1 / HEAD 694db4b (RoutingControls.swift:252-292).
struct OldFooter: View {
    var size: CGFloat = 11
    var body: some View {
        HStack(spacing: 10) {
            Toggle("Launch at Login", isOn: .constant(true))
                .toggleStyle(.checkbox).font(.system(size: size))
                .lineLimit(1).minimumScaleFactor(0.8)
                .fixedSize(horizontal: true, vertical: false)
            Support(size: size)
            Spacer()
            Icon(name: "lock.open", size: size)
            Icon(name: "speaker.slash.circle", size: size)
            Icon(name: "ladybug", size: size)
            Button("Quit") {}.buttonStyle(.plain).font(.system(size: size))
                .lineLimit(1).fixedSize(horizontal: true, vertical: false)
        }
    }
}

/// Footer nach L1 bis L3 (Slots wie FooterRow, Container echt).
struct NewFooter: View {
    var size: CGFloat = 11
    var body: some View {
        FooterArrangement {
            Toggle("Launch at Login", isOn: .constant(true))
                .toggleStyle(.checkbox).font(.system(size: size))
                .lineLimit(1).minimumScaleFactor(0.75)
        } support: {
            Support(size: size)
        } icons: {
            Icon(name: "lock.open", size: size)
            Icon(name: "speaker.slash.circle", size: size)
            Icon(name: "ladybug", size: size)
        } quit: {
            Button("Quit") {}.buttonStyle(.plain).font(.system(size: size))
                .lineLimit(1).fixedSize(horizontal: true, vertical: false)
        }
    }
}

@ViewBuilder func children(footer: some View) -> some View {
    pureGreen.frame(width: PanelMetrics.width, height: 40)          // wie Waveform (320 fest)
    pureBlue.frame(height: 30).padding(.horizontal, 14).padding(.vertical, 8) // wie Card
    footer.padding(14)
}

func oldPanel(size: CGFloat) -> some View {
    VStack(alignment: .leading, spacing: 0) { children(footer: OldFooter(size: size)) }
        .frame(width: 320).fixedSize(horizontal: false, vertical: true)
        .background(Color(white: 0.15))
}
func newPanel(size: CGFloat) -> some View {
    PanelColumn { children(footer: NewFooter(size: size)) }
        .fixedSize(horizontal: false, vertical: true)
        .background(Color(white: 0.15))
}

@MainActor
func snapshot(_ view: some View, name: String, dir: String) {
    let host = NSHostingView(rootView: view)
    let size = host.fittingSize
    let window = NSWindow(contentRect: NSRect(origin: .zero, size: size),
                          styleMask: [.borderless], backing: .buffered, defer: false)
    window.appearance = NSAppearance(named: .darkAqua)
    window.contentView = host
    host.frame = NSRect(origin: .zero, size: size)
    host.layoutSubtreeIfNeeded()
    RunLoop.main.run(until: Date().addingTimeInterval(0.2))
    guard let rep = host.bitmapImageRepForCachingDisplay(in: host.bounds) else { return }
    host.cacheDisplay(in: host.bounds, to: rep)
    let w = rep.pixelsWide, h = rep.pixelsHigh
    func span(row y: Int, match: (NSColor) -> Bool) -> String {
        var first = -1, last = -1
        for x in 0..<w {
            guard let c = rep.colorAt(x: x, y: y)?.usingColorSpace(.deviceRGB) else { continue }
            if match(c) { if first < 0 { first = x }; last = x }
        }
        return first < 0 ? "keine" : "\(first) bis \(last) px (Rand links \(first), rechts \(w - 1 - last))"
    }
    let scale = CGFloat(w) / size.width
    let green = span(row: Int(20 * scale)) { $0.greenComponent > 0.8 && $0.redComponent < 0.3 && $0.blueComponent < 0.3 }
    let blue = span(row: Int(63 * scale)) { $0.blueComponent > 0.8 && $0.redComponent < 0.3 && $0.greenComponent < 0.3 }
    print("\(name): Panel \(size.width) x \(size.height) pt, Bild \(w) x \(h) px")
    print("  Header (gruen, 320 pt fest): \(green)")
    print("  Card (blau, 14 pt Innenabstand): \(blue)")
    let png = rep.representation(using: .png, properties: [:])
    try? png?.write(to: URL(fileURLWithPath: "\(dir)/\(name).png"))
}

MainActor.assumeIsolated {
    _ = NSApplication.shared
    let dir = CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : "."
    for size in [CGFloat(11), 15, 18] {
        snapshot(oldPanel(size: size), name: "before-font\(Int(size))", dir: dir)
        snapshot(newPanel(size: size), name: "after-font\(Int(size))", dir: dir)
    }
}
