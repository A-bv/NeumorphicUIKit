# Changelog

All notable changes to NeumorphicUIKit are listed here, newest first.
Versions follow [semantic versioning](https://semver.org).

## 3.6.0 - 2026-12-29
- The default color of a pressed button is now a gray that follows light and
  dark mode, instead of black. An app that sets its own `bottom` color sees no
  change.

## 3.5.0 - 2026-12-27
- A styled view now follows its own size: the shadows refit when the view grows
  or shrinks, so `resizeNeumorphicShadows()` is only needed to change the corner
  radius or to force an immediate refit.
- A view can be raised in `viewDidLoad` now, before it has a size, instead of
  from a layout pass once it is sized.
- An appearance change (light/dark or Increase Contrast) during a press now
  keeps the pressed look instead of snapping back to the raised look.

## 3.4.0 - 2026-12-25
- Shadows now repaint on any change that affects their colors, not only a
  light/dark switch, so turning on Increase Contrast updates them too.
- Restore the CI status badge and bring the README to the shared section order
  and style: a bold one-line description on top, an Install section with only the
  Add Package step, a Tests section, and no Features or file-layout list.
- Restrict the CI workflow token to read-only, and compile the bundled demo in
  CI so a change that breaks it is caught.
- Strengthen the tests so they fail if a removed view is still repainted on an
  appearance change, or if restyling an iOS 17 view leaves a second appearance
  observer stacked behind the first.

## 3.3.0 - 2026-12-22
- Add `removeNeumorphism()`, which takes the shadows and the appearance watcher
  back off a view, for a reused cell.
- Namespace the shadow-layer names, so styling a view no longer removes a
  sublayer the host happened to name `lightShadow` or `darkShadow`.
- Make `NeumorphicColors` conform to `Sendable`, so a shared palette compiles
  under the Swift 6 language mode.
- Document that the opaque layers cover a view that draws its own content (a
  label, an image view), so wrap such a view in a plain container.
- Host the API documentation on the Swift Package Index (DocC catalog and
  `.spi.yml`).
- Add `Examples/DemoApp`, a drop-in demo view controller behind the README GIF.
- Rewrite the README shorter and clearer, with a wider demo GIF, and document
  that a view must have its final size before `neumorphism()` is called.

## 3.2.1 - 2026-07-02
- Added a demo GIF to the README showing the raised look, the button press,
  and the automatic light/dark switch.
- Documented that the automatic light/dark switch needs a dynamic palette,
  and corrected doc comments that still described dark mode as iOS 17+ only.
- README polish: CI status badge, current install version, and a resize
  snippet that compiles where it's pasted.
- CI now treats Swift warnings as errors.
- Broadened the tests (settle cancellation, full press recolor, geometry,
  safe no-ops on unstyled views) and replaced the settle test's fixed sleep
  with a polling wait, so it no longer flakes on a loaded runner.

## 3.2.0 - 2026-07-01
- Dark mode is now handled automatically on iOS 15-16 as well; calling
  `refreshNeumorphicShadows()` by hand is no longer needed on any version.
- Fixed a leak where re-styling a view (for example a reused cell) stacked a
  new light/dark observer on top of the old one.
- Added the MIT license.
- Added a CI workflow that builds and tests on pushes and pull requests to main.
- Rewrote the README in plainer language.

## 3.1.1 - 2026-06-30
- Fixed shadows so they stay correct across layout passes and presses.
- Extended test coverage and serialized the test suite.

## 3.1.0 - 2026-06-29
- Added `resizeNeumorphicShadows()` for views that change size.

## 3.0.1 - 2026-06-23
- Fixed shadow size so it survives repaints.

## 3.0.0 - 2026-06-23
- **Breaking:** views now manage their own shadows, and
  `addNeumorphicShadows(isButtonViewHeld:updateAfterShortDelay:)` was replaced
  by `pressDown()` and `pressUp(settle:)`.

## 2.1.2 - 2026-06-23
- Added a next-run-loop repaint as a safety net while an appearance change
  settles.

## 2.1.1 - 2026-06-23
- Fixed shadows to repaint synchronously on a trait change.

## 2.1.0 - 2026-06-22
- Lowered the minimum to iOS 15 by using `PreviewProvider` instead of the
  `#Preview` macro.

## 2.0.0 - 2026-06-22
- Corner and shadow radii became optional parameters, and every palette color
  gained a default. Existing calls keep compiling; the major bump was cautious.

## 1.0.1 - 2026-06-22
- Added the README, a standalone preview, and the first unit tests.

## 1.0.0 - 2026-06-22
- First release: a palette-agnostic neumorphic theme with a single
  `configure` entry point.
