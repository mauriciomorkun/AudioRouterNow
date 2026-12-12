# AudioRouterNow: Release Notes

## How to read this document

Each release contains **two sections**:

- **For Everyone**, Plain language. What changed, whether it affects you, and what (if anything) you need to do.
- **For Power Users**, Technical details: root causes, implementation notes, affected components. Skip this if you just want to know if you should update.

---

## v3.4.6, September 26, 2026
_Direct download, macOS 11 or later, Apple Silicon_

### For Everyone

**If AudioRouterNow never opened on your Mac, this is the release that fixes it.**

On macOS versions older than the machine the app was built on, AudioRouterNow did not
start. Not slowly, not with an error: nothing happened at all. No window, no menu bar
icon, no message. Double-clicking it appeared to do nothing.

The cause was in the build process, not in the app itself. The app ships with its own
copy of Python, and that copy was accidentally built in a way that marked it as
requiring a very recent macOS. macOS then refused to load it before the app could run
or report anything. The download page has said "macOS 11 or later" since the first
release. For the affected builds that was not true, and this release is the first one
where it is.

If you previously downloaded AudioRouterNow and it seemed to do nothing when you opened
it, download this version and try again. Nothing on your Mac needs to be cleaned up
first, and your settings are kept.

**Second fix: automatic updates had never worked.**

AudioRouterNow has carried a built-in updater since 3.4.0, and it had never once
started. It failed instantly on every launch, wrote one line into a log file nobody
reads, and said nothing. From the outside this is invisible, because an updater that
finds nothing and an updater that never runs look exactly the same: like nothing at all.

This matters to you in one practical way. **If you already have an older version
installed, it will not tell you about this release.** The updater in your copy is dead,
and repairing it in the new version cannot reach back into the old one. You have to
download this one by hand, once. From 3.4.6 onward you will be notified normally.

Apart from these two fixes, nothing changed. Routing, volume handling and the driver
behave exactly as in 3.4.5.

### For Power Users

#### Root cause

`legacy-v3/installer/build.sh` selected its interpreter with:

```bash
PYTHON=$(command -v python3)
```

On the build machine that resolved to Homebrew's Python. Homebrew compiles its
interpreter against the system it is installed on, so its deployment target follows the
build machine rather than the project's documented minimum. PyInstaller then copies that
interpreter, its extension modules and its dylibs into the bundle unchanged.

Measured on the shipped 3.4.5 bundle:

| Item | Value |
|------|-------|
| `Contents/Frameworks/Python` | `LC_BUILD_VERSION`, `platform MACOS`, `minos 26.0` |
| Offending Mach-O files in the bundle | 57 |
| Interpreter actually bundled | Homebrew Python 3.14 (`Frameworks/python3__dot__14/`) |
| Documented minimum | macOS 11.0 |

`dyld` rejects a load command whose `minos` exceeds the running system, and it does so
during image loading, before any application code executes. That is why the failure is
completely silent. It is also invisible from the build machine, where the condition is
always satisfied, which is why it survived from 3.4.0 through 3.4.5.

Reported by a user running macOS 12.7.6.

#### Fix

| Change | Detail |
|--------|--------|
| Interpreter pinned | `/Library/Frameworks/Python.framework/Versions/3.13/bin/python3`, the python.org framework build. Its arm64 slice declares `minos 11.0`, its x86_64 slice `LC_VERSION_MIN_MACOSX 10.13`. The build aborts with the download URL if it is absent. |
| Single declared minimum | `MACOS_MIN_VERSION` is declared once, in `legacy-v3/engine/version.py`. The build script, the PyInstaller spec and both Makefiles derive it from there, so the value the gate compares against, the value macOS reads at launch and the value the compiler stamps into the binaries cannot drift apart. One exception is deliberate and named in `version.py`: `legacy-v3/driver/resources/Info.plist` is copied verbatim and still carries the number by hand. |
| Foreign venv rejected | `venv_matches_interpreter()` compares `home` in `pyvenv.cfg` against the pinned interpreter's directory. A venv from another interpreter keeps using that interpreter's standard library, so a leftover would have defeated the pin silently. Mismatches are discarded and rebuilt. |
| Deployment target gate | `check_minos_gate()` runs after PyInstaller and before signing. It walks every Mach-O file in the bundle, reads every slice's target, collects all violations and fails with the complete list. |

#### Notes on the gate

A universal binary reports one load command per slice, and the two forms are not
interchangeable. The python.org build carries `LC_VERSION_MIN_MACOSX` with a `version`
field of 10.13 on x86_64 and `LC_BUILD_VERSION` with a `minos` field of 11.0 on arm64.
Both are read. A target lower than the declared minimum is never a fault, since such
binaries also run on newer systems, so only higher values are treated as violations. The
`version` line that appears inside an `LC_BUILD_VERSION` block belongs to the linker
tool, not to the target, and is ignored.

The gate runs after the driver, the helper and `Sparkle.framework` are in place, so all
of them are covered. Checking the `.app` also covers the DMG, which contains that bundle
unchanged and no other Mach-O files.

#### Dependency check

All dependencies resolve on Python 3.13 with no pins: `pyobjc-core` 12.2.2 and
`pyobjc-framework-Cocoa` 12.2.2, both `macosx_10_13_universal2`, `rumps` 0.4.0 (pure
Python), and the `pyinstaller` 6.22.3 bootloader, also `macosx_10_13_universal2`. All are
at or below the declared minimum.

#### The updater had never started

Found while testing the fix above, not reported by anyone.

`updater.py` called `SPUUpdater.startUpdater:` and unpacked the result into a pair. The
measured signature is `b'B@:^@'`: a `BOOL` return and an `NSError **` that carries no
output-parameter marking. PyObjC only applies that marking automatically to selectors
ending in `error:`, and ships no metadata for third-party frameworks. So the call
returned a plain boolean, the unpacking raised, the exception was caught and logged, and
Sparkle never ran. Every launch since 3.4.0.

Two changes. The metadata is registered explicitly, after the framework loads and before
any `SPUUpdater` method is bound, which turns the argument into `o^@` and restores the
real `NSError`. And the call site now accepts either shape, so this line cannot again be
the single reason updates die quietly, whatever a future PyObjC does with the signature.

Before trusting the fix, the rest of the chain was checked separately, because the
failure had been hiding everything behind it: the feed returns HTTP 200, the
`SUPublicEDKey` in `Info.plist` is identical to the signing key, and `sign_update
--verify` returns 0 for a real signature and 1 for a forged one.

A second gate was added next to the deployment target one. It compares the public key in
the built `Info.plist` against the signing key, since a mismatch would make every
installed client reject every update in silence, and it asserts the selector exposes its
error as an output parameter. An unreadable keychain is a warning rather than a failure:
being unable to look is not evidence of a mismatch. Both checks were tested against
failure cases before being trusted, not only against the passing one.

The fix counts as proven from the fetch, not from the code change. The appcast is in the
URL cache of the installed build at 7140 bytes, the exact size the server returns, timed
to the second `SULastCheckTime` records.

#### Limits of this release

The gate proves a necessary condition: nothing in the bundle demands a system newer than
macOS 11.0. Had it failed, the app could not possibly have started. It is not a
sufficient condition, because a correct deployment target says nothing about a library
calling an API introduced in a later macOS. This release should therefore be read as
"fixed by measurement", with runtime confirmation on a pre-26 system still outstanding.

The updater fix carries no such caveat. It was demonstrated end to end on an installed
build, which is why `auto_updates` could be restored in the Homebrew cask, in a separate
commit, so the claim and its evidence sit together in the history.

---

## AudioRouterNow 4.1.1 (Build 13), December 12, 2026
_Mac App Store, macOS 14.4 or later, tested on Apple Silicon_

> **Status: released. Live since 12.12.2026 (uploaded 08.12.2026).** Released in App Store Connect by the developer; the iTunes lookup for the GB storefront showed 4.1.1 at 09:32 UTC on 12.12.2026, other storefronts may update later. The work record is in [`docs/v4.1.1/`](docs/v4.1.1/).

### For Everyone

#### The panel is centered on macOS Tahoe

On macOS Tahoe the content of the panel could sit closer to the left edge than to
the right, with a dark strip at the right end of the waveform. The panel content
is now centered, the waveform reaches both edges, and the title in the header stays
readable.

#### English labels on the device cards

Two statistics on the device cards were shown in German. They now read "Latency"
and "Buffer".

#### Volume on interfaces with a main volume control

If you route to two pairs of the same multi-channel interface (for example
outputs 1&2 and 5&6) and that interface is your Mac's sound output with a main
hardware volume control, the second pair got the system volume twice and could be
much quieter than the first, especially at low system volume. Every pair of such
an interface now follows its volume control once. This was checked by ear on one
interface, not measured. Interfaces without a hardware volume control are not
affected by this change.

#### Interfaces with volume controls only per channel

Some interfaces only have a volume control per channel. On those, pairs above
1&2 keep following the system volume in software, and a mute on channel 1 now
silences every pair.
When in doubt the app turns a pair down rather than up. If the interface also
lowers such a pair in hardware, it can be clearly quieter than pair 1&2, for
example about 20 dB at 10 % system volume. It is never louder.

#### Known issues, not fixed in this update

On some multi-channel interfaces, the routed sound can be clearly quieter than the
original signal. When you add or remove an output pair or device during playback,
the original signal can be heard at its normal level for about a second. Both are
being looked into.

#### Launch at Login is reset after the update

If you had "Launch at Login" turned on, the update turns it off. This is
intentional and works the same way as in 4.1: the app links its consent to run at
login to the exact build it was granted for. To turn it back on, open
AudioRouterNow from the menu bar icon and check "Launch at Login" in the footer.
Your routing settings and volume levels are kept.

### For Power Users

#### Volume on the second pair (CASE-004-B)

`FanOutEngine.computeSlotAppliesVol` skipped software volume only for the default
device slot at channel offset 0. A second pair on the same device inherited the
hardware attenuation and still got the software factor on top, so it played at
volume squared. Slots are now matched on the device UID alone, so every pair of
the default device with a main volume control (element 0) gets factor 1.0 and the
hardware supplies the attenuation once. That element 0 scales every channel of the
device is an assumption, not a measurement (checked by ear on one device). Covered
by `VolumeScalingTests`. In software mode (no hardware volume control) every slot
gets the software factor before and after this change, so the level there is
unchanged from 4.1.

#### Known issues: original signal during a rebuild, lower level

The change above does not remove the short boost on adding or removing a pair. The
process tap uses `.mutedWhenTapped`
(`FanOutEngine.swift`). `updateOutputs` tears down the aggregate and its IOProc,
waits 200 ms and rebuilds; while nobody reads the tap, macOS sends the original
signal to the hardware (`CATapDescription.h`). If the routed path is quieter than
the original, this gap is heard as a jump to the original level for roughly half a
second to a second. `restartRouting` has the same gap. Separately, a tester reported
a constant lower level on a multi-channel interface (volume control type not yet
confirmed); the cause
is open (stereo mixdown of the global tap, the app's software volume, or the system
volume of another default device are the candidates). Both are not changed in this
build. Analysis and measurement plan: `docs/v4.1.1/17-analyse-feedback-2-und-plan.md`.

#### Devices with per-channel volume only (W2)

With CASE-004-B alone, a device exposing volume only per channel (no element 0)
would have given every pair factor 1.0, although `VolumeTracker` only reads
channel 1 and writes channels 1 and 2. Pairs above that could play unattenuated.
`VolumeTracker.resolveVolumeControl` now reports which channels are provably
hardware controlled (`.main`, `.channels([1, 2])` or `[1]`, `.software`), and
`computeSlotAppliesVol` gives factor 1.0 only if every channel a slot writes is in
that set. If the tracker's device does not match the default output read during
the build, all default slots get the software factor. Mute is read on element 0,
or on channel 1 if the device only has per-channel mute. No change in the IOProc.
Covered by `VolumeControlChannelsTests`. No such device was available, so the
branch is verified by unit tests only. Known limit: the system volume keys act on
the device's preferred channel layout (`AudioHardwareService.h`), so pairs above
1&2 may be attenuated in hardware too and then play at volume squared, which is
20·log10(vol) below pair 1&2 (for example about 20 dB at 10 %), never
louder. Further known limits: the volume control type is determined only when the
default device changes; if the tracker's device ID does not match during a rebuild,
pairs of a device with a main volume control also play at volume squared until the
next rebuild; the call site and reading mute on channel 1 have no tests of their
own.

