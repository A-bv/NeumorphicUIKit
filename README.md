# NeumorphicUIKit

**NeumorphicUIKit adds a soft, raised neumorphic look to UIKit cards, buttons and containers, using your own colors.**

[![CI](https://github.com/A-bv/NeumorphicUIKit/actions/workflows/ci.yml/badge.svg)](https://github.com/A-bv/NeumorphicUIKit/actions/workflows/ci.yml)
[![Swift versions](https://img.shields.io/endpoint?url=https%3A%2F%2Fswiftpackageindex.com%2Fapi%2Fpackages%2FA-bv%2FNeumorphicUIKit%2Fbadge%3Ftype%3Dswift-versions)](https://swiftpackageindex.com/A-bv/NeumorphicUIKit)
[![Platforms](https://img.shields.io/endpoint?url=https%3A%2F%2Fswiftpackageindex.com%2Fapi%2Fpackages%2FA-bv%2FNeumorphicUIKit%2Fbadge%3Ftype%3Dplatforms)](https://swiftpackageindex.com/A-bv/NeumorphicUIKit)
[![License](https://img.shields.io/badge/license-MIT-lightgrey.svg)](LICENSE)

![NeumorphicUIKit demo: a raised card and a button that presses, following light and dark](Docs/demo.gif)

> The demo above is `Examples/DemoApp`.

The full API reference is hosted on the [Swift Package Index](https://swiftpackageindex.com/A-bv/NeumorphicUIKit/documentation).

## Install
In Xcode: **File > Add Package Dependencies…**, then paste:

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

## Architecture

The library is a styling layer for UIKit views: it has no app, no screens, no storage and no networking. The code has three public parts:

- **Raising** gives a view the raised look: `neumorphism(cornerRadius:shadowRadius:)` adds two layers to the view, `resizeNeumorphicShadows(cornerRadius:)` fits them to the view's new size, and `removeNeumorphism()` takes the look off.
  - e.g. a reused cell that must be plain again.
- **Pressing** gives a button the pressed look: `pressDown()` and `pressUp(settle:)` recolor those two layers.
- **Theming** holds the look: `NeumorphicColors` holds the four colors, and `Neumorphism.configure(_:)` sets them for the whole app.

The raised look is two layers. Both are filled with your `surface` color and sized to the view. One casts a dark shadow down and right, and the other a light shadow up and left. From top to bottom, the view shows:

1. Its subviews, which stay visible.
   - e.g. a button's title, a label you add.
2. The two layers.
3. What the view draws in its own layer, which is covered.
   - e.g. a `UILabel`'s text, a `UIImageView`'s image.

The pressed look is a recoloring. The two layers cast drop shadows, not inner ones, so `pressDown()` swaps the two shadow colors and shows your `bottom` color as the fill to look inset, and `pressUp(settle:)` puts the raised colors back. With `settle: true` it waits a moment first, so a quick tap stays visible.

The view repaints its two layers on any change that gives a dynamic color a different value: light or dark, Increase Contrast, the interface level or the display gamut. On iOS 17 and later the view registers for these changes, and on iOS 15 and 16 a hidden helper subview watches for them. With dynamic colors, the look follows the system. `refreshNeumorphicShadows()` does the same repaint by hand.

Limits:

- The colors are one value for the whole app, read at each repaint, so every styled view ends up with the last colors you set.
- A repaint draws the raised look, so a button pressed at that moment looks raised again.

## Tests
Run the suite on an iOS Simulator. It covers the shadow layers, the pressed and repaint behavior, resizing, and removal for reuse.

```bash
xcodebuild test -scheme NeumorphicUIKit -destination 'platform=iOS Simulator,name=iPhone 16'
```

## License
MIT. See [LICENSE](LICENSE).
