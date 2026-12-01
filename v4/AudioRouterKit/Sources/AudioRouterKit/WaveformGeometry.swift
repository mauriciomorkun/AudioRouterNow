//
//  WaveformGeometry.swift
//  AudioRouterKit
//
//  v4.0.1 (CASE-003): Härtung der Waveform-Normalisierung gegen nicht-endliche
//  Sample-Werte, bevor sie in eine CoreGraphics-Koordinate wandern.
//
//  Copyright 2026 Mauricio Moraïs da Cunha. Apache License 2.0.
//

import Foundation

/// Reine Rechenhilfen für die Oszilloskop-Darstellung.
///
/// Bewusst im Kit statt in der View: hier ist der Code ohne UI-Bootstrap
/// testbar. Und bewusst NACH dem Ring, nicht im IOProc: der RT-Pfad bleibt
/// unangetastet, die Prüfung kostet nur auf dem MainActor Zeit.
///
/// ## Warum `isFinite` und nicht `isNaN`
/// Die Engine sammelt pro Spalte Min und Max über `if s < wMin` bzw.
/// `if s > wMax` (``FanOutEngine``). Ein NaN scheitert an BEIDEN Vergleichen
/// und landet deshalb nie im Ring, davor muss hier niemand schützen.
/// Ein Infinity dagegen gewinnt jeden Vergleich und wird sauber eingetragen.
/// Ab da genügt ein einziges Inf-Sample, um die Normalisierung zu zerstören:
/// die grösste Absolut-Amplitude wird Inf, und Inf/Inf ergibt NaN. Jede daraus
/// berechnete y-Koordinate ist dann NaN, und ein NaN in einem `CGPoint` ist der
/// Punkt, an dem CoreGraphics im Display-Cycle abbricht.
public enum WaveformGeometry {

    /// Macht einen einzelnen Sample-Wert zeichenbar: nicht-endliche Werte
    /// (±Infinity, NaN) werden zu 0, alles andere wird auf [-1, 1] geklemmt.
    ///
    /// Das Klemmen ist nicht bloss Kosmetik. Ein Sample über 1.0 (möglich, wenn
    /// eine Quelle über Vollaussteuerung hinaus liefert) würde die Kurve aus dem
    /// Header herauszeichnen.
    ///
    /// - Parameter value: Roher Sample-Wert aus dem Waveform-Ring.
    /// - Returns: Endlicher Wert in [-1, 1].
    public static func sanitize(_ value: Float32) -> Float32 {
        guard value.isFinite else { return 0 }
        return Swift.max(-1, Swift.min(1, value))
    }

    /// Wendet ``sanitize(_:)`` auf ein komplettes (min, max)-Paar an.
    ///
    /// - Parameter sample: Rohes Spalten-Paar aus dem Waveform-Ring.
    /// - Returns: Paar, dessen beide Komponenten endlich und in [-1, 1] liegen.
    public static func sanitize(_ sample: (min: Float32, max: Float32)) -> (min: Float32, max: Float32) {
        (min: sanitize(sample.min), max: sanitize(sample.max))
    }

    /// Divisor für die Normalisierung: die grösste Absolut-Amplitude über den
    /// gesamten Snapshot.
    ///
    /// Nicht-endliche Werte werden übersprungen statt den Gesamtwert zu
    /// vergiften. Das Ergebnis ist damit garantiert endlich und >= 0, auch wenn
    /// JEDER Eingabewert nicht-endlich war oder das Array leer ist (dann 0).
    ///
    /// - Important: Der Rückgabewert kann 0 sein. Aufrufer dürfen nicht
    ///   ungeprüft durch ihn dividieren, die Silence-Schwelle der View fängt
    ///   diesen Fall ab.
    ///
    /// - Parameter samples: Snapshot aus (min, max)-Paaren.
    /// - Returns: Endliche, nicht-negative Referenz-Amplitude.
    public static func normalizationAmplitude(_ samples: [(min: Float32, max: Float32)]) -> Float32 {
        var amplitude: Float32 = 0
        for sample in samples {
            if sample.max.isFinite {
                amplitude = Swift.max(amplitude, abs(sample.max))
            }
            if sample.min.isFinite {
                amplitude = Swift.max(amplitude, abs(sample.min))
            }
        }
        // abs() eines endlichen Wertes ist endlich, der Startwert ist 0:
        // das Ergebnis kann die Schleife nicht nicht-endlich verlassen.
        return amplitude
    }

    /// Spaltenbreite der Oszilloskop-Darstellung (linksbuendig verankert).
    ///
    /// Die Kurve ist ein scrollendes Oszilloskop: der NEUESTE Messwert kommt
    /// rechts herein, aeltere wandern nach links hinaus. ``WaveformBridge/frame``
    /// liefert die Paare chronologisch (oldest -> newest), das NEUESTE steht am
    /// letzten Index. Der Aufrufer fordert `visibleColumns + 1` Paare an; das
    /// eine zusaetzliche Paar sitzt als Reserve RECHTS (neuester Wert) und deckt
    /// den rechten Rand ab, waehrend die Kurve nach links driftet.
    ///
    /// Der Divisor ist `visibleColumns - 1` (auf >= 1 geklemmt), weil damit die
    /// letzte SICHTBARE Spalte (Index `visibleColumns - 1`) bei Drawing-x genau
    /// `width` sitzt und die Reserve-Spalte (Index `visibleColumns`) bei
    /// `width + step`. Der Aufrufer legt Spalte `i` bei Drawing-x `i * step` ab
    /// und verschiebt die Zeichnung um `shift = phase * step` nach LINKS
    /// (gegen das Ruckeln). Zusammen mit `lineWidth == step` deckt die letzte
    /// sichtbare Spalte den rechten Rand fuer `shift <= step/2` und die
    /// Reserve-Spalte fuer `shift >= step/2`: der rechte Rand bleibt in JEDER
    /// Phase gedeckt, der Ueberstand faellt in den Clip.
    ///
    /// Die Fassung aus 4eff307 teilte durch `visibleColumns` und verschob nach
    /// rechts; dadurch lief der Teilpixel-Versatz rueckwaerts und die
    /// Reserve-Spalte sass falsch. Am rechten Rand blieb ein `shift`-breiter
    /// Leerstreifen (UI-Melder, Tahoe 26.7.3).
    ///
    /// - Parameters:
    ///   - width: Breite der Zeichenflaeche in Punkten (muss endlich, > 0 sein).
    ///   - visibleColumns: Zahl der sichtbaren Spalten. Der Divisor
    ///     `visibleColumns - 1` wird auf >= 1 geklemmt (schmale Flaechen).
    /// - Returns: Endliche, positive Spaltenbreite.
    public static func columnStep(width: CGFloat, visibleColumns: Int) -> CGFloat {
        width / CGFloat(Swift.max(1, visibleColumns - 1))
    }
}