#### Panel layout on Tahoe (Bug 1b)

The footer reported an ideal width above the 292 pt the panel offers. The root
container grew to about 339 pt and was centered in the 320 pt panel, which moved
everything 9.5 pt to the left. The panel width is now fixed, and the footer
picks one of three layouts with `ViewThatFits` (one regular row, one tighter row,
two rows). The geometry lives in `PanelLayout.swift` and is covered by
`PanelLayoutTests`. On the developer's Mac (macOS 26.7.3, routing active, default
text size) the cards measured 28/28 px from both edges, against 9/47 px in 4.1.
Larger text, the always-visible scroll bar setting and very long device lists
were not checked on a device for this update.

#### Waveform and header (Bug 1a, Bug 2)

The waveform is drawn in screen coordinates with the newest sample anchored at the
right edge (`WaveformGeometry.swift`, `WaveformGeometryTests`). The header title
and icon use a fixed light colour instead of a vibrancy-dependent style.

---

## AudioRouterNow 4.1 (Build 11), November 26, 2026
_Mac App Store, macOS 14.4 or later, tested on Apple Silicon_

> **Status: released. Live since 26.11.2026 (submitted 24.11.2026).** The work record is in [`docs/v4.1/`](docs/v4.1/).

### For Everyone

#### A scrollable device list and a start/stop button at the top

With many outputs configured (for example BlackHole 64ch together with a
multi-channel interface, which can add up to 45 rows or more), the panel used to
grow past the screen and the start/stop button in the footer could end up out of
reach. The device list now scrolls, capped at a fixed height, while the footer
stays visible below it. The start/stop button now sits at the top of the panel,
directly below the status line and outside the scroll view, so routing can be
started or stopped without reaching the footer. It is the only start/stop button
in the panel.

#### A clearer footer

The footer is now a single row. The support control shows a heart and the word
"Support" so its purpose is clear at a glance; it opens the optional tip jar, which
unlocks nothing. Hovering a footer control shows a short in-window note describing
what it does.

#### The "Add device" menu marks outputs that are already added

While routing, outputs that are already in the list appear with a checkmark and are
greyed out instead of looking selectable. When every output of every connected
device is added, the menu shows a single note, "All outputs are added".

#### Solo per output

While routing is active, each output now has a solo button. Tapping it plays only
that output and silences the others; tapping it again releases solo. Soloing
several outputs plays all of them and silences the rest. Solo is session-only and
resets when you stop routing. It does not touch the volume you have set for each
device: when you release solo, the silenced outputs come back at exactly their
previous levels.

#### Fewer unnecessary audio interruptions

Two causes of short audio gaps are addressed:

- The sample rate listener now checks whether the rate actually changed before it
  restarts the engine. macOS sometimes announces a sample rate change that is not
  one; those no longer cause a restart.
- A device that briefly disconnects and reconnects within the settle window no
  longer forces a restart. If it comes back within the settle window, the
  pending restart is discarded and the engine keeps running on the same session.
  Whether audio stays audibly uninterrupted depends on the hardware and can only
  be confirmed on a real device.

Both improvements depend on how the hardware behaves and are best confirmed on a
real device.

#### Launch at Login is reset after the update

If you had "Launch at Login" turned on in AudioRouterNow 4.0.1, the update
will turn it off. This is intentional. The app links its consent to run at
login to the exact build number it was granted for, so that an update can
never keep launching without fresh confirmation.

To turn it back on: open AudioRouterNow from the menu bar icon and check
"Launch at Login" in the footer. A short confirmation prompt will appear.
Nothing else changes; your routing settings and volume levels are kept.

#### Wording

The App Store description was updated to remove an unverifiable superlative. This
is a metadata change in App Store Connect only.

#### Many outputs work like few

Per-device volume, Solo and the level meters now work for every configured output,
not just the first 16. The engine can route to up to 255 configured outputs at once
(plus the default output). Trying to add a 256th configured output shows a message
in the panel instead of silently ignoring the request. These changes are covered by
unit tests; whether audio stays correct with 45 or more real outputs has not been
confirmed with hardware.

#### The wave stays put under Solo

The header wave previously shrank when Solo was active. For example, soloing one of
three equally loud outputs reduced the wave height to a third of its normal value.
The wave now ignores Solo; the level meters on the individual device cards still show
silence for silenced outputs.

---

## AudioRouterNow 4.0.1 (Build 10), October 13, 2026
_Mac App Store, macOS 14.4 or later, Apple Silicon_

> **Status: released.** Live on the Mac App Store since 13.10.2026 (submitted to App Review on 09.10.2026). Build 10 supersedes build 9. Two additional defects were found after build 9 was uploaded to App Store Connect, and are fixed here. Build 9 was never submitted to App Review. Full account in [`docs/v4.0.1/08-submission-log.md`](docs/v4.0.1/08-submission-log.md).

### For Everyone

**Build 10 adds two fixes on top of the crash fix and volume fix from build 9.**

#### A volume jump when plugging in headphones

While AudioRouterNow was actively routing audio, plugging in headphones caused a
brief but noticeable volume spike. The new device's stored volume level was read
immediately, but the routing engine did not finish reconfiguring for another two
seconds. During that window the higher headphone volume was applied to speakers that
were not expecting it.

The fix makes AudioRouterNow wait until the reconfiguration is complete before
adopting the new device's volume. While waiting, muting still works as normal, and
moving the volume slider still takes effect.

#### New: a way to route only to selected devices

Previously AudioRouterNow always kept the built-in speakers in the audio path, even
if you had not selected them. If you chose an external interface as your only
output, the speakers played alongside it.

A new toggle in the footer of the menu (the speaker icon with a slash) switches to
exclusive mode. When on, only the devices you selected receive audio. The built-in
speakers stay silent unless you add them to your selection. The toggle is off by
default, so your existing setup is unaffected.

### For Power Users

#### CASE-007: settle-freeze in `VolumeTracker`

Root cause: `VolumeTracker.onDefaultDeviceChanged()` updates `volumeScale` in under
1 ms. `DeviceLifecycleManager.scheduleRestart()` triggers an engine rebuild after a
2-second debounce. During that window the IOProc applies the new, higher volume
against a slot layout that still reflects the old device. This is the transient
counterpart to CASE-004: the same `slotAppliesVol` coupling that caused the
stationary volume defect also causes a transient burst on device transition.

Fix: a `freezeActive` flag in `VolumeTracker`. When `onDefaultDeviceChanged` fires,
the flag is set and `volumeScale` is frozen at its current value.
`buildAndStartAggregate` creates a fresh `VolumeTracker` and calls `start()`, which
clears the freeze. A 4-second deadline (`DispatchWorkItem`) clears it
unconditionally if the rebuild does not arrive in time. Mute passes through (`vol
== 0` skips the gate), and `setSystemVolume` lifts it for deliberate user input.

The pure function `shouldAdoptVolume(isFreezeActive:vol:isMuted:isUserIntent:)` is
the decision core, tested by `VolumeFreezeTests.swift` (9 cases). Two mutation
probes confirm test effectiveness: removing the gate fails 2 tests, removing the
mute bypass fails 3 tests.

Changed: `VolumeTracker.swift` only. `FanOutEngine`, `DeviceLifecycleManager`,
`EngineController` and the IOProc path are unchanged.

#### CASE-008: exclusive routing via conditional default-slot attachment

Root cause: `FanOutEngine.buildAndStartAggregate` always appended `defaultOutputUID`
as a write slot regardless of user selection. With `.mutedWhenTapped` suppressing the
native signal path, ARN is the only writer, so the default output always received
audio. No code path set a gain of zero or called `kAudioDevicePropertyMute` on the
default slot.

Fix: new pure function `shouldAppendDefaultSlot(hasResolvableUserOutputs:
exclusiveRouting:)`. When `exclusiveRouting` is true and at least one user-selected
device resolves, the default slot is not appended. The default output is then
silenced by the existing tap mute. When the selection is empty or all devices fail
to resolve, the default slot is appended as before (passthrough guarantee
preserved).

`EngineController` gains `@Published var exclusiveRouting: Bool` (persisted under
key `arn.v4.exclusiveRouting`, default `false`), with a warm restart in `didSet`.
`start(outputs:exclusive:)` and `updateOutputs(_:exclusive:)` take the new
parameter (default `false` preserves all existing call sites).

Known constraint: in exclusive mode with only Bluetooth or AirPlay outputs (all
transport rank 4), `electMasterUID` falls back to the first resolvable user UID as
clock master. Rank-4 clock masters have degraded stability (adaptive buffer, no
stable own clock). The condition is logged (`L1: rank-4 device elected master via
fallback, clock stability degraded`) and pinned by
`testElectMasterAllRankFourReturnsFallback`.

Changed: `FanOutEngine.swift` (slot logic, slot ordering extracted to pure function),
`EngineController.swift` (`exclusiveRouting` property, footer toggle wiring),
`MenuBarView.swift` (footer toggle). IOProc, `DelayLine`, `SlotGains` and
`PeakMeters` unchanged.

---

## AudioRouterNow 4.0.1 (Build 9), September 27, 2026
_Mac App Store, macOS 14.4 or later, Apple Silicon_

> **Status: superseded by build 10.** Build 9 was uploaded to App Store Connect on
> 1 October 2026. Two additional defects (CASE-007, CASE-008) were found and fixed
> on 6 October, raising the build number to 10. Build 9 was never submitted to App
> Review. See the build 10 entry above.

### For Everyone

**This fixes a crash, corrects the volume of the device you are listening on, and adds a way to report bugs from inside the app.**

#### Routing made your main output too quiet

If you routed audio while your Mac's volume was set low, the device you normally
listen on played quieter than it should have. Other outputs were fine. The lower
the volume, the bigger the gap: at 30 percent it was around 10,5 dB, which is a
lot, and at full volume there was no gap at all, which is why it was easy to miss.

The cause was that the app applied your volume setting a second time, on top of
the one the device applies itself. It now leaves that to the device.

This was found because a user in the MacRumors thread measured it instead of just
describing it, and set exact volume levels while doing so. That is what made the
cause provable rather than a guess.

**Muting is also more robust now.** Previously silence on your main output
depended on the device's own mute reaching through the routing setup, which was
never actually established. The app now enforces it itself.

- **Fixed a crash.** Some users saw the app quit unexpectedly. The cause was in the animated waveform at the top of the menu, not in the audio routing itself: the animation kept running at full speed even when the menu was closed, and under rare conditions an invalid audio measurement could reach the drawing code. Both are fixed.
- **Better battery behaviour.** The waveform animation now runs only while audio is actually being routed, and stops completely as soon as you stop routing. Previously it ran continuously for as long as the app was open, whether or not anything was playing and whether or not anyone was looking at it.
- **New: report a bug from the app.** A small ladybug icon in the footer opens a pre-filled email with your app version, macOS version and Mac model already filled in, so you do not have to look any of it up. If you have no mail app set up, it opens GitHub Issues instead.

> **Please note: you need to re-enable "Launch at Login" once.**
>
> If you had "Launch at Login" turned on, this update switches it off and you have to turn it on again. This is not a bug. AudioRouterNow deliberately ties that setting to the exact app version it was granted for, so that an app update can never silently keep starting your Mac's audio routing without you agreeing to it again. It is a one-time click in the menu footer.

**Privacy note on the bug report button:** the email includes your app version, build number, macOS version, Mac model, how many outputs you have configured, and whether routing is currently on. It does **not** include the names of your audio devices, because those are often named after their owner. Nothing is sent anywhere until you press send in your own mail app.

### For Power Users

Full record: [`docs/v4.0.1/`](docs/v4.0.1/). It covers the crash analysis, every decision with its reasoning, the three discarded approaches and why each failed, and what is still unverified.

