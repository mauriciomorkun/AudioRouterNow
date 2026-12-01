//
//  WaveformGeometryTests.swift
//  AudioRouterKitTests
//
//  v4.0.1 (CASE-003): Regressionstests für die Waveform-Härtung.
//  Laufen ohne Hardware und ohne CoreAudio-Calls.
//

import Testing
import Foundation
@testable import AudioRouterKit

@Suite("WaveformGeometry")
struct WaveformGeometryTests {

    // MARK: sanitize

    @Test("Endliche Werte bleiben unverändert")
    func sanitizeKeepsFiniteValues() {
        #expect(WaveformGeometry.sanitize(Float32(0.5)) == 0.5)
        #expect(WaveformGeometry.sanitize(Float32(-0.5)) == -0.5)
        #expect(WaveformGeometry.sanitize(Float32(0)) == 0)
    }

    @Test("Nicht-endliche Werte werden zu 0")
    func sanitizeReplacesNonFiniteValues() {
        #expect(WaveformGeometry.sanitize(Float32.infinity) == 0)
        #expect(WaveformGeometry.sanitize(-Float32.infinity) == 0)
        #expect(WaveformGeometry.sanitize(Float32.nan) == 0)
    }

    @Test("Werte über Vollaussteuerung werden geklemmt")
    func sanitizeClampsOutOfRangeValues() {
        #expect(WaveformGeometry.sanitize(Float32(1.8)) == 1)
        #expect(WaveformGeometry.sanitize(Float32(-1.8)) == -1)
    }

    @Test("Paar-Variante härtet beide Komponenten")
    func sanitizePairHardensBothComponents() {
        let result = WaveformGeometry.sanitize((min: -Float32.infinity, max: Float32(4.0)))
        #expect(result.min == 0)
        #expect(result.max == 1)
    }

    // MARK: normalizationAmplitude

    @Test("Normale Samples liefern die grösste Absolut-Amplitude")
    func amplitudeFindsLargestMagnitude() {
        let samples: [(min: Float32, max: Float32)] = [
            (min: -0.2, max: 0.3),
            (min: -0.7, max: 0.1),
            (min: -0.1, max: 0.4)
        ]
        #expect(WaveformGeometry.normalizationAmplitude(samples) == 0.7)
    }

    @Test("+Infinity in max vergiftet die Amplitude nicht")
    func amplitudeIgnoresPositiveInfinityInMax() {
        let samples: [(min: Float32, max: Float32)] = [
            (min: -0.25, max: Float32.infinity),
            (min: -0.1, max: 0.4)
        ]
        let amplitude = WaveformGeometry.normalizationAmplitude(samples)
        #expect(amplitude.isFinite)
        #expect(amplitude == 0.4)
    }

    @Test("-Infinity in min vergiftet die Amplitude nicht")
    func amplitudeIgnoresNegativeInfinityInMin() {
        let samples: [(min: Float32, max: Float32)] = [
            (min: -Float32.infinity, max: 0.2),
            (min: -0.6, max: 0.1)
        ]
        let amplitude = WaveformGeometry.normalizationAmplitude(samples)
        #expect(amplitude.isFinite)
        #expect(amplitude == 0.6)
    }

    @Test("NaN in beiden Komponenten wird übersprungen")
    func amplitudeIgnoresNaNInBothComponents() {
        let samples: [(min: Float32, max: Float32)] = [
            (min: Float32.nan, max: Float32.nan),
            (min: -0.3, max: 0.15)
        ]
        let amplitude = WaveformGeometry.normalizationAmplitude(samples)
        #expect(amplitude.isFinite)
        #expect(amplitude == 0.3)
    }

    @Test("Durchgängig nicht-endliche Eingabe liefert endliche 0")
    func amplitudeIsZeroWhenEverythingIsNonFinite() {
        let samples: [(min: Float32, max: Float32)] = [
            (min: -Float32.infinity, max: Float32.infinity),
            (min: Float32.nan, max: Float32.nan)
        ]
        let amplitude = WaveformGeometry.normalizationAmplitude(samples)
        #expect(amplitude.isFinite)
        #expect(amplitude == 0)
    }

    @Test("Stille (alles 0) liefert 0")
    func amplitudeIsZeroForSilence() {
        let samples: [(min: Float32, max: Float32)] = [
            (min: 0, max: 0),
            (min: 0, max: 0)
        ]
        #expect(WaveformGeometry.normalizationAmplitude(samples) == 0)
    }

    @Test("Werte über 1 werden hier NICHT geklemmt, das ist sanitize-Aufgabe")
    func amplitudeReportsMagnitudeAboveUnity() {
        let samples: [(min: Float32, max: Float32)] = [(min: -2.5, max: 1.5)]
        #expect(WaveformGeometry.normalizationAmplitude(samples) == 2.5)
    }

    @Test("Leeres Array liefert 0 statt abzustürzen")
    func amplitudeHandlesEmptyInput() {
        let amplitude = WaveformGeometry.normalizationAmplitude([])
        #expect(amplitude.isFinite)
        #expect(amplitude == 0)
    }

