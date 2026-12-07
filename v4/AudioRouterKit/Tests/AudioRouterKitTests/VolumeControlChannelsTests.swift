import CoreAudio
import XCTest
@testable import AudioRouterKit

/// W2 (v4.1.1): Software-Daempfung auf dem Standardgeraet nur dann weglassen,
/// wenn die Hardware die Lautstaerke fuer genau die Kanaele des Slots
/// nachweislich regelt. Im Zweifel daempfen: zu leise ist akzeptabel, zu laut nicht.
///
/// Reine Funktionen, CoreAudio-frei pruefbar. Die Geraeteabfrage selbst
/// (welche Elemente ein Geraet hat) ist hier nicht pruefbar.
final class VolumeControlChannelsTests: XCTestCase {

    private let defaultUID = "MultiChannelInterface"
    private let otherUID = "OtherDevice"

    private func pairs(_ offsets: [Int], uid: String? = nil) -> [OutputConfig] {
        offsets.map { OutputConfig(uid: uid ?? defaultUID, channelOffset: $0) }
    }

    private func applies(
        _ outputs: [OutputConfig],
        _ control: DefaultVolumeControl,
        channels: Int? = 8
    ) -> [Bool] {
        FanOutEngine.computeSlotAppliesVol(
            outputs: outputs,
            defaultOutputUID: defaultUID,
            defaultVolumeControl: control,
            defaultChannelCount: channels)
    }

    // MARK: Regel im Tracker

    func testResolveMainBeatsChannels() {
        XCTAssertEqual(
            VolumeTracker.resolveVolumeControl(hasMainVolume: true, hasChannel1Volume: true, channel2Settable: true),
            .main)
    }

    func testResolveChannelOnlyWithSettableChannel2() {
        XCTAssertEqual(
            VolumeTracker.resolveVolumeControl(hasMainVolume: false, hasChannel1Volume: true, channel2Settable: true),
            .channels([1, 2]))
    }

    func testResolveChannelOnlyWithoutSettableChannel2() {
        XCTAssertEqual(
            VolumeTracker.resolveVolumeControl(hasMainVolume: false, hasChannel1Volume: true, channel2Settable: false),
            .channels([1]))
    }

    func testResolveNoHardwareVolumeIsSoftware() {
        XCTAssertEqual(
            VolumeTracker.resolveVolumeControl(hasMainVolume: false, hasChannel1Volume: false, channel2Settable: true),
            .software)
    }

    func testResolveMuteElement() {
        XCTAssertEqual(VolumeTracker.resolveMuteElement(hasMainMute: true, hasChannel1Mute: true),
                       kAudioObjectPropertyElementMain)
        XCTAssertEqual(VolumeTracker.resolveMuteElement(hasMainMute: false, hasChannel1Mute: true), 1)
        XCTAssertNil(VolumeTracker.resolveMuteElement(hasMainMute: false, hasChannel1Mute: false))
    }

    // MARK: Hauptregler: Verhalten unveraendert

    func testMainControlAllPairsUnity() {
        XCTAssertEqual(applies(pairs([0, 2, 4, 6]), .main), [false, false, false, false])
    }

    func testMainControlMatchesLegacyBoolForm() {
        let outputs = pairs([0, 4]) + pairs([0], uid: otherUID)
        let legacy = FanOutEngine.computeSlotAppliesVol(
            outputs: outputs, defaultOutputUID: defaultUID, defaultHasHardwareVolume: true)
        XCTAssertEqual(applies(outputs, .main, channels: nil), legacy)
        let legacySoftware = FanOutEngine.computeSlotAppliesVol(
            outputs: outputs, defaultOutputUID: defaultUID, defaultHasHardwareVolume: false)
        XCTAssertEqual(applies(outputs, .software, channels: nil), legacySoftware)
    }

    // MARK: Nur Kanalregler

    /// Kern von W2: Paar 1/2 laeuft ueber die Hardware (kein Doppeln),
    /// Paar 3/4 und hoeher bekommen `vol` in Software.
    func testChannelOnlyPair12HardwareHigherPairsSoftware() {
        XCTAssertEqual(applies(pairs([0, 2, 4]), .channels([1, 2])), [false, true, true])
    }

    func testChannelOnlyWithoutChannel2PairOneIsSoftware() {
        XCTAssertEqual(applies(pairs([0]), .channels([1])), [true])
    }

    /// Ungerader Offset: Kanal 2/3 mischt geregelt (2) und ungeregelt (3).
    func testMixedSlotGetsSoftwareVolume() {
        XCTAssertEqual(applies(pairs([1]), .channels([1, 2])), [true])
    }

    func testOddOffsetOnRegulatedChannelsOnlyIsUnity() {
        // Offset 1 auf einem Geraet, dessen Kanaele 2 und 3 geregelt sind.
        XCTAssertEqual(applies(pairs([1]), .channels([2, 3])), [false])
    }

    func testMonoDeviceChannel1Regulated() {
        XCTAssertEqual(applies(pairs([0]), .channels([1]), channels: 1), [false])
    }