#### Root cause: three defects in the panel render path

**1. The timeline outlived the panel.** `MenuBarExtra(.window)` does not tear down its view tree when the panel closes, and there is no reliable SwiftUI `onDisappear` for it. Both of these therefore ran unbounded for the entire app lifetime:

| Consumer | Rate | Ran while panel was closed |
|----------|------|---------------------------|
| `TimelineView(.animation)` in `WaveHeaderView` | up to 60 fps | yes |
| `.task` device poll in `MenuBarView` | every 3 s | yes |

The crash frame is `__NSWindowGetDisplayCycleObserver`, AppKit's per-window display cycle. `TimelineView(.animation)` registers an observer exactly there.

**2. Infinity, not NaN.** `FanOutEngine` collects per-column min/max with `if s < wMin` / `if s > wMax`. `NaN` fails both comparisons and can never enter the ring buffer. `Infinity` wins both and enters cleanly. One `Inf` sample makes the normalisation divisor `Inf`, and `Inf / Inf` is `NaN`, so every derived y-coordinate becomes `NaN`. The existing guard read:

```swift
if yMin - yMax < 1 { /* collapse to zero line */ }
```

`NaN < 1` is false, so the corrective branch was skipped precisely when it was needed, and the `NaN` went straight into a `CGPoint`.

`.drawingGroup()` is treated as an amplifier rather than a cause (it moves drawing into its own Metal render pass) and was deliberately left in place pending a reproduction measurement.

**3. The waveform could not scroll smoothly, by arithmetic.** The IOProc pushes one column per CoreAudio callback: 44100 / 512 is about 86.1 per second, and at 2 pt per column that is 172.2 pt/s. A 60 fps redraw would need 2.87 pt per frame, which is not a multiple of the 2 pt column width. The picture advanced by one column on some frames and two on others. This is structural, not an implementation weakness, and raising the frame rate does not help. It was tried, from 20 fps to 60 fps, with no improvement.

#### Two discarded approaches, recorded on purpose

The first two attempts kept `TimelineView` and tried to pause it on panel visibility. Both shipped to a test build and both failed the same way: the waveform froze while the panel was open and visible, with level meters and the callback counter still updating beside it.

- **Key window status.** Wrong question. A window can be visible without being key, and for an `LSUIElement` app that is the normal case: clicking the menu bar item shows the panel without necessarily activating the app. `@Environment(\.controlActiveState)` in the pause condition made it worse for the same reason.
- **`occlusionState`.** Notification-backed and semantically correct, but unreliable for this panel in practice.

The conclusion that survived: the window state of a `MenuBarExtra` panel is not a dependable source, and the fix should not need it.

#### Implementation

**`WaveClock` and `WaveNormalizer` (new, `AudioRouterNow4/UI/WaveClock.swift`)**
- `WaveClock` is a tiny `@MainActor ObservableObject` whose `tick` the wave poll advances. Deliberately **not** a `@Published` on `EngineController`: any change there re-evaluates the whole panel tree (device cards, meters, footer), which at 60 Hz is far more work than redrawing one canvas. Only `WaveHeaderView` observes this object
- `WaveNormalizer` holds the normalisation reference across frames. It is a reference type because the `Canvas` draw closure cannot mutate a view struct, and writing to it deliberately does not invalidate the view, which would loop. Fast attack (0.5), slow release (0.04, about 0.4 s at 60 fps), the same shape as the level meters. Reset when routing stops

**`EngineController`**
- `wavePollTask` now ticks at 60 fps, but calls `updateWaveEnergy()` only every third pass. The EMA constants there (attack 0.55, release 0.10) are tuned for 20 Hz; running them at 60 Hz would make the level meters behave three times as fast
- `waveformSnapshot(count:)` replaced by `waveformFrame(count:)`, which returns samples and scroll phase from a single lock section

**`WaveHeaderView`**
- `TimelineView` removed entirely. The canvas redraws on `WaveClock.tick`, which only advances while routing is active and stops when `stopRouting()` cancels the poll. No display cycle observer is registered, and no window state is consulted
- Consequence accepted: the idle sine is static rather than drifting. It is decoration with no signal behind it
- Sub-pixel scroll: one column more than visible is requested, the drawing is translated left by `phase * step` on a clipped copy of the context, so the zero line stays put
- Canvas entry guard against degenerate layout sizes: `guard size.width.isFinite, size.height.isFinite, size.width >= 1, size.height >= 1 else { return }`
- Minimum-height check restated positively, so the safe branch is the default:
  `guard yMax.isFinite, yMin.isFinite, yMin - yMax >= 1 else { /* zero-line tick */ continue }`

**`WaveformBridge`**
- Measures its own push interval and smooths it (EMA, alpha 0.1, about 100 ms at 86 Hz). Deliberately self-measuring rather than taking sample rate and buffer size from the engine: it then stays correct if either changes, and needs no new wiring through three layers
- Intervals outside 0.5 ms to 250 ms are discarded so that a warm restart or a pause cannot poison the average. The timestamp is still updated, otherwise the next measurement would include the gap
- `CACurrentMediaTime()` inside the existing `os_unfair_lock` section, no second lock. It is `mach_absolute_time()` underneath: no syscall, no allocation. This file is otherwise off limits; the exception is recorded here on purpose
- Samples and phase come from one call, which also rules out a push landing between two reads and making the waveform jump back a column
- Injectable clock, so the phase logic is testable without real waiting. 14 swift-testing cases in `WaveformPhaseTests.swift`

**`WaveformGeometry` (new, `AudioRouterKit`)**
- `sanitize(_:)` maps non-finite values to 0 and clamps to [-1, 1]
- `normalizationAmplitude(_:)` skips non-finite values instead of letting them poison the divisor; the result is always finite and >= 0, including for empty input
- Uses `isFinite`, not `isNaN`, for the reason given above
- Lives in the kit (testable without a UI bootstrap) and runs on the MainActor **after** the ring buffer. The realtime IOProc path is untouched
- 13 swift-testing cases in `WaveformGeometryTests.swift`

**`MenuBarView`**
- The device poll is **not** gated. A gate existed in the discarded approaches and was removed with them: it depended on the same unreliable visibility signal, and a gate that wrongly locks freezes the device list. Enumerating every 3 s matches 4.0.0 behaviour and is the smaller harm
- `onAppear` calls `refreshAvailableDevices()` once explicitly so the list is current the moment the panel opens

**`EngineController.openBugReport()`**
- `mailto` via `URLComponents`, opened with `NSWorkspace.open`, the same sandbox-compatible pattern already used by `openTCCSettings()`
- Hardware model via `sysctlbyname("hw.model", …)`; CoreAudio behaviour and buffer sizes differ across model lines
- Device names excluded (frequently contain real names). `ProcessInfo.systemUptime` excluded: required-reason API, would force a `PrivacyInfo.xcprivacy` entry for negligible diagnostic value
- Falls back to GitHub Issues when `NSWorkspace.open` returns false

#### Launch at Login consent reset

`CURRENT_PROJECT_VERSION` 7 → 8. `hasValidLaunchAtLoginConsent()` compares the stored consent build against `CFBundleVersion`, so consent granted under build 7 is now invalid and `ensureLoginItemCompliance()` unregisters the Login Item on first launch. Existing users must re-enable the toggle once. This is the intended mechanism under Guideline 2.4.5(iii), not a side effect of the bump.

#### Still open

- The raw `.ips` was never available. Every defect here was derived from the code and is independently justified, but that this fixes *the reported* crash is unverified. Only the crash statistics over the coming weeks can answer that
- Reproduction was never achieved. The crash came from one device out of 21, on macOS 26.6.2. The display cycle frame points at a screen-specific condition (external monitor, refresh rate mismatch, display sleep, resolution change)
- `.drawingGroup()` keep-or-remove decision deferred until a reproduction measurement exists
- Residual frame-timing jitter: `Task.sleep` guarantees only a minimum duration and the poll shares the MainActor with the whole UI, so frame spacing varies by a few milliseconds. `CVDisplayLink` would fix that and is a different mechanism from the crashed one, but it is deprecated on recent macOS and was judged too large a change for a patch release
- Runtime verification was done by hand on a debug build: panel opened and closed repeatedly with music playing, waveform present every time, level meters unchanged, routing stop settles the animation

---

## AudioRouterNow 4 (v4.0.0, Build 4.0.0), July 24, 2026
_Mac App Store, macOS 14.2 or later, Apple Silicon_

### For Everyone

**AudioRouterNow is now on the Mac App Store, no driver, no admin password, no restart.**

AudioRouterNow 4 is a complete rewrite from the ground up in Swift. It does everything v3 did, routes your Mac's audio to multiple outputs at once, but it now installs in seconds from the App Store without asking for your password or installing any driver.

**What's new:**

- **No driver installation.** v4 uses a new Apple technology called Process Taps, which is built into macOS 14.2. No HAL plugin, no kernel extension, no "allow from System Settings." Just launch and go.
- **Bluetooth output lock.** A small lock icon (🔒) in the footer prevents macOS from switching your audio output when Bluetooth headphones connect. Your routing keeps running without interruption. On by default, one click to disable.
- **Bluetooth volume keys fixed.** Volume keys now correctly track Bluetooth devices (AirPods, Sony WH-1000XM, Bose QC, and others). Previously the keys had no effect on certain Bluetooth devices while routing.
- **Live waveform.** The menu shows a real-time level meter so you always know audio is flowing.
- **Optional Tip Jar.** If AudioRouterNow saves you time, you can buy a Coffee ☕ ($1.99) or Beer 🍺 ($4.99), entirely optional, the app is fully free without it.

**Requirements:** macOS 14.2 (Sonoma) or later, Apple Silicon.  
If you're on macOS 11–14.1, [v3.4.6](https://github.com/mauriciomorkun/AudioRouterNow/releases/tag/v3.4.6) still works and is still maintained for critical fixes.

### For Power Users

#### Architecture Change: HAL Plugin → Process Tap

| Aspect | v3 (legacy) | v4 (App Store) |
|--------|------------|----------------|
| Audio capture | HAL AudioServerPlugin (virtual device) | `CATapDescription` / Process Tap API |
| Helper process | `AudioRouterNowHelper` (C daemon) | None, single-process, in-process IOProc |
| Driver installation | Required (`/Library/Audio/Plug-Ins/HAL/`) | None |
| Sandbox | No | Full App Store sandbox |
| Admin password | Required (driver install) | Never |
| Min macOS | 11.0 (Big Sur) | 14.2 (Sonoma) |
| License | GPL-3.0 | Apache 2.0 |

#### Key Implementation Details

**FanOutEngine (`AudioRouterKit`)**
- `ProcessTapCapture` taps the system mix via `AudioObjectSetPropertyData(kAudioHardwarePropertyProcessTapList)`, no HAL plugin, no ring buffer, no SHM
- `FanOutEngine` owns an in-process Aggregate Device; IOProc runs on CoreAudio's realtime thread
- Volume applied per-sample via `volumeTracker.volumeScale` with 20 ms gain ramp to prevent clicks
- Channel count derived from `kAudioDevicePropertyStreamConfiguration` per output device

**VolumeTracker, Bluetooth fix (commit `799d185`)**
- `findVolumeElement()` probes `kAudioObjectPropertyElementMain` (element 0) first, then channel 1, then channel 2
- Bluetooth devices (AirPods, Sony WH-1000XM, Bose QC) only expose volume on per-channel elements, element 0 returns `errSecItemNotFound`
- Software-volume mode for devices with no `kAudioDevicePropertyVolumeScalar` at any element
- Channel 2 mirroring: writing volume to element 1 also writes to element 2 for stereo symmetry
- `removeDeviceListeners()` called before `volumeElement` reassignment in `updateDevice()`, listener symmetry guaranteed