    // MARK: Zusammenspiel

    @Test("sanitize vor normalizationAmplitude ergibt eine Amplitude in [0, 1]")
    func sanitizeThenAmplitudeStaysInUnitRange() {
        let raw: [(min: Float32, max: Float32)] = [
            (min: -Float32.infinity, max: 3.0),
            (min: Float32.nan, max: 0.2),
            (min: -0.9, max: 0.4)
        ]
        let cleaned = raw.map(WaveformGeometry.sanitize)
        let amplitude = WaveformGeometry.normalizationAmplitude(cleaned)
        #expect(amplitude.isFinite)
        #expect(amplitude == 1.0)
    }

    // MARK: columnStep (Bug 1a: rechter Randstreifen, rechtsbuendig verankert)
    //
    // Die Kurve ist ein scrollendes Oszilloskop (oldest -> newest). Der Aufrufer
    // fordert `visibleColumns + 1` Paare an (count), verankert die NEUESTE Spalte
    // (letzter Index) am rechten Rand und legt jede aeltere `step` weiter links:
    //   x(i) = width - (newestIndex - i) * step,   newestIndex = count - 1.
    // Der Teilpixel-Versatz geht nach RECHTS (screenX = x + shift, shift in [0, step)).
    // Erwartet wird:
    //   - step == width / visibleColumns,
    //   - neueste Spalte sitzt bei width (ohne Versatz) bzw. width + shift (mit),
    //   - der rechte Rand (Pixel bei width) ist in JEDER Phase gedeckt,
    //   - die aelteste Spalte deckt den linken Rand (x(0) in [0, step)).

    @Test("Spaltenbreite spannt visibleColumns Intervalle ueber die Breite")
    func columnStepSpansVisibleColumnsIntervals() {
        // 320 pt Breite -> 160 sichtbare Spalten, count = 161 (Index 0...160).
        let width: CGFloat = 320
        let visibleColumns = 160
        let step = WaveformGeometry.columnStep(width: width, visibleColumns: visibleColumns)
        #expect(step == width / CGFloat(visibleColumns))
        // Neueste Spalte (Index visibleColumns bei count = vc + 1) sitzt bei width.
        let newestIndex = visibleColumns
        let newestX = width - CGFloat(newestIndex - newestIndex) * step
        #expect(newestX == width)
        // Aelteste Spalte (Index 0) sitzt bei 0 (deckt den linken Rand).
        let oldestX = width - CGFloat(newestIndex - 0) * step
        #expect(abs(oldestX) < 1e-9)
    }

    @Test("Rechts-Versatz deckt den rechten Rand in jeder Phase")
    func columnStepNewestCoversRightEdgeForEveryPhase() {
        // Mehrere Breiten, auch gerade Vielfache von 2 (dort versagte die
        // fruehere Fassung mit Divisor visibleColumns - 1 und Links-Versatz).
        for width in [CGFloat(320), 321, 300, 200, 4] {
            let visibleColumns = max(1, Int(width / 2))
            let step = WaveformGeometry.columnStep(width: width, visibleColumns: visibleColumns)
            let count = visibleColumns + 1
            let newestIndex = count - 1
            for phaseTimes100 in stride(from: 0, through: 99, by: 1) {
                let shift = CGFloat(phaseTimes100) / 100.0 * step
                // Screen-x der neuesten Spalte = x + shift, x der neuesten = width.
                let newestScreenX = width + shift
                // Die neueste Spalte liegt auf oder rechts von width: der rechte
                // Rand ist gedeckt (der Ueberstand faellt in den Clip).
                #expect(newestScreenX >= width)
                // Die zweitneueste Spalte liegt hoechstens eine Spaltenbreite vom
                // Rand entfernt: zwischen ihr und width klafft nie mehr als `step`
                // (die Abstandsregel gilt im gesamten Plot, nicht nur am Rand).
                let secondNewestScreenX = (width - step) + shift
                #expect(width - secondNewestScreenX <= step + 1e-9)
                // Linker Rand: aelteste Spalte (Index 0) bei shift in [0, step).
                let oldestScreenX = (width - CGFloat(newestIndex) * step) + shift
                #expect(oldestScreenX >= -1e-9)
                #expect(oldestScreenX < step + 1e-9)
            }
        }
    }

    @Test("columnStep klemmt den Divisor auf mindestens 1")
    func columnStepClampsVisibleColumns() {
        // visibleColumns <= 0 -> Divisor auf 1 geklemmt (schmale Flächen).
        #expect(WaveformGeometry.columnStep(width: 100, visibleColumns: 1) == 100)
        #expect(WaveformGeometry.columnStep(width: 100, visibleColumns: 0) == 100)
        #expect(WaveformGeometry.columnStep(width: 100, visibleColumns: -5) == 100)
    }

    @Test("columnStep liefert eine endliche, positive Breite")
    func columnStepIsFiniteAndPositive() {
        let step = WaveformGeometry.columnStep(width: 320, visibleColumns: 160)
        #expect(step.isFinite)
        #expect(step > 0)
    }
}