    func testUnknownChannelCountRequiresBothChannels() {
        XCTAssertEqual(applies(pairs([0]), .channels([1]), channels: nil), [true])
        XCTAssertEqual(applies(pairs([0]), .channels([1, 2]), channels: nil), [false])
    }

    func testOffsetBeyondChannelCountGetsSoftwareVolume() {
        XCTAssertEqual(applies(pairs([8]), .channels([1, 2]), channels: 8), [true])
    }

    func testNegativeOffsetGetsSoftwareVolume() {
        XCTAssertEqual(applies(pairs([-1]), .main), [false], "Hauptregler ignoriert den Offset wie bisher")
        XCTAssertEqual(applies(pairs([-1]), .channels([1, 2])), [true])
    }

    /// Unbelegter Zustand (Tracker gehoert zu einem anderen Geraet): leere Menge.
    func testEmptyRegulatedSetDampsEverything() {
        XCTAssertEqual(applies(pairs([0, 2]), .channels([])), [true, true])
    }

    func testForeignDevicesAlwaysGetVolume() {
        let outputs = pairs([0, 2], uid: otherUID)
        for control: DefaultVolumeControl in [.main, .software, .channels([1, 2]), .channels([])] {
            XCTAssertEqual(applies(outputs, control), [true, true], "\(control)")
        }
    }

    func testSoftwareModeAllPairsGetVolume() {
        XCTAssertEqual(applies(pairs([0, 2, 4]), .software), [true, true, true])
    }

    // MARK: Verdrahtung bis zum Faktor

    /// Bei vol 0.2 bekommt Paar 3/4 eines Geraets mit Kanalreglern 0.2 statt 1.0,
    /// Paar 1/2 bleibt bei 1.0 (seine Hardware daempft), kein vol².
    func testSlotTargetSVChannelOnly() {
        let flags = applies(pairs([0, 2]), .channels([1, 2]))
        XCTAssertEqual(FanOutEngine.slotTargetSV(vol: 0.2, slotIndex: 0, slotAppliesVol: flags, gain: 1), 1.0)
        XCTAssertEqual(FanOutEngine.slotTargetSV(vol: 0.2, slotIndex: 1, slotAppliesVol: flags, gain: 1), 0.2,
                       accuracy: 1e-6)
    }

    /// Stummschaltung (vol 0, auch ueber einen Kanal-Mute codiert) stummt jedes
    /// Paar, gleich ob Hardware- oder Software-Zweig.
    func testMuteSilencesAllPairsInEveryMode() {
        for control: DefaultVolumeControl in [.main, .software, .channels([1, 2]), .channels([])] {
            let flags = applies(pairs([0, 2, 4]) + pairs([0], uid: otherUID), control)
            for i in flags.indices {
                XCTAssertEqual(
                    FanOutEngine.slotTargetSV(vol: 0, slotIndex: i, slotAppliesVol: flags, gain: 1), 0,
                    "\(control) slot \(i)")
            }
        }
    }

    /// Der Faktor eines Default-Slots ueberschreitet nie das, was die Hardware
    /// nachweislich daempft: fuer jeden Slot mit 1.0 liegen alle beschriebenen
    /// Kanaele in der geregelten Menge.
    func testUnityOnlyWhenAllWrittenChannelsRegulated() {
        let regulatedSets: [Set<Int>] = [[], [1], [1, 2], [2, 3], [1, 2, 3, 4]]
        for regulated in regulatedSets {
            for count in [nil, 1, 2, 6] as [Int?] {
                for offset in -1...6 {
                    let flag = applies(pairs([offset]), .channels(regulated), channels: count)[0]
                    if !flag {
                        let written = FanOutEngine.slotChannels(channelOffset: offset, deviceChannelCount: count)
                        XCTAssertFalse(written.isEmpty)
                        XCTAssertTrue(written.isSubset(of: regulated),
                                      "offset \(offset) count \(String(describing: count)) set \(regulated)")
                    }
                }
            }
        }
    }

    func testSlotChannels() {
        XCTAssertEqual(FanOutEngine.slotChannels(channelOffset: 0, deviceChannelCount: 2), [1, 2])
        XCTAssertEqual(FanOutEngine.slotChannels(channelOffset: 4, deviceChannelCount: 6), [5, 6])
        XCTAssertEqual(FanOutEngine.slotChannels(channelOffset: 0, deviceChannelCount: 1), [1])
        XCTAssertEqual(FanOutEngine.slotChannels(channelOffset: 5, deviceChannelCount: 6), [6])
        XCTAssertEqual(FanOutEngine.slotChannels(channelOffset: 2, deviceChannelCount: nil), [3, 4])
        XCTAssertEqual(FanOutEngine.slotChannels(channelOffset: 2, deviceChannelCount: 0), [3, 4])
        XCTAssertEqual(FanOutEngine.slotChannels(channelOffset: -1, deviceChannelCount: 2), [])
    }
}