**DeviceLifecycleManager, Stable Output Mode (commit `dfc720d`)**
- `handleDefaultOutputChanged()` checks `lockEnabled` + `lockedDefaultUID` before scheduling restart
- If locked device ≠ new default: `setDefaultOutputDevice(uid: locked)` via `AudioObjectSetPropertyData(kAudioHardwarePropertyDefaultOutputDevice)`, sandboxed, public HAL API
- After successful revert: `lastDefaultOutputUID = locked`, triggers guard on next callback, prevents loop
- If locked device is gone (e.g. physically disconnected): `lockedDefaultUID = newUID`, fall-through to normal restart

**EngineController, UserDefaults persistence (commit `231d5d9`)**
- `lockOutputDevice: Bool`, `object(forKey:) as? Bool ?? true` (NOT `bool(forKey:)` which returns `false` for missing key, default would be OFF instead of ON)
- `startLifecycle()` calls `setOutputLock(enabled:lockedUID:)` with current `FanOutEngine.currentDefaultOutputUID()` on every engine start

**Thread safety**
- `VolumeTracker`: all mutable state behind `DispatchQueue(label: "VolumeTracker", qos: .userInteractive)`
- `DeviceLifecycleManager`: `DispatchQueue(label: "DeviceLifecycle", qos: .userInitiated)`, sync snapshots for IOProc reads
- `@MainActor` boundary: `EngineController` publishes to SwiftUI via `@Published`, no direct UI calls from CoreAudio threads

**Audit:** Single-pass Fable 5 audit, all 5 checks PASS (thread safety, listener symmetry, loop prevention, BT volume fallback, App Store sandbox). No second iteration required.

---

## v3.4.5, September 18, 2026

### For Everyone

**Fixes driver installation failing on first launch, while the app reported success.**

On Macs where no audio plug-in had ever been installed, the folder the driver goes into (`/Library/Audio/Plug-Ins/HAL/`) does not exist. The installer copied the driver into that folder without creating it first, so the copy failed. Worse, the app then told you the installation had worked. Routing simply never started, with nothing on screen explaining why.

This release creates the folder before copying, and the app now tells you the truth if the installation fails, including the exact commands to check and fix it, and where to find the log.

If you ever installed AudioRouterNow and it never routed any audio, this is very likely why. Install 3.4.5 and run the driver installation again.

### For Power Users

| Fix | Component | Root Cause | Resolution |
|-----|-----------|------------|------------|
| **Driver install aborts with ENOENT** | `legacy-v3` installer (script path and fallback path) | `cp` does not create parent directories. On systems with no pre-existing HAL plug-in, `/Library/Audio/Plug-Ins/HAL/` is absent and the copy aborts. | `mkdir -p` on the target directory before the copy, in both paths. |
| **Failure reported as success** | installer script exit code | The script ended with `echo`, so its exit status was always 0 regardless of whether `cp` succeeded. The error check `cp -Rf … \|\| exit 1` was committed in `7f951d4` but never shipped. | 3.4.5 is the first release that actually contains the error check. |
| **Self-contradictory dialog** | post-install verification | The dialog read *"The driver was installed but is missing at the expected path"*, which told the user nothing actionable. | States that the installation failed, prints the `ls -la` diagnose and `sudo mkdir -p` workaround commands, points to the log. Real state of both paths is written to the log. |

