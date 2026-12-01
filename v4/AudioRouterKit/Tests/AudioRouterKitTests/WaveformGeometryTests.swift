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

    // MARK: columnStep (Bug 1a: rechter Randstreifen, linksbuendig verankert)
    //
    // Die Kurve ist ein scrollendes Oszilloskop (oldest -> newest). Der Aufrufer
    // fordert `visibleColumns + 1` Paare an (count), legt Spalte i bei Drawing-x
    // `i * step` ab und verschiebt die Zeichnung um `shift = phase * step` nach
    // LINKS (screenX = i * step - shift, shift in [0, step)):
    //   - step == width / (visibleColumns - 1),
    //   - letzte SICHTBARE Spalte (Index visibleColumns - 1) bei Drawing-x width,
    //     nach Versatz bei screen-x = width - shift,
    //   - Reserve-Spalte (Index visibleColumns) bei Drawing-x width + step,
    //     nach Versatz bei screen-x = width + step - shift.
    // Gezeichnet wird mit lineWidth == step, d.h. jede Spalte ist ein Balken der
    // Breite step, zentriert auf ihrer x-Position. Erwartet wird, dass der rechte
    // Rand (Pixel bei width) in JEDER Phase durch einen Balken gedeckt ist.

    @Test("Spaltenbreite spannt visibleColumns - 1 Intervalle ueber die Breite")
    func columnStepSpansVisibleColumnsMinusOneIntervals() {
        // 320 pt Breite -> 160 sichtbare Spalten, count = 161 (Index 0...160).
        let width: CGFloat = 320
        let visibleColumns = 160
        let step = WaveformGeometry.columnStep(width: width, visibleColumns: visibleColumns)
        #expect(step == width / CGFloat(visibleColumns - 1))
        // Letzte sichtbare Spalte (Index visibleColumns - 1) sitzt bei width.
        let lastVisibleX = CGFloat(visibleColumns - 1) * step
        #expect(abs(lastVisibleX - width) < 1e-9)
        // Reserve-Spalte (Index visibleColumns) sitzt bei width + step.
        let reserveX = CGFloat(visibleColumns) * step
        #expect(abs(reserveX - (width + step)) < 1e-9)
        // Aelteste Spalte (Index 0) sitzt bei 0 (deckt den linken Rand).
        let oldestX = CGFloat(0) * step
        #expect(oldestX == 0)
    }

    @Test("Letzte sichtbare Spalte und Reserve-Spalte decken zusammen den rechten Rand")
    func columnStepRightEdgeCoveredForEveryPhase() {
        // Mehrere Breiten, auch gerade Vielfache von 2.
        for width in [CGFloat(320), 321, 300, 200, 4] {
            let visibleColumns = max(1, Int(width / 2))
            // Die Abdeckungsgeometrie ist erst ab zwei Spalten definiert.
            guard visibleColumns >= 2 else { continue }
            let step = WaveformGeometry.columnStep(width: width, visibleColumns: visibleColumns)
            let halfWidth = step / 2
            for phaseTimes100 in stride(from: 0, through: 99, by: 1) {
                let phase = CGFloat(phaseTimes100) / 100.0   // in [0, 1)
                let shift = phase * step

                // Letzte sichtbare Spalte: Drawing-x = width, screen-x = width - shift.
                // Als Balken der Breite step reicht ihr rechter Rand bis
                // width - shift + step/2. Fuer shift <= step/2 ist das >= width.
                let lastVisibleScreenX = width - shift
                let lastVisibleRightEdge = lastVisibleScreenX + halfWidth
                if shift <= halfWidth + 1e-9 {
                    #expect(lastVisibleRightEdge >= width - 1e-9)
                }

                // Reserve-Spalte: Drawing-x = width + step, screen-x = width + step - shift.
                // Ihr linker Rand liegt bei width + step - shift - step/2
                // = width + step/2 - shift. Fuer shift >= step/2 ist das <= width,
                // die Reserve-Spalte ragt also in den sichtbaren Bereich hinein.
                let reserveScreenX = width + step - shift
                let reserveLeftEdge = reserveScreenX - halfWidth
                if shift >= halfWidth - 1e-9 {
                    #expect(reserveLeftEdge <= width + 1e-9)
                }

                // Zusammengefasst: fuer JEDE Phase deckt mindestens einer der beiden
                // Balken den Pixel bei `width` ab (rechter Rand nie leer).
                let covered =
                    (lastVisibleScreenX - halfWidth <= width + 1e-9 && lastVisibleRightEdge >= width - 1e-9) ||
                    (reserveLeftEdge <= width + 1e-9 && reserveScreenX + halfWidth >= width - 1e-9)
                #expect(covered)
            }
        }
    }

    @Test("columnStep klemmt den Divisor auf mindestens 1")
    func columnStepClampsVisibleColumns() {
        // visibleColumns - 1 <= 0 -> Divisor auf 1 geklemmt (schmale Flächen).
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
