//
//  ScrollViewFixer.swift
//  AudioRouterNow4
//
//  Bug-Fix (UI-Melder, Tahoe 26.7.3): SwiftUI's ScrollView reserviert in einem
//  MenuBarExtra(.window) auf NSScrollView-Ebene Platz fuer den vertikalen
//  Scroller, auch wenn .scrollIndicators(.never) gesetzt ist. Das verschiebt
//  den gesamten Scroll-Inhalt nach links (rechts breiter als links).
//
//  Dieser Fixer sucht den naechstliegenden NSScrollView in der Superview-Kette
//  und setzt hasVerticalScroller = false sowie scrollerInsets = .zero, damit
//  kein Platz reserviert wird. .scrollIndicators(.never) bleibt am SwiftUI-View
//  und steuert das SwiftUI-seitige Verhalten.
//
//  Verwendung: .background(ScrollViewFixer()) auf den Inhalt des ScrollViews.
//
//  Copyright 2026 Mauricio Moraïs da Cunha. Apache License 2.0.
//

import AppKit
import SwiftUI

/// Entfernt den versteckten Trailing-Einschub, den NSScrollView fuer den
/// vertikalen Scroller reserviert. Wird als `.background(ScrollViewFixer())`
/// auf den Inhalt eines SwiftUI-ScrollViews angewendet.
struct ScrollViewFixer: NSViewRepresentable {
    func makeNSView(context: Context) -> ScrollFixerNSView {
        ScrollFixerNSView()
    }

    func updateNSView(_ nsView: ScrollFixerNSView, context: Context) {
        nsView.applyFix()
    }
}

/// Unsichtbare NSView, die beim Einhaengen in die View-Hierarchie den
/// naechstliegenden NSScrollView sucht und dessen Scroller-Einschub entfernt.
final class ScrollFixerNSView: NSView {
    override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        // Verzoegerung, damit SwiftUI die Hierarchie vollstaendig aufgebaut hat.
        DispatchQueue.main.async { [weak self] in self?.applyFix() }
    }

    func applyFix() {
        var ancestor = superview
        while let view = ancestor {
            if let scrollView = view as? NSScrollView {
                scrollView.hasVerticalScroller = false
                scrollView.autohidesScrollers = true
                // NSEdgeInsets kennt kein `.zero` (anders als CGRect/NSSize),
                // daher die explizite Null-Konstante von AppKit.
                scrollView.scrollerInsets = NSEdgeInsetsZero
                return
            }
            ancestor = view.superview
        }
    }
}