**Reported by:** GitHub Issue [#1](https://github.com/mauriciomorkun/AudioRouterNow/issues/1). **Commit:** `8251570`

> **Note:** the root cause was inferred from the code and never reproduced locally, so the issue stays open until the reporter confirms the fix.

---

## v3.4.4, June 30, 2026

### For Everyone

**Fixes audio routing to certain devices with special characters in their internal ID.**

A small number of audio interfaces report an internal device identifier that contains non-Latin characters (for example, certain Pebble V3 units whose identifier embeds characters from their serial number). On those devices, AudioRouterNow could fail to start routing, the device was detected but never engaged. This release fixes that.

No action required. Update normally.

### For Power Users

| Fix | Component | Root Cause | Resolution |
|-----|-----------|------------|------------|
| **Non-ASCII UID** | `engine/helper_client.py` (`_send_no_lock`) | `json.dumps(payload)` serialised non-ASCII UIDs as `\uXXXX` escapes (`ensure_ascii=True` default). The C helper's `parse_outputs` mini-parser copied these literally, so `find_device_by_uid()` could not `strcmp`-match against the device's real UTF-8 UID. | `json.dumps(payload, ensure_ascii=False)`, sends raw UTF-8 bytes. The helper response path already emits/consumes UTF-8, so both directions are now symmetric. |

**Reported by:** a user in the MacRumors thread (CASE-001, post #18). **Audit:** dual independent Opus audit, both PASS in round 1. **Commit:** `eb021d7`

---

## v3.4.3, June 30, 2026

### For Everyone

**The persistent menu is now on by default, and the uninstaller no longer freezes.**

This release makes the improved menu interface (which stays open while you work) the standard experience for all users, including those updating from an earlier version. It also fixes the uninstaller, which could freeze the app for 30+ seconds and sometimes fail to quit afterward.

- **Persistent menu for everyone.** The menu that stays open while you select devices, change sample rates, or explore settings is now the default for all users, including those who had already installed an earlier version. No configuration needed.
- **Uninstaller no longer freezes.** Clicking "Uninstall AudioRouterNow…" previously caused a long freeze (macOS spinning wheel, 30+ seconds) because the uninstall process ran on the app's main thread. It now runs in the background, the menu bar shows "Uninstalling…" and the app quits cleanly once done.
- **Double-click protection on Uninstall.** Since the menu stays open, it was possible to accidentally trigger the uninstaller twice. This is now prevented.

No action required. Update normally.

### For Power Users

| Fix | Component | Root Cause | Resolution |
|-----|-----------|------------|------------|
| **NSPopover as default** | `engine/config.py` | `use_popover_menu` defaulted to `False`; new installs always received the legacy NSMenu. | Default flipped to `True` in both the `AppConfig` dataclass field and `from_dict()`. |
| **One-time migration** | `engine/config.py` | Existing users had `use_popover_menu: false` already persisted in `~/.audiorouter/config.json`; a default change alone wouldn't reach them. | `popover_migrated` flag added to `AppConfig` (default `True` for new installs; `False` sentinel for legacy configs). On first load of a pre-3.4.3 config (key absent → `data.get("popover_migrated", False)` = `False`), `from_dict()` forces `use_popover_menu=True` and sets `popover_migrated=True`. `load_config()` immediately persists via `save_config()` to survive force-quit/crash. After migration, a manual `use_popover_menu: false` is respected (no re-override). |
| **Uninstall main-thread freeze** | `engine/menu_bar_app.py` | `_uninstall()` called `first_launch.uninstall_all()` synchronously on the main thread. `uninstall_all()` contains `time.sleep(2.0)` + `subprocess.run(osascript + killall coreaudiod, timeout=60)`, together ~30 s of main-thread blocking → macOS spinning wheel, `rumps.quit_application()` not reached reliably. | `_uninstall()` now starts a daemon worker thread (`arn-uninstall`) that runs `uninstall_all()`. A `rumps.Timer` (0.3 s interval) in `_uninstall_poll_result()` collects the result on the main thread and calls `quit_application()`. `os._exit(0)` added as a 3 s hard-exit fallback (triggered only if `terminate_()` somehow doesn't propagate). `killall coreaudiod` shell command is unchanged. |
| **Reentrancy guard** | `engine/menu_bar_app.py` | NSPopover stays open after a click, making it possible to invoke `_uninstall()` a second time while the worker is already running, spawning a second thread and a second osascript admin prompt. | `self._uninstalling` flag checked at entry; set on entry, cleared on cancel/error in `_uninstall_poll_result()`. Success path quits the app, so no reset needed there. |

**Audit:** All fixes passed dual Opus audit (`@root-cause-analyst` + `@validator`, parallel, both Opus) in a single iteration with zero critical and zero major issues. One cosmetic finding (`getattr` fallback) resolved in cleanup commit.

**Commits:** `55bf7f0` (NSPopover default), `60331cd` (uninstall background thread), `6101587` (reentrancy guard + audit cleanup), `5d43f06` (one-time migration v3.4.3), `6689cfb` (getattr simplification)

---

## v3.4.2, June 29, 2026

### For Everyone

**Audio reliability fixes plus a friendlier, more informative menu.**

This release fixes two audio issues that could leave secondary outputs silent, and reworks the menu so it stays open while you work and explains its own status.

**Audio fixes:**

- **All your outputs are now audible after routing.** When AudioRouterNow takes over your system audio, it now carries your current volume level across to every device it routes to, instead of leaving them at whatever (sometimes silent) hardware level they were set to. Outputs you've deliberately set loud are left exactly as they are.
- **No more brief drop-outs when adding a third output.** On setups with three or more audio outputs (common on Mac mini), adding another output could cause the others to cut out for about ten seconds while macOS reconfigured its audio transport internally. AudioRouterNow now rides through that transition smoothly. Genuine audio failures are still recovered automatically.

**Menu & status improvements:**

- **The menu stays open while you set things up.** Previously the dropdown closed after every single click, so selecting several outputs or changing sample rates meant reopening it again and again. The menu now stays open as you work and closes when you click away.
- **The menu bar icon no longer cries wolf.** If one of your configured devices is unplugged but audio is still routing fine to the others, the icon now stays green instead of turning orange. It only turns orange when no outputs are available at all. The menu still notes "(N unavailable)" so you stay informed.
- **New: Help → Status Guide.** A built-in colour legend explains exactly what 🟢 green, 🟡 orange, and 🔴 red mean and when each appears, no need to guess or look it up.

No action required. Update normally.

### For Power Users

#### Audio fixes

| Fix | ID | Component | Root Cause | Resolution |
|-----|----|-----------|------------|------------|
| **W2-1** | H7 | `engine/audio_device_control.py`, `engine/menu_bar_app.py` | When "Audio Router" becomes the system default, `set_default_output_volume()` drives only the virtual device's `volume_q16`. Physical fan-out targets retain their frozen HW volume (often near zero), silence despite a working IOProc. The reporter confirmed: pre-selecting the internal speaker (already loud) → audible; U3277WB/Pebble V3 (frozen low) → silent. | `get_device_volume_scalar()` / `set_device_volume_scalar()` read/write per-device HW volume via `kAudioHardwareServiceDeviceProperty_VirtualMainVolume` (falling back to `kAudioDevicePropertyVolumeScalar` per channel). `equalize_volume_after_switch(prev_level, target_uids)` called at all three switch sites: reads previous default's level before switch, sets virtual device to that level after switch, raises any physical target below `LOW_VOLUME_THRESHOLD` (15%) to `raise_to` (or `COMFORTABLE_FALLBACK_VOLUME` = 50% if prev level itself was sub-15%). Devices without software volume control are skipped silently (`get_device_volume_scalar` returns -1.0). Devices ≥15% are left untouched (user intent preserved). All CoreAudio calls on main thread; CFStrings released. |
| **W2-2** | H8 | `engine/healer.py`, `engine/menu_bar_app.py` | Adding `BuiltInSpeakerDevice` as a 3rd output to the AVAudioSession forces coreaudiod to restart the IOWorkLoop (`HALC_ProxyIOContext:1593 "ending the transport"`), transiently stalling already-running outputs. The healer's 1600 ms stall window (`1000 ms` soft-stall + `3×200 ms` persist polls) detected this as a real failure and called `reconnect_output`, producing a visible ~10 s "Output removed/re-added" churn cycle. | `notify_output_added()` in `Healer` records `time.monotonic()` of each genuine output add (detected by set-diff in `_apply_active_outputs`). Grace-period check in `_process_output` suppresses `reconnect_output` for `GRACE_PERIOD_S = 2.0 s` after any add, provided `ioproc_age_ms ≤ HARD_STALL_MS` (5000 ms). Hard stalls (device truly gone) still heal immediately even during the window. State is thread-safe under the existing `self._lock`. |

**Audit:** Both audio fixes passed two independent line-by-line audits (SuperClaude `root-cause-analyst` + Claude `validator`, both Opus) in a single iteration with zero critical and zero major issues.

#### UI / UX changes

| Change | ID | Component | Detail |
|--------|----|-----------|--------|
| **NSPopover menu** | `use_popover_menu` | `engine/menu_bar_app.py` | The rumps/`NSMenu` dropdown is replaced by a persistent `NSPopover` toggled from the `NSStatusItem`, gated behind a `use_popover_menu` flag. The popover stays open across clicks (multi-device selection, sample-rate changes, Help navigation) and dismisses only on outside click (transient behavior). All callbacks and dynamic updates preserved; all AppKit calls guarded to the main thread. |
| **NSPopover hardening** | 3 warnings | `engine/menu_bar_app.py` | Follow-up audit fixes: (1) status rows are clickable inside the popover, `restart_helper` / `reinstall_driver` / `switch_audio` dispatched via `action_key`; (2) the status line updates live while the popover is open (`refresh()` in `_update_status_ui()`, main-thread safe); (3) flicker guard on icon toggle, if the popover is shown, close only (no reopen), with a 0.15 s monotonic debounce against the `popoverDidClose_` transient-dismiss race. |
| **NSPopover checkbox fix** | UX | `engine/popover_menu.py`, `engine/menu_bar_app.py` | All `Row` items defaulted to `kind="item"`, which `_viewForRow_` rendered as `NSSwitchButton` (checkbox). Pure action items (Quit, Status Guide, Open documentation, Check for Updates, Save Diagnostic Report, Uninstall, Support, System Audio toggle, footer) do not have a persistent checked state and looked wrong with checkboxes. Added `kind="action"` row type rendered as borderless `NSButton` (plain text, no checkbox). Toggle items (output devices, sample rates, safe mode) keep `kind="item"` and their checkbox. |
| **Channel pairs always visible** | UX | `engine/menu_bar_app.py` | Channel-pair sub-rows (Ch 1-2, Ch 3-4, Ch 5-6) for multi-channel devices previously only appeared after the device was activated, making the channel-selection feature invisible to users who hadn't yet tried a multi-channel device. Sub-rows now render at all times, greyed-out (`enabled=False`) when the parent device is inactive. Activating the device enables them. `selected` flag guarded with `is_active and` to prevent stale checkmarks. |
| **Icon colour logic** | UX | `engine/menu_bar_app.py` | Menu bar icon stays green when ≥1 output is active and routing works, even if a configured device is unavailable. Turns orange only at zero available outputs. Status text keeps the `(N unavailable)` counter for transparency. Fixes the misleading orange icon that alarmed users while audio was working fine. |
| **Status Guide** | UX | `engine/menu_bar_app.py` | New `Help → Status Guide` item opens a native `NSAlert` colour legend describing all three icon states (🟢 routing active, 🟡 warning, 🔴 error) with the specific scenarios that trigger each. |

#### Build & assets

| Change | Component | Detail |
|--------|-----------|--------|
| **Single-source version** | `engine/version.py`, `installer/AudioRouterNow.spec`, `installer/build_local.sh`, `driver/resources/Info.plist` | Four independent hardcoded version strings replaced by true single-source derivation from `engine/version.py` (`APP_VERSION = "3.4.2"`). The spec reads `APP_VERSION` via `exec()`; `build_local.sh` reads it via `sed` and adds a version-gate that fails on divergence; the driver `Info.plist` is set to `3.4.2`. Found and fixed during the Wave-2 local build audit (2 audit iterations, both PASS). |
| **Logo assets** | `assets/logo/` | Brand logo set added: Inline and Stacked variants in Black and White, each as SVG + PNG. |
| **Config merge-save** | `engine/config.py` | `save_config()` previously overwrote the JSON file with only the fields known to `AppConfig`, silently dropping any keys added by newer app versions. If the older installed app saved config (e.g. after a sample-rate change), `use_popover_menu` and future flags were lost. Fix: read existing file first, spread unknown keys, then overwrite known fields, forward-compatible with all future flag additions. |

**Commits:** `722ee69` (W2-1 + W2-2), `6b05285` (case analysis + fix plan), `da2b5d8` (icon colour), `00e4084` (Status Guide), `767d147` (NSPopover), `390bc53`/`dda961c` (NSPopover hardening), `3b57f14` (single-source version), `7901afc` (NSPopover checkbox fix), `db5db60` (config merge-save), `83ef0d1` (logo assets), `730e4a1` (channel pairs always visible)

---

## v3.4.1, June 25, 2026

### For Everyone

**Improved feedback, status display, and diagnostics.**

This release addresses issues discovered from user feedback: the app's status indicator was showing "Routing active" even when no audio was actually routing, device names could silently disappear from the menu, and some error messages were shown in German regardless of system language.

- **Accurate routing status**, The status indicator now reflects whether audio is actually flowing, not just whether a device was selected. If routing fails, you'll see a clear error state instead of a misleading green icon.
- **Missing devices are now visible**, If a device you had selected is no longer available (e.g. unplugged), it now appears marked as unavailable in the menu instead of silently disappearing.
- **Diagnostic report improved**, The built-in diagnostic report now includes system audio state and fan-out status, making it easier to identify audio issues.
- **English error messages**, All user-visible error messages are now in English.

### For Power Users

| Fix | ID | Component | Root Cause | Resolution |
|-----|----|-----------|------------|------------|
| **H2** | Status-UI | `engine/menu_bar_app.py` | Status string read `_active_device_names` (saved selection) not `resp['active']` (real IOProc state). Showed "Routing active, 2 devices" even when fan-out was dead. | 7-state matrix reading `status['active']`, `is_audio_router_default()`, and `ioproc_calls` progression. |
| **H5** | Stale-Config | `engine/menu_bar_app.py` | Devices missing from current HAL scan were silently skipped at `menu_bar_app.py:1230`. | Missing devices marked `⚠ unavailable` in menu + N/M counter in status line. |
| **i18n** | | `audio_device_control.py`, `first_launch.py`, `diagnostic.py` | User-facing error strings were hardcoded in German. | All user-facing strings translated to English. |
| **Diagnostic** | Fan-out | `diagnostic.py` | Diagnostic report had no visibility into whether fan-out IOProcs were actually running. | New `SYSTEM AUDIO STATE` and `FAN-OUT` sections added; reports `active[]`, `ring_frames`, `ioproc_calls`. |

**Commits:** `7521f0b`, `a7265bd`, `7115a60`, `68ec5ec`

---

## v3.4.0, June 13, 2026

### For Everyone

**Critical fix: No audio after fresh installation.**

After a fresh install from the DMG, AudioRouterNow appeared to run correctly (green icon, output device selected, system audio set to Audio Router) but produced no sound. This release fixes the root cause, and also prevents "zombie helper" processes (leftover old helper binaries from previous installations) from silently blocking audio on update.

- **Audio now works after fresh installation**, A macOS-specific limitation made it impossible for the audio driver to access the shared memory channel that carries audio between components. The driver was silently dropping all audio frames.
- **Audio clock deadlock resolved**, Even after the access issue, a circular dependency in the audio timing mechanism prevented audio from flowing. The clock now runs freely, as recommended by Apple's CoreAudio documentation.
- **Zombie helper prevention**, If an old helper process from a previous version is still running after an update, the app now detects it, shuts it down, and starts a fresh one automatically.
- No action required beyond updating. All fixes are automatic on first launch.

### For Power Users

| Fix | Component | Root Cause | Resolution |
|-----|-----------|-----------|-----------|
| **I-1** | Helper (C) | `fchown()`/`fchmod()` on POSIX SHM FDs return EINVAL on macOS, SHM kept `gid=staff/0660`. Driver host (`_coreaudiod`) not in `staff` group → `shm_open(O_RDWR)` EACCES → `gSHMRing=NULL` → all frames dropped silently. | `umask(0)` + `shm_open(O_CREAT, 0666)`. `fchown`/`fchmod`/`getgrnam` removed. Security preserved by `magic`/`version`/`size` ring integrity checks (C-1). |
| **I-2** | Driver (C) | `GetZeroTimeStamp` derived `sampleTime` from `gFramesWritten`. Circular deadlock: HAL won't call WriteMix until clock advances; clock only advances when WriteMix writes frames. | Freely running `mach_absolute_time()` clock from `gAnchorHostTime` (set at `StartIO`). Matches Apple NullAudio reference. P0-C ticksPerFrame fallback and H-4/H-5 timeline seed preserved. |
| **I-3** | Helper (C) | `Makefile` set `ARN_HELPER_VERSION "3.2.0"`; fallback `#define` was `"3.1.2"`. Neither matched `APP_VERSION = "3.3.1"`. | Both updated to `"3.3.1"`. |
| **I-4** | Engine (Python) | `_find_helper_binary()` tried PyInstaller bundle before HAL path. After a `sudo cp` binary update the bundle still held the old binary → split-brain: old helper read stale SHM segment, new driver wrote to new segment → no audio. | HAL path (`/Library/Audio/Plug-Ins/HAL/…`) now has priority. Bundle is fallback only. `HAL_HELPER` constant introduced. |
| **I-5** | Engine (Python) / Helper (C) | No version negotiation between app and helper. Old helpers had no `version` field in `get_status`, running a stale helper after an update was undetectable. | `ensure_running()` calls `_check_helper_version()` before accepting a live helper. `get_status` now always includes `"version": ARN_HELPER_VERSION` (both ready/not-ready branches). Helpers below `MIN_HELPER_VERSION = "3.3.0"` are shut down and re-spawned. `g_helper_version[]` constant and `#ifndef ARN_HELPER_VERSION` fallback moved to compile-unit start so the build succeeds without `-D` flag (e.g. Driver Makefile path). |
| **I-6** | All components | First DMG build shipped all binaries still reporting `3.3.1` (Helper, App `CFBundleShortVersionString`) and `1.0.0` (Driver `Info.plist`). Version was never bumped before the build. Verified by post-install runtime audit (Fable agent, Jun 12). | Version bumped to `3.4.0` in all four canonical sources: `helper/Makefile` (`-DARN_HELPER_VERSION`), `helper/AudioRouterNowHelper.c` (both `#ifndef` fallback and legacy define), `driver/resources/Info.plist` (`CFBundleShortVersionString` + `CFBundleVersion`), `installer/AudioRouterNow.spec` (`version`, `CFBundleVersion`, `CFBundleShortVersionString`). I-5 zombie-detection now unambiguously distinguishes v3.3.x from v3.4.0 at runtime. |

### Post-Install Verification (Jun 12, 2026)

Runtime audit performed after fresh DMG install confirmed all fixes active:

| Component | Verified |
|-----------|---------|
| SHM permissions | `0666 world-rw`, I-1 confirmed |
| IOProc clock | 33 k+ stable calls, `ioproc_age_ms: 8`, zero deadlock, I-2 confirmed |
| Helper spawn path | HAL path used, SHA-256 HAL = Bundle, I-4 confirmed |
| Version negotiation | Socket returns `"version": "3.4.0"` ≥ MIN, I-5 confirmed |
| Zombie processes | None (Z-status check clean) |
| Error logs | `helper.err` 0 bytes, `helper.log` clean |
| Audio routing | 2 active routes (Komplete Audio 6 MK2 Ch1-2 + Ch3-4), `underruns: 0`, `stalls: 0` |

---

## v3.3.1, June 11, 2026

### For Everyone

- **Better security**: The audio data channel between AudioRouterNow's components is now strictly private, other user accounts on the same Mac can no longer access it.
- **Stability**: Fixed a theoretical race condition in the self-healing module that could have caused crashes under very specific timing conditions.
- No action required. Update normally.

### For Power Users

| Fix | Component | Description |
|-----|-----------|-------------|
| **H-1** | Helper (C) | Removed dead `coreaudiod_watchdog_tick()` function, unreachable since F6 removed the call site in v3.3.0. Also removed `find_coreaudiod_pid()`, `read_proc_cpu_ns()`, `outputs_stop_all_thread()` and three unused includes (`sys/sysctl.h`, `sys/proc_info.h`, `libproc.h`). |
| **H-2** | Helper (C) | POSIX SHM now uses `0660 + gid _coreaudiod` (resolved dynamically via `getgrnam()`, fallback 202) instead of `gid 61` (localaccounts). Only the owner process and `_coreaudiod` can access the audio ring buffer. |
| **H-4/H-5** | Driver (C) | `GetZeroTimeStamp outSeed` now uses an atomic counter `gTimelineSeed` (incremented on `StartIO` and `PerformDeviceConfigurationChange`) instead of a hardcoded `1`. Correct per macOS HAL spec for multi-device timeline sync. |
| **H-6** | Engine (Python) | `Healer` class now uses `threading.Lock` in all public methods. Fixes a race condition between `process()` (health-poll thread, 200 ms) and `reset_all()` (UI timer thread, 500 ms). |

---

## v3.3.0, June 11, 2026

### For Everyone

**Freeze-Prevention & Security release, prevents system freezes, fixes an audio startup deadlock, and hardens the app against malformed shared memory.**

After a hard reboot caused by the app freezing the entire system during teardown, a full root-cause analysis identified 15 issues. All are fixed.

What changed for you:

- **System freeze on force-quit no longer possible**, killing the app while audio was routing could cause the audio subsystem to spin at 100% CPU, freezing the entire machine. The audio helper now has a hard 5-second exit deadline with a guaranteed kill path.
- **Audio starts reliably after launch**, a logic error introduced in the previous patch caused the health monitor to silently never contact the Helper on startup, leaving all auto-recovery inactive from the first second.
- **Menu bar never freezes when Helper is unresponsive**, the 0.5s UI timer now reads from a background cache instead of making live system calls.
- **Installation is safer on multi-user Macs**, the driver install script now uses a unique temp file name (no predictable path an attacker could pre-create).
- **SHM size validation**, the audio driver now validates the shared memory segment size before mapping it. A malformed or too-small segment previously could cause a system-wide audio crash (coreaudiod SIGBUS). Now the driver safely skips invalid segments.

**Who is affected:** All users. Update by reinstalling from the new DMG.

---

### For Power Users

**Root Cause of the System Freeze (11. Juni 2026):**
1. Python app killed → Helper orphaned (`start_new_session=True`)
2. SIGTERM → `pthread_join` hung: `volume_poll_thread` blocked in Mach-IPC to degraded coreaudiod
3. Additional kills had no effect (handler only set `g_running=0`)
4. `sudo killall coreaudiod` → HAL clients froze; new coreaudiod loaded plugin with device-clock race
5. `GetZeroTimeStamp` returned rate≈0 → coreaudiod RT-thread busy-spun → system freeze

| Fix | Component | Root Cause | Resolution |
|-----|-----------|-----------|-----------|
| F1 | Helper (C) | No kill-path for stuck pthread_join | Double-SIGTERM → `_exit(1)`; `SIGALRM` + `alarm(5)` as hard 5s backstop |
| F2 | Helper (C) | `outputs_stop_all()` called before flag-file → Watchdog never fired | Flag-file → `g_watchdog_tripped=1` → `outputs_stop_all` in detached pthread |
| F3 | Driver (C) | `GetZeroTimeStamp` returned rate≈0 when no IO → coreaudiod RT busy-spin | Fallback to `mach_absolute_time()` when `gFramesWritten=0`; hybrid-clock clamp |
| F4 | Python | Helper survived after SIGTERM timeout | SIGKILL escalation: terminate→2s→`proc.kill()` |
| F5 | Helper (C) | Double-`munmap` race between signal handler and watchdog | `atomic_exchange(&g_ring, NULL)` before `munmap` |
| F6 | Helper (C) | `proc_pid_rusage()` in volume_poll_thread could block → `pthread_join` hung | Entire coreaudiod CPU-poll section removed |
| F7/M1 | Helper (C) | `set_rt_priority()` Mach-IPC call could hang | Function removed entirely |
| F8 | Python | `ping()` on rumps main thread → 5s freeze when Helper unresponsive | Replaced with `_cached_status(max_age=1.5)` |
| F9 | Python | Lock file open had TOCTOU race | `os.open(O_RDWR\|O_CREAT)` + `os.fdopen` + seek/truncate |
| N6 | Driver (C) | `gDeviceIsRunning` stuck at 0 after Zombie-Helper StopIO | Guard removed; `gSHMRing != NULL` is sole guard; self-heal on WriteMix |
| MC-5 | Python | `~/.audiorouter` created with mode 0755; C-Helper requires 0700 | `_ensure_secure_base_dir()`: `mkdir(0o700)` + `os.chmod(0o700)` |
| K1 | Python | `_health_poll_loop` guard prevented `get_status()` when `alive=False` → permanent deadlock | Loop restructured: `get_status()` always called first |
| H1 | Helper (C) | `process_hotplug_removals` / `sr_reinit_all_outputs` raced with in-flight `output_add` | Both skip `active=false` slots; local `new_proc_id` committed under lock |
| H3 | Python | `log_out`/`log_err` FDs never closed after `Popen()` | `try/finally` closes parent FDs immediately after spawn |
| H4 | Python | Healer + trip notifications not reset on Helper respawn | `healer.reset_all()` + `_notified_trips.clear()` on alive `False→True` |
| H5 | Python | Shell-injection in install/uninstall paths | All path interpolations replaced with `shlex.quote()` |
| H6 | Build | `HELPER_DST` hardcoded to `Contents/Frameworks/` (wrong for PyInstaller 6.x) | `find(1)` locates binary dynamically |
| H7 | Python | Install script at predictable `/tmp/.arn_install.sh` without `O_EXCL` | `tempfile.mkstemp()`, unique temp file, `O_CREAT\|O_EXCL` internally |
| H8 | Python | `is_audio_router_default()` (CoreAudio Mach-IPC) on 0.5s UI timer tick | Cached in health-poll thread (`_router_is_default`); timer reads cache |
| C1 | Driver (C) | `mmap` without `fstat` size check → SIGBUS in coreaudiod if SHM too small | `fstat` guard at all 3 mmap sites; close+skip if `st_size < ARN_SHM_SIZE` |
| P12 | Build | PyInstaller 6.x corrupts FAT→arm64 thinning (magic `0xCF→0xAA`) | `target_arch=None` in spec; `lipo -thin arm64` post-process guard |

**Commits:** `ecffc53` `7e2d3a0` `50166d4` `b6c7228`

---

## v3.2.1, June 11, 2026

### For Everyone

**Post-release hotfix, fixes installation failure and no-audio on first launch.**

- **First-launch "Helper Error" fixed**, `~/.audiorouter` permissions 0755 vs required 0700
- **No audio on first use fixed**, `gDeviceIsRunning` race after kill-9
- **Installation wizard no longer hangs at 95%**, PyInstaller FAT-binary corruption

---

### For Power Users

| Fix | Component | Root Cause | Resolution |
|-----|-----------|-----------|-----------|
| MC-5 | Python | `~/.audiorouter` created 0755 by umask; Helper requires 0700 | `_ensure_secure_base_dir()` |
| N6 | Driver | `gDeviceIsRunning` stuck at 0 after Zombie-StopIO | Guard removed, self-heal added |
| P12 | Build | PyInstaller 6.20.0 corrupts arm64 magic byte | `target_arch=None` + `lipo` post-process |

---

## v3.2.0, June 10, 2026

### For Everyone

**Stability & Security release, smoother hot-plug, tighter internals, and a cleaner codebase.**

If you've ever noticed a half-second of silence on your primary audio output when *another* device was unplugged, this release eliminates that completely. All other changes are under the hood, the app should feel identical, but behave better under edge-case conditions.

What's new:

- **Hot-plug silence eliminated**, removing or adding any audio device no longer interrupts outputs that weren't involved. Previously, every device change could briefly restart all active IOProcs (≤85 ms silence). Now each output only restarts when it personally needs to.
- **Pre-roll halved to 43 ms**, the brief silent buffer that fills before a new device starts playing was mistakenly calculated as 85 ms due to a samples-vs-frames mix-up. Corrected to the intended 43 ms.
- **No more stale audio on sudden clock drift**, if a device's audio clock drifts sharply beyond tolerance, the engine now outputs clean silence instead of replaying old stale frames.
- **Shared memory hardened**, the inter-process memory segment that carries audio data is now created with tighter OS-level access permissions. The correct Unix group (`localaccounts`, which includes both your user account and the macOS audio subsystem) is set at creation time.
- **Lag auto-recovery**, if an output falls more than 90% of the ring buffer behind (e.g. after a system sleep or extreme CPU load), it now automatically re-syncs instead of staying stuck behind.
- **Numerous small fixes**, mute toggle correctness, sample-rate selection, circuit breaker logic, health check startup grace period, and more (see Power Users section for full list).

**Who is affected:** All users benefit. No action required.

---

### For Power Users

**Architecture: Tombstoning replaces Swap-Remove**

The most significant change is in `output_remove_locked()` in the C Helper. Previously, removing a device output used swap-remove, the last slot was moved into the freed slot. This forced all moved IOProcs to be destroyed and re-registered with their new pointer, causing every uninvolved output to re-arm its pre-roll (85 ms silence). The new approach marks the freed slot as a tombstone (`uid[0] = '\0'`), leaving all other slots in-place. IOProcs for uninvolved outputs never see any interruption.

Key counters: `g_n_outputs` is now a monotone high-water-mark; `g_n_active_outputs` tracks the actual live count. This eliminates bugs KC-1, HC-1, HC-2, and ARC-2 entirely.

**Full list of fixes applied in this release:**

| Fix | Component | Summary |
|-----|-----------|---------|
| KC-1 | Helper | Swap-remove forced moved-IOProc restart → eliminated by tombstoning |
| KC-2 | Helper | `g_deferred_unmap_timestamp_ns`: 150 ms grace before `munmap` prevents SIGBUS when IOProc holds old `g_ring` pointer |
| KC-3 | Helper | `frac_ridx_reset_pending` (bool) → `frac_ridx_reset_gen` (uint32 generation counter), eliminates lost-update race between volume thread and IOProc |
| HC-1 | Helper | Tombstoning: IOProcs for uninvolved outputs never restart on device change |
| HC-2 | Helper | `src_frac_ridx` of moved output no longer force-reset (no more move = no more reset) |
| HC-4 | Helper | Generation counter (KC-3) closes HC-4 race variant, same fix, two races addressed |
| H1 | Python | Mute toggle: `set_muted(current > 0.0)` → `set_muted(not get_default_output_muted())`, reads actual mute state instead of volume proxy |
| H3 | Python | Sample-rate selection: picks the rate with maximum device coverage instead of hardcoded 48 kHz fallback |
| H4 | Python | Drift persistence: 3 consecutive polls required before persisting (grace period eliminates transient drift false-positives) |
| M1 | Python | Circuit breaker: `failures` counter only incremented on actual failure (was also incrementing on success); eviction after 2 consecutive misses |
| M4 | Python | Media-key volume changes use a worker thread + queue, no more per-keypress thread spawns |
| M5 | Python | Health monitor: 3-iteration startup grace period before emitting "critical" state |
| M6 | Python | Trip notifications use `breaker_name(uid, ch_offset)` API instead of searching `sh.outputs` |
| M7 | Helper | `shutdown()`, `proc.wait()/terminate()/kill()` moved outside lock; only socket send runs under lock |
| ARC-2 | Helper | Eliminated by tombstoning (no more output moves → no more force src_frac_ridx reset) |
| ARC-3 | Python | New device debounce: reported only after 2 consecutive scans (~4 s); removals still immediate |
| ARC-5 | Helper | Lag-eviction: output > 90% ring capacity behind → forced re-sync via generation mechanism |
| N2 | Python/C | Unused imports removed across `healer.py`, `health.py`, `helper_client.py`, `diagnostic.py` |
| N3 | Python | `_notified_trips: set` initialized in `__init__` (was lazy `hasattr` init) |
| N4 | Python | `device_manager.refresh()` now fires `on_devices_changed` callback when changes detected |
| N5 | Python | `_format_sample_rate()` extracted as `@staticmethod`, deduplicates kHz formatting across menu |
| Batch 6 | Helper | `write_full()` partial-write loop; `parse_int_strict()` replaces all `atoi()`; `sigaction` with SA_RESTART; `shm_connect()` validates capacity+channels |
| Batch 7 | Helper | SHM: `shm_open(…, 0660)` + `fchmod(0660)` + `fchown(fd, -1, 61)`, gid 61 = `localaccounts` group (contains both user uid 501 and `_coreaudiod` uid 202) |
| Batch 8 | Helper | `active_buf` 4096→16384, `resp` 8192→24576; JITTER_TOLERANCE path outputs silence not stale data; non-interleaved nFrames uses `mNumberChannels`; `g_outputs_generation` counter for watchdog-race detection |
| Pre-roll | Helper | `ARN_PREROLL_FRAMES = ARN_RING_CAPACITY / 8u` (2048 frames = 43 ms @ 48 kHz), was `/4u = 4096 frames = 85 ms` due to samples-vs-frames confusion |
| Infra | Python | `engine/version.py`, single source of truth for version number; all modules import from here |

**Commits:** `3206ee3` (M-fixes nachtrag), followed by version bump commit

**Full technical documentation:** DOKUMENTATION.md, Kapitel 46.

---

## v3.1.2, June 9, 2026

### For Everyone

**New: Send a diagnostic report to the developer with one click.**

If you're experiencing an issue, audio not routing, unexpected behaviour, anything unexpected, you can now send a detailed report directly from the app. No manual log hunting, no copy-pasting.

What's new:
- **Help → Save Diagnostic Report…**, generates a structured text file with your system info, current audio status, and recent log events. Mail.app opens automatically with the file already attached and the email pre-filled. Add a short description of your problem and click Send.
- If Mail.app isn't available, the file is saved to your Desktop and revealed in Finder, with a notification showing where to send it.

**Who is affected:** Everyone who ever wanted to report a bug but wasn't sure how to attach the logs.

**What you need to do:** Nothing, the menu item appears in Help automatically.

---

### For Power Users

**New module: `engine/diagnostic.py`**

- Collects: `platform.mac_ver()`, `sysctl -n hw.model`, CPU arch, Helper status (`get_status_quick()`), last 1 MB of `helper.err`, last 3 MB of `helper.log` (event tokens only, polling blocks removed via regex)
- Log extraction strategy: poll blocks (`Ring: N Frames | Outputs: N | IOProc-Calls: …`) removed via `re.sub`, then event tokens extracted by known prefixes (`Helper:`, `AudioRouterNow Helper`, `Warte auf SHM`, `SHM:`, `Helper laeuft`). Simpler and more reliable than a single event regex with lookahead + DOTALL.
- `generate_report(helper_client) → Path` saves `~/Desktop/AudioRouterNow_DiagReport_{timestamp}.txt`
- `open_mail_with_report(path) → bool` opens Mail.app via AppleScript (timeout: 20 s). Escapes backslashes and double-quotes in path.
- `reveal_in_finder(path)`, fallback via `open -R`

**`engine/menu_bar_app.py` changes:**
- `import diagnostic` added
- Help menu: new `"Save Diagnostic Report…"` item (separator before Uninstall)
- `_save_diagnostic_report()` starts a daemon thread → main thread never blocked (sysctl + 3 MB read + osascript ≤ 23 s worst-case)
- All outcome notifications via `rumps.notification` (thread-safe) rather than `rumps.alert`

**Commits:** `317f531` (feature) · Branch: `main`

**Full technical documentation:** DOKUMENTATION.md, Kapitel 45.

---

## v3.1.1, June 9, 2026

### For Everyone

**Fixes a rare audio glitch that occurred every ~12.5 hours of continuous play.**

If you ever heard a brief (2–3 second) high-pitched constant tone followed by normal audio resuming, this was it. It happened on a fixed timer, roughly every 12 hours and 26 minutes, regardless of what was playing. The glitch was most noticeable during live streams (like WWDC) where the audio demands attention.

What's new:
- **12.5-hour periodic stall eliminated**, the root cause was a floating-point counter in the audio engine that was never reset. After ~12 hours of continuous play, the counter exceeded the valid range for a 32-bit integer conversion, causing undefined behavior and a momentary position reset in the audio pipeline.
- **No other changes**, this is a pure bugfix with no behavioral changes under normal conditions.

**Who is affected:** Anyone who uses AudioRouterNow for extended continuous listening sessions (12+ hours). The fix is invisible during normal operation.

**What you need to do:** Install the update if you experienced the periodic tone glitch.

---

### For Power Users

**Root cause:** `src_frac_ridx` (a `double` field in `DeviceOutput`) accumulates `+= ratio` (≈1.0) for every output frame in `device_ioproc()`. At 47,872 frames/s (512 frames × 93.5 calls/s @ 48 kHz), after 2^31 / 47,872 ≈ 44,739 seconds ≈ 12h 26min, `src_frac_ridx * 2.0` exceeds `UINT32_MAX = 4,294,967,295`. The cast `(uint32_t)(src_frac_ridx * 2.0)` is then **Undefined Behavior** under C11 §6.3.1.4, on ARM64, this typically produces 0, making `behind = widx - 0 = widx >> ARN_RING_CAPACITY`, which fires the Overflow-Guard and issues a Pending-Reset.

**Log evidence:** 16 `HARD-STALL` events in `helper.err`, appearing in pairs exactly every 8,388,486–8,389,016 IOProc-calls (expected: `2^32/512 = 8,388,608`; measured deviation ±0.005%). Fully deterministic, source-independent.

**Pair structure:** The stall fires twice because the Overflow-Guard resets `src_frac_ridx = widx/2`. At the overflow moment, `widx ≈ 2^32`, so `widx/2 ≈ 2^31`, immediately triggering UB again on the next IOProc calls. The second stall (376 calls ≈ 2s later) occurs when `widx` finally wraps to a small uint32_t value, making `widx/2` small and safe.

**Fix (3 lines, commit `ff7556e`, `helper/AudioRouterNowHelper.c`):**

```c
dev->src_frac_ridx += ratio;   // line 896 (existing)

// P16: Fold to prevent float→uint32_t UB after ~12h
if (dev->src_frac_ridx >= (double)(1u << 31)) {
    dev->src_frac_ridx -= (double)(1u << 31);
}
```

**Why the fold is safe:** `2^31` is a multiple of `ARN_RING_CAPACITY = 8192 = 2^13`, so all three downstream invariants are preserved:
- `frac_as_samp = (uint32_t)(ridx*2)`: fold changes value by `2^32 ≡ 0 (mod 2^32)` → `behind` unchanged
- Ring index `(idx0*2) & RING_MASK`: `(2^31 * 2) mod (2 × 8192) = 2^32 mod 16384 = 0` → physical position unchanged
- Interpolation `frac = ridx - idx0`: integer fold, fractional part invariant

All invariants verified with full Python simulation: all MATCH=True.

**Full technical documentation:** DOKUMENTATION.md, Kapitel 44.

---

## v2.9.0, June 1, 2026

### For Everyone

**AudioRouterNow now monitors itself and recovers from audio problems automatically.**

If your audio ever crackles, drops out, or a device freezes, the app now detects this within seconds and tries to fix it on its own, without you having to restart anything.

What's new:
- **Health indicator in the menu bar icon:** 🟢 all good, 🟡 something looks off, 🔴 a problem was detected
- **Automatic recovery:** if a device stalls, the app reconnects it automatically (up to 5 attempts, with increasing wait times between each try)
- **Smarter audio start:** a brief 43ms buffer fills before audio plays to prevent the "stuttering first second" on new devices
- **Safe mode:** a new menu option `Safe mode (no auto-healing)`, when activated, the app only monitors but never touches anything. Recommended for live recordings or concerts where any interruption is worse than the original problem
- **Better long-term stability:** an improved audio clock drift compensator (PI controller) smooths out tiny timing differences between devices over time, completely inaudible

**Who is affected:** All users benefit. No action required. The Safe mode toggle is in the menu if you need it.

---

### For Power Users

Complete implementation of the Self-Healing Layer (3 Tranches). All changes pass an independent Opus validator audit. ABI remains v4. RT thread (`device_ioproc`) has only one new line of code.

#### Tranche A, Telemetry + Health Indicator

**New atomic counters in `DeviceOutput`:** `recovery_count` (stall→healthy transitions), `g_reconnect_count` (SHM reconnects), `g_last_ioproc_call_ns` (timestamp of last real IOProc call).

**`get_status` JSON extended** with `reconnect_count`, `ioproc_age_ms` (ms since last `device_ioproc` call; 9999 if none yet), `recovery_count` per output, `fill_ewma` per output (Tranche C).

**`engine/health.py`**, new module: `OutputHealth`, `SystemHealth`, `HealthMonitor`. Three-level classification with hysteresis:
- Degradation: 2 consecutive samples (400ms)
- Recovery: 5 consecutive samples (1s)
- Critical triggers: `ioproc_age_ms > 500` (when audio flowing), `stalled=1`, new reconnect
- Degraded triggers: new underruns, SRC drift > 350 ppm, ring fill < 10% or > 95%

**`menu_bar_app.py`:** new `health-poll` daemon thread (200ms), icon ampel integrated in `_compute_status()` final branch.

#### Tranche B, Soft Out-of-RT Healing

**Pre-Roll High-Water-Mark (`device_ioproc`, RT-safe):**
```c
if (atomic_load(&dev->preroll_armed, relaxed)) {
    if (behind_p / 2u < hwm) { /* output silence, don't move position */ return noErr; }
    atomic_store(&dev->preroll_armed, 0u, release);  // self-clear at HWM
}
```
Default HWM: `ARN_RING_CAPACITY/4 = 4096 frames ≈ 43ms @48kHz`. Re-armed on every `output_add`, SHM-reconnect, and slot-swap IOProc restart.

**`reconnect_output` socket command:** `output_remove_locked` under lock → `output_add` outside lock (3-phase design, same as H1). Guards: `g_safe_take` (→ `safe_take` error), `g_shm_ready=0` (→ `shm_reconnecting` error).

**`engine/healer.py`**, new module:
- `STALL_PERSIST_SAMPLES = 3` (600ms) before first attempt
- Backoff: `[0.5, 1.0, 2.0, 4.0, 8.0]` seconds
- `MAX_ATTEMPTS = 5` → `tripped=True` → `rumps.notification`
- Breaker fully resets on output recovery
- Python-side `safe_take_getter()` check (double guard)

**Safe-Take-Modus:** `g_safe_take atomic_int` global in Helper. `set_safe_take` socket command. `config.safe_take_mode: bool` (persisted). App syncs state on start. Double guard: C (`g_safe_take`) + Python (`Healer.process()`).

#### Tranche C, PI Controller + EWMA SRC

Extends the existing P controller on `src_ratio_q20` (volume_poll_thread, 50ms, non-RT) with an I term and EWMA smoothing:

```
fill_ewma = 0.1 × fill_frames + 0.9 × fill_ewma         (τ ≈ 500ms)
error     = fill_ewma − target_frames
correction = Kp×error + Ki×Σ(error×dt)
           where Ki=0.0005, dt=0.05s, I clamped to ±300ppm
src_ratio_q20 = (base_ratio + correction) × 2²⁰          (total ±500ppm)
```

Non-atomic `fill_ewma` and `integ_error` fields in `DeviceOutput`, single writer (volume_poll_thread under `g_outputs_lock`). `get_status` reads under same lock. Zero RT-path exposure.

State resets at all discontinuities: stall-set, stall-recovery, SHM-reconnect, SR-change (both branches of `sr_reinit_all_outputs`).

Defensive clamp `if (ratio_f < 0.0f) ratio_f = 0.0f` before `uint32_t` cast (prevents UB under pathological `base_ratio`).

**All 6 `bugprone-integer-division` clang-tidy warnings resolved** (`(double)(u/u)` → `(double)u / 2.0`).

**Commits:** `628b719` → `fd3d0a5` → `f87dfa4` → `8283ffd` → `481c33c` → `c904a62` → `301adcb` (merge) → docs/version bump
**Full technical documentation:** DOKUMENTATION.md, Kapitel 28.

---

## v2.8.1, June 1, 2026

### For Everyone

**Fixes crackling/clicking audio when routing to multiple channel pairs on the same device.**

If you were using AudioRouterNow with a multi-channel interface, for example, routing to channels 1–2 *and* channels 3–4 of the same audio interface simultaneously, you may have heard noticeable crackling or clicking. This version fixes that completely.

**Who is affected:** Anyone using two or more channel pairs on the same physical device (e.g. a Komplete Audio 6, Focusrite Scarlett with 6+ channels, or any other multi-channel USB interface).

**What you need to do:** Nothing. Install the update and the problem goes away. No settings to change.

**Upgrade path:** Replace your existing `AudioRouterNow.app` with the new one from the DMG, or let the app update itself on next launch.

---

### For Power Users

Two independent bugs combined to cause the crackling, both introduced or exposed by the v2.8.0 multi-output rework.

#### Bug 1, Slot-Swap Invalidated IOProc `inClientData` Pointer

**File:** `helper/AudioRouterNowHelper.c`, `output_remove_locked()`

When an output is removed, the function fills the vacated slot by moving the last element of `g_outputs[]` into it (`g_outputs[slot] = g_outputs[n-1]`). However, the moved output's IOProc was registered with `inClientData = &g_outputs[n-1]`, the *old* address. After the move, `g_outputs[n-1]` is zeroed with `memset`.

On the next CoreAudio callback, the moved IOProc read from a fully zeroed `DeviceOutput` struct:
- `src_ratio_q20 = 0` → `ratio = 0.0`
- `src_frac_ridx = 0.0` → no advancement per call
- `local_ridx` stays at 0 → K2 Stall Detection fires after 1000 ms
- `underruns` counter = 0 (no underrun path hit, the `behind + JITTER_TOLERANCE < needed` check with `needed = 0` never triggers)

Once stalled, the output was excluded from `update_global_read_idx()`, causing the ring to back up. The Producer (HAL driver) dropped frames. The healthy output on channels 1–2 received silence-corrupted frames → audible crackling.

**Fix:** Before swapping, stop and destroy the moved output's IOProc. After copying the struct to its new slot (`&g_outputs[slot]`), re-register it via `AudioDeviceCreateIOProcID` with the now-stable heap address, restart it, and issue a Pending-Reset (`frac_ridx_reset_pending`) so the IOProc initializes its read position correctly.

```c
// Before: moved IOProc silently reads from zeroed memory
g_outputs[slot] = g_outputs[g_n_outputs - 1];

// After: stop → copy → re-register at new stable address → restart
AudioDeviceStop(moved_src->dev_id, moved_src->proc_id);
AudioDeviceDestroyIOProcID(moved_src->dev_id, moved_src->proc_id);
g_outputs[slot] = g_outputs[g_n_outputs - 1];
AudioDeviceCreateIOProcID(moved->dev_id, device_ioproc, moved, &moved->proc_id);
AudioDeviceStart(moved->dev_id, moved->proc_id);
// + Pending-Reset to write_idx
```

#### Bug 2, SRC Boundary Instability at Sample-Rate Mismatch

**File:** `helper/AudioRouterNowHelper.c`, `device_ioproc()`

When the output device runs at a different sample rate than the ring (e.g. KA6 at 44100 Hz, ring at 48000 Hz), `ratio = 48000 / 44100 = 1.0884`. The IOProc computes:

```
needed_samples = floor(512 × 1.0884 × 2) = floor(1114.57) = 1114
```

Per KA6 IOProc cycle, the Producer (running at 48000 Hz) writes approximately 1114.5 samples into the ring. Due to integer truncation and hardware timing jitter:

- Sometimes `behind = 1113 < needed = 1114` → **Underrun** (`local_ridx` not updated)
- Sometimes `behind = 1115 ≥ needed = 1114` → **Normal**

Alternating underruns meant `local_ridx` effectively stalled → K2 Stall Detection would fire → Pending-Reset set `local_ridx = write_idx`, giving `behind = 0` immediately → perpetual underrun → stall loop every 1000 ms.

**Fix, 4-sample jitter tolerance:**

```c
// Before, exact boundary, no tolerance:
if (behind < needed_samples) { /* underrun */ }

// After, 4-sample (2 stereo-frame) tolerance:
const uint32_t JITTER_TOLERANCE = 4u;
if (behind + JITTER_TOLERANCE < needed_samples) { /* underrun */ }
```

At the exact boundary (`behind = 1110`, `needed = 1114`): `1110 + 4 = 1114 ≥ 1114` → accepted. The 4 missing samples at the tail are filled with silence in `memset(temp_buf, 0, ...)`, at 44100 Hz this represents ≈ 0.09 ms, completely inaudible.

**Stall timeout** also increased from 300 ms to 1000 ms to give the SRC P-controller more settle time after a rate-mismatch reconfiguration.

#### Combined Failure Sequence

1. App configures: KA6 Ch 1–2 (slot 0), BenQ Ch 1–2 (slot 1), KA6 Ch 3–4 (slot 2)
2. BenQ is removed → slot swap: KA6 Ch 3–4 moves from slot 2 → slot 0
3. **Bug 1:** IOProc for KA6 Ch 3–4 reads from zeroed slot 2 (`ratio=0`, no progress)
4. K2 Stall fires → output excluded from `read_idx` aggregation
5. Ring backs up → Producer drops frames → crackling on Ch 1–2
6. **Bug 2** (independently): At 44100 Hz / 48000 Hz boundary, alternating underruns cause secondary stall loops even after Bug 1 is fixed alone

**Commit:** `651b9fb`

---

## v2.8.0, May 31, 2026

### For Everyone

**Major stability and reliability update.** This release completes a full security and correctness audit of all components. Most changes are under the hood, you should notice cleaner behavior on device hotplug, smoother volume control, and fewer edge-case audio dropouts.

Highlights:
- Volume keys no longer cause the menu to freeze briefly
- Plugging/unplugging devices is handled more reliably
- The app's config file is now written safely (a crash during save no longer corrupts your settings)
- A second accidental Helper process can no longer start in the background and fight with the first

**Who is affected:** All users benefit. No action required.

---

### For Power Users

Complete implementation of all CRITICAL, HIGH, and MEDIUM findings from the v2.7 deep audit. 12 fixes across 7 commits. Risk score after v2.8.0: CRITICAL 0, HIGH 0, MEDIUM 0.

| Fix | Component | Summary |
|-----|-----------|---------|
| K1+K2 | Helper | Stall-Detection: frozen `local_ridx` excluded from `read_idx` aggregation; stalled output reset to `write_idx` via Pending-Reset |
| H1 | Helper | `output_add()` 3-phase: USB SR-settle (400 ms) now lock-free; only Create+Start run under lock (<20 ms hold) |
| H2 | Helper | `g_ring` → `_Atomic(ARNSharedRing*)` + deferred `munmap` on live-reconnect (SIGBUS prevention) |
| H3 | Helper | Hot-plug listener sets atomic flag only; actual O(N) scan runs in volume-poll thread |
| H6 | Helper | `json_escape_into()`, RFC 8259-compliant escaping for UID and name in `get_status` |
| H7 | Helper | Config socket moved from `/tmp` to `~/.audiorouter/`; `umask(0177)` before `bind()` eliminates TOCTOU window |
| H8 | Python | Volume polling + media-key osascript calls moved to daemon threads; rumps event loop never blocked |
| M1 | Ring | `arn_ring_frames_available`: `read_idx` loaded with `acquire` before `write_idx` |
| M2 | Helper | `g_hotplug_registered`: `volatile int` → `atomic_int` |
| M3 | Helper | Socket `listen` backlog: 4 → 16 |
| M4 | Helper | `find_device_by_uid`: NULL-uid short-circuit skips unnecessary `device_output_channels()` call |
| M6 | Helper | `ch_offset` validation: must be even, `max_ch ≥ 2`, `ch_offset + 2 ≤ max_ch` |
| M7 | Helper | SRC: 3-tap box-average pre-filter when `ratio > 1.005` (downsampling) to reduce aliasing |
| M8 | Helper | Single-instance lock via `flock(/tmp/audiorouter.helper.lock)` |

Full technical documentation: **DOKUMENTATION.md, Kapitel 24**.

---

## v2.7.0, May 31, 2026

### For Everyone

**Critical bug fix release.** Fixes audio silence after the Helper process restarts, and resolves rare audio timing glitches.

- Helper restart (e.g. after coreaudiod reload) now reliably reconnects without silence
- Volume control timing is more accurate
- App settings survive a crash during save

---

### For Power Users

8 fixes from the first audit pass, all targeting RT-correctness and thread-safety:

| Fix | Component | Summary |
|-----|-----------|---------|
| K3 | Driver + Ring | `instance_id` field in SHM header (ABI v4); Watch-Thread compares instance IDs instead of inodes, macOS recycles POSIX SHM inodes, making inode comparison unreliable after Helper restart |
| K5 | Driver | `gAnchorHostTime`: `UInt64` → `atomic_ullong`; eliminates data race between `StartIO` (write under `gStateMutex`) and `GetZeroTimeStamp` (RT-thread, no lock) |
| K6 | Helper | `src_frac_ridx` data race: Pending-Reset pattern, only the IOProc writes the field directly; Volume-thread signals via `frac_ridx_reset_pending` + `frac_ridx_reset_widx` (both atomic) |
| K7 | Helper | `nFrames` clamped to `ARN_RING_CAPACITY/2` before SRC loop, prevents BSS overflow in `temp_buf[16384]` at large buffer sizes |
| H4 | Driver | `pthread_join` (in `arn_shm_cleanup`) moved outside `gStateMutex` in `ARN_Release`, eliminates latent deadlock |
| H5 | Ring | `arn_ring_set_sample_rate`: also resets `read_idx = 0` (seq_cst), previously only `write_idx` was reset, causing uint32 underflow → Producer blocked |
| M5 | Helper | `base_ratio` sanity check (`> 0`, `< 10`) in `output_add` and `sr_reinit_all_outputs`, prevents NaN/Inf when device SR query fails |
| M9 | Python | `save_config()`: write to `.tmp` + `fsync` + atomic `Path.replace()`, crash during write no longer corrupts `config.json` |

Full technical documentation: **DOKUMENTATION.md, Kapitel 23**.

---

## v2.6.0, May 31, 2026

### For Everyone

**Fixes app freezing for several minutes on restart**, and eliminates background Helper processes that kept running after you quit the app (causing fan noise and CPU usage).

---

### For Power Users

- Keep-Alive IOProc migrated from Python ctypes callback to C Helper: eliminates stale function pointer crash on app restart (`mach_msg2_trap` deadlock in `HALSystem::InitializeDevices`)
- `_quit_app()` now calls `helper.shutdown()` before exit, Helper no longer orphans after app quit
- Python stub `ensure_router_keepalive()` kept for API compatibility

---

## v2.5.0, May 2026

### For Everyone

Fixes audio not working on macOS 26 (Tahoe) unless you manually toggled the output device in System Settings.

---

### For Power Users

- `GetZeroTimeStamp`: pre-StartIO fallback (`anchor = now` when `gAnchorHostTime == 0`) prevents coreaudiod from classifying the virtual device as "in the future"
- Persistent Keep-Alive IOProc registered on virtual device; `AudioDeviceStart` called directly via ctypes (later migrated to C in v2.6)

---

## v2.1 to v2.4, May 2026

### For Everyone

Series of stability fixes establishing the current architecture:
- **v2.4:** macOS 26 compatibility (audio now works without manual device toggle)
- **v2.3:** Volume keys work reliably; audio recovers correctly after device changes
- **v2.2:** First-run wizard, status display, one-click uninstall
- **v2.1:** Fixed: no audio after every reboot (sandboxing fix, Helper now creates the shared memory segment, not the sandboxed driver)

---

## v2.0, May 2026

### For Everyone

Complete rewrite of the audio routing engine. Replaced the Python socket-based approach with a native C Helper using POSIX shared memory, delivering:
- Dramatically lower latency
- Eliminated audio dropouts on busy systems
- Multi-device, multi-channel routing (up to 8 simultaneous outputs)
- Adaptive sample-rate conversion (SRC) for devices at different rates

---

*For architecture diagrams and detailed implementation notes, see the project's internal documentation.*
