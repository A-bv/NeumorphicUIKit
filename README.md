# NeumorphicUIKit

**A soft, raised neumorphic look for UIKit cards, buttons and containers, in your own colors.**

[![CI](https://github.com/A-bv/NeumorphicUIKit/actions/workflows/ci.yml/badge.svg)](https://github.com/A-bv/NeumorphicUIKit/actions/workflows/ci.yml)
![Swift 5.9](https://img.shields.io/badge/Swift-5.9-F05138?logo=swift&logoColor=white)
![iOS 15+](https://img.shields.io/badge/iOS-15%2B-007AFF?logo=apple&logoColor=white)
![SPM](https://img.shields.io/badge/SPM-compatible-success)
[![License: MIT](https://img.shields.io/badge/License-MIT-lightgrey)](LICENSE)

![NeumorphicUIKit demo: a raised card and a button that presses, following light and dark](Docs/demo.gif)

The full API reference is hosted on the [Swift Package Index](https://swiftpackageindex.com/A-bv/NeumorphicUIKit/documentation).

## Install
In Xcode, **File ▸ Add Package Dependencies…** and paste:

```
https://github.com/A-bv/NeumorphicUIKit
```

## Usage
You create the views and buttons yourself. NeumorphicUIKit only adds the raised look to them.

A view that draws its own content (a `UILabel`, a `UIImageView`) gets that content covered by the raised look, so wrap it in a plain container and style the container instead.

**1. Set your colors once, at launch.** These four make up the whole look:

```swift
import NeumorphicUIKit

Neumorphism.configure(NeumorphicColors(
    surface: .myBackground,    // the view's fill color
    darkShadow: .myDarkEdge,   // the darker, shaded corner
    lightShadow: .myLightEdge, // the lighter, highlighted corner
    bottom: .myPressedFill))   // the fill shown while a button is pressed
```

For dark mode, give these colors light and dark variants (an asset-catalog color set is simplest). The look then follows the system on its own, with nothing else to call.

**2. Raise a view once it has its final size.** The shadow is drawn to fit the view's current bounds, so style it after layout, not in `viewDidLoad` where an Auto Layout view still has zero size:

```swift
private var raised = false
override func viewDidLayoutSubviews() {
    super.viewDidLayoutSubviews()
    if raised {
        card.resizeNeumorphicShadows()        // later passes: keep the shadow matching
    } else {
        raised = true
        card.neumorphism(cornerRadius: 16)    // first pass: style now the view has its size
    }
}
```

The shadow spills outside the view's bounds, so don't clip a styled view (no `clipsToBounds` or `masksToBounds`).

**3. For a button, raise it the same way, then forward its touches** for the pressed look. The wiring can go in `viewDidLoad`; the handlers are methods on the same view controller:

```swift
button.addTarget(self, action: #selector(down), for: .touchDown)
button.addTarget(self, action: #selector(up), for: [.touchUpInside, .touchUpOutside, .touchCancel])

@objc func down() { button.pressDown() }            // finger down: pressed look
@objc func up()   { button.pressUp(settle: true) }  // finger up: back to raised
```

For the full view controller, see [`Examples/DemoApp`](Examples/DemoApp).

## Accessibility

Not reviewed against WCAG 2.1 AA.

- **VoiceOver:** the shadows are not announced. The names and roles of the controls are up to your app.
- **Contrast:** the edges are faint by design. Check them with your colors.
- **Increase Contrast:** the look repaints when this setting changes, so your high-contrast colors apply at once.

## Architecture

The library styles UIKit views through an extension of `UIView`: it has no app, no screens, no storage, no networking and no dependencies. The code has three public parts:

- **Raising** has three calls: one adds two layers to a view for the raised look, one fits them to the view after it changes size, and one removes them.
  - e.g. `neumorphism(cornerRadius:shadowRadius:)`, `resizeNeumorphicShadows(cornerRadius:)`, `removeNeumorphism()`.
- **Pressing** gives a raised view the pressed look, then the raised look again.
  - e.g. `pressDown()`, `pressUp(settle:)`.
- **Theming** holds the four colors of the look.
  - e.g. `Neumorphism.configure(_:)` takes a `NeumorphicColors`.

From front to back, a raised view has:

1. Its subviews, which stay visible.
   - e.g. a button's title.
2. The two layers.
3. What the view draws in its own layer, which the two layers cover.
   - e.g. a `UILabel`'s text.

Design choices:

- **Raised look:** both layers are filled with the surface color and sized to the view. One casts the dark shadow down and right, the other the light shadow up and left.
- **Pressed look:** the two layers cast their shadows outside the view, so a press swaps the two shadow colors and shows the pressed color as the fill. The view then looks pressed in.
- **Quick taps:** a release can keep the pressed look for a moment, so a quick tap stays visible. A new press cancels a waiting release.
  - e.g. `pressUp(settle: true)`.
- **Appearance changes:** a layer keeps the color it was given and does not follow the system, so the view repaints its two layers at each appearance change.
  - e.g. light or dark, Increase Contrast, the interface level, the display gamut. `refreshNeumorphicShadows()` runs the same repaint by hand.
- **Detecting the change:** on iOS 17 and later, the view registers for appearance changes with `registerForTraitChanges`. On iOS 15 and 16, a hidden subview receives them in `traitCollectionDidChange`.
- **Reuse:** styling a view again replaces its two layers, so nothing stacks. Removing the look also stops the repaints.
  - e.g. a reused cell that must be plain again.
- **Cached layers:** each layer is cached as an image at the screen's scale (`shouldRasterize`), so its blurred shadow is not computed again on each frame.
- **Concurrency:** the colors are set and read on the main thread (`@MainActor`). The value that holds the four colors is `Sendable`, safe to use from any thread.

Limits:

- **Shared colors:** the whole app shares the four colors, and a raised view reads them at each repaint. New colors show on a view at its next repaint or press.
- **Repaint during a press:** a repaint draws the raised look, so a button pressed at that moment looks raised again.

## Tests

```sh
xcodebuild test -scheme NeumorphicUIKit -destination 'platform=iOS Simulator,name=iPhone 17'
```

The tests cover the shadow layers, the pressed and repaint behavior, resizing, and removal for reuse.

## License
MIT. See [LICENSE](LICENSE).
