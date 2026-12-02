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

    // MARK: columnStep (Bug 1a: rechter Randstreifen, direkte Screen-Koordinaten)
    //
    // Die Kurve ist ein scrollendes Oszilloskop (oldest -> newest). Der Aufrufer
    // fordert `visibleColumns + 2` Paare an (count) und legt Spalte i direkt bei
    // Screen-x `i * step - shift` ab (kein translateBy, kein clip), mit
    // shift = phase * step in [0, step):
    //   - step == width / visibleColumns (NICHT visibleColumns - 1),
    //   - letzte SICHTBARE Spalte (Index visibleColumns) bei screen-x = width - shift,
    //   - Reserve-Spalte (Index visibleColumns + 1) bei screen-x = width + step - shift.
    // Gezeichnet wird mit lineWidth == step, d.h. jede Spalte ist ein Balken der
    // Breite step, zentriert auf ihrer x-Position. Erwartet wird, dass der rechte
    // Rand (Pixel bei width) in JEDER Phase durch einen Balken gedeckt ist.

    @Test("columnStep: width=320, visibleColumns=160 ergibt step=2.0 exakt")
    func columnStepExactInteger() {
        // step = width / visibleColumns = 320/160 = 2.0 genau, kein Floating-Point-Rest.
        let step = WaveformGeometry.columnStep(width: 320, visibleColumns: 160)
        #expect(step == 2.0)
        // Exakt-Beweis: step * visibleColumns == width ohne Rundungsfehler.
        #expect(step * 160 == 320)
    }

    @Test("columnStep: rechter Rand gedeckt in der ersten Haelfte (shift = 0.5*step)")
    func columnStepRightEdgeCoveredFirstHalf() {
        // Bar i=visibleColumns: screen x = width - shift, rechter Balkenrand bei
        // width - shift + step/2. Fuer shift <= step/2 ist das >= width.
        let width: CGFloat = 320
        let visibleColumns = 160
        let step = WaveformGeometry.columnStep(width: width, visibleColumns: visibleColumns)
        let shift = 0.5 * step
        let lastVisibleScreenX = CGFloat(visibleColumns) * step - shift   // = width - shift
        let lastVisibleRightEdge = lastVisibleScreenX + step / 2
        #expect(lastVisibleRightEdge >= width)
    }

    @Test("columnStep: rechter Rand gedeckt in der zweiten Haelfte (shift = 1.5*step/2.. als shift>step/2)")
    func columnStepRightEdgeCoveredSecondHalf() {
        // shift in [0, step); "zweite Haelfte" = shift >= step/2. Hier shift = 0.75*step.
        // Bar i=visibleColumns+1: screen x = width + step - shift, linker Balkenrand bei
        // width + step - shift - step/2 = width + step/2 - shift. Fuer shift >= step/2
        // ist das <= width (die Reserve-Spalte ragt in den sichtbaren Bereich).
        let width: CGFloat = 320
        let visibleColumns = 160
        let step = WaveformGeometry.columnStep(width: width, visibleColumns: visibleColumns)
        let shift = 0.75 * step
        let reserveScreenX = CGFloat(visibleColumns + 1) * step - shift   // = width + step - shift
        let reserveLeftEdge = reserveScreenX - step / 2
        #expect(reserveLeftEdge <= width)
    }

    @Test("columnStep: linker Rand gedeckt in der ersten Haelfte (shift = 0.5*step)")
    func columnStepLeftEdgeCoveredFirstHalf() {
        // Bar i=0: screen x = -shift, rechter Balkenrand bei -shift + step/2. Fuer
        // shift <= step/2 ist das >= 0 (der aelteste Balken deckt den linken Rand).
        let width: CGFloat = 320
        let visibleColumns = 160
        let step = WaveformGeometry.columnStep(width: width, visibleColumns: visibleColumns)
        let shift = 0.5 * step
        let oldestScreenX = CGFloat(0) * step - shift   // = -shift
        let oldestRightEdge = oldestScreenX + step / 2
        #expect(oldestRightEdge >= 0)
    }

    @Test("columnStep: linker Rand gedeckt in der zweiten Haelfte (shift = 0.75*step)")
    func columnStepLeftEdgeCoveredSecondHalf() {
        // Bar i=1: screen x = step - shift, rechter Balkenrand bei step - shift + step/2.
        // Fuer shift >= step/2 (bis < step) ist das >= 0 (die zweite Spalte deckt den
        // linken Rand, sobald die aelteste nach links aus dem Bild gewandert ist).
        let width: CGFloat = 320
        let visibleColumns = 160
        let step = WaveformGeometry.columnStep(width: width, visibleColumns: visibleColumns)
        let shift = 0.75 * step
        let secondScreenX = CGFloat(1) * step - shift   // = step - shift
        let secondRightEdge = secondScreenX + step / 2
        #expect(secondRightEdge >= 0)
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
