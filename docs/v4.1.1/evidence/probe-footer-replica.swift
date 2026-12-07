// Probe: misst die Idealbreite einer Nachbildung des heutigen Footers (C3)
// und die Lage eines Kindes im Panel (VStack + frame(width: 320)).
import AppKit
import SwiftUI

let accent = Color(red: 0.24, green: 0.86, blue: 0.69)

struct OldFooter: View {
    @State var on = false
    var body: some View {
        HStack(spacing: 10) {
            Toggle("Launch at Login", isOn: $on)
                .toggleStyle(.checkbox).font(.system(size: 11))
                .lineLimit(1).minimumScaleFactor(0.8)
                .fixedSize(horizontal: true, vertical: false)
            Button {} label: {
                HStack(spacing: 4) {
                    Image(systemName: "heart.fill").font(.system(size: 10, weight: .semibold))
                    Text("Support").font(.system(size: 11, weight: .medium))
                        .lineLimit(1).fixedSize(horizontal: true, vertical: false)
                }
                .padding(.horizontal, 8).frame(minHeight: 22)
                .background(Capsule().fill(accent.opacity(0.1)))
            }.buttonStyle(.plain)
            Spacer()
            Button {} label: { Image(systemName: "lock.open").font(.system(size: 12)) }.buttonStyle(.plain)
            Button {} label: { Image(systemName: "speaker.slash.circle").font(.system(size: 12)) }.buttonStyle(.plain)
            Button {} label: { Image(systemName: "ladybug").font(.system(size: 12)) }.buttonStyle(.plain)
            Button("Quit") {}.buttonStyle(.plain).font(.system(size: 11))
                .lineLimit(1).fixedSize(horizontal: true, vertical: false)
        }
    }
}


struct L1Footer: View {
    @State var on = false
    var spacing: CGFloat = 6
    var body: some View {
        HStack(spacing: spacing) {
            Toggle("Launch at Login", isOn: $on)
                .toggleStyle(.checkbox).font(.system(size: 11))
                .lineLimit(1).minimumScaleFactor(0.75)
            Button {} label: {
                HStack(spacing: 4) {
                    Image(systemName: "heart.fill").font(.system(size: 10, weight: .semibold))
                    Text("Support").font(.system(size: 11, weight: .medium))
                        .lineLimit(1).fixedSize(horizontal: true, vertical: false)
                }
                .padding(.horizontal, 8).frame(minHeight: 22)
                .background(Capsule().fill(accent.opacity(0.1)))
            }.buttonStyle(.plain).layoutPriority(1)
            Spacer(minLength: 4)
            Button {} label: { Image(systemName: "lock.open").font(.system(size: 12)) }.buttonStyle(.plain)
            Button {} label: { Image(systemName: "speaker.slash.circle").font(.system(size: 12)) }.buttonStyle(.plain)
            Button {} label: { Image(systemName: "ladybug").font(.system(size: 12)) }.buttonStyle(.plain)
            Button("Quit") {}.buttonStyle(.plain).font(.system(size: 11))
                .lineLimit(1).fixedSize(horizontal: true, vertical: false).layoutPriority(1)
        }
        .frame(maxWidth: .infinity)
    }
}

struct Panel: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Color.red.frame(height: 10)
                .overlay(GeometryReader { g in Color.clear.onAppear {
                    print("wave frame in window:", g.frame(in: .global))
                }})
            OldFooter().padding(14)
                .overlay(GeometryReader { g in Color.clear.onAppear {
                    print("footer(+padding) frame in window:", g.frame(in: .global))
                }})
        }
        .frame(width: 320)
        .fixedSize(horizontal: false, vertical: true)
    }
}

@MainActor func measure() {
    let f = NSHostingView(rootView: OldFooter())
    print("footer fittingSize:", f.fittingSize)
    let t = NSHostingView(rootView: Toggle("Launch at Login", isOn: .constant(false)).toggleStyle(.checkbox).font(.system(size: 11)).fixedSize())
    print("toggle fittingSize:", t.fittingSize)

    for (name, v) in [("old", AnyView(OldFooter())), ("L1", AnyView(L1Footer())), ("spacing10-L1", AnyView(L1Footer(spacing: 10)))] {
        let hc = NSHostingController(rootView: v)
        print(name, "ideal:", NSHostingView(rootView: v.fixedSize()).fittingSize,
              "at292:", hc.sizeThatFits(in: CGSize(width: 292, height: 1000)),
              "at240:", hc.sizeThatFits(in: CGSize(width: 240, height: 1000)),
              "at200:", hc.sizeThatFits(in: CGSize(width: 200, height: 1000)))
    }
    let p = NSHostingView(rootView: Panel())
    print("panel fittingSize:", p.fittingSize)
    let w = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 320, height: 200), styleMask: [.borderless], backing: .buffered, defer: false)
    w.contentView = p
    p.frame = NSRect(x: 0, y: 0, width: 320, height: p.fittingSize.height)
    p.layoutSubtreeIfNeeded()
    RunLoop.main.run(until: Date().addingTimeInterval(0.3))
}

MainActor.assumeIsolated { _ = NSApplication.shared; measure() }
