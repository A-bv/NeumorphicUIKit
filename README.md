# NeumorphicUIKit

[![CI](https://github.com/A-bv/NeumorphicUIKit/actions/workflows/ci.yml/badge.svg)](https://github.com/A-bv/NeumorphicUIKit/actions/workflows/ci.yml)
[![Swift versions](https://img.shields.io/endpoint?url=https%3A%2F%2Fswiftpackageindex.com%2Fapi%2Fpackages%2FA-bv%2FNeumorphicUIKit%2Fbadge%3Ftype%3Dswift-versions)](https://swiftpackageindex.com/A-bv/NeumorphicUIKit)
[![Platforms](https://img.shields.io/endpoint?url=https%3A%2F%2Fswiftpackageindex.com%2Fapi%2Fpackages%2FA-bv%2FNeumorphicUIKit%2Fbadge%3Ftype%3Dplatforms)](https://swiftpackageindex.com/A-bv/NeumorphicUIKit)
[![License](https://img.shields.io/badge/license-MIT-lightgrey.svg)](LICENSE)

Soft, "raised" neumorphic depth for UIKit cards, buttons and containers, using your own colors.

![NeumorphicUIKit demo: a raised card and a button that presses, following light and dark](Docs/demo.gif)

> The demo above is [`Examples/DemoApp`](Examples/DemoApp).

The full API reference is hosted on the [Swift Package Index](https://swiftpackageindex.com/A-bv/NeumorphicUIKit/documentation).

## What it does
- Raises plain views, buttons and containers with a soft neumorphic shadow.
- Uses the colors you give it, so it matches your app.
- Follows light and dark mode when you use dynamic colors.
- Has a pressed look for buttons.

The shadow layers fill the view and sit above its own drawing, so a view that draws its own content (a `UILabel`, a `UIImageView`) is covered. Wrap such a view in a plain container and style the container.

## Installation
Requires iOS 15+ and Swift 5.9+.

In Xcode: **File > Add Package Dependencies…**, then paste:

```
https://github.com/A-bv/NeumorphicUIKit
```

## Usage
You create the views and buttons yourself. NeumorphicUIKit only adds the raised look on top of them.

**1. Set your colors once, at launch.** These four make up the whole look:

```swift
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

## How it works
`neumorphism(cornerRadius:shadowRadius:)` inserts two layers into the view's own layer, both filled with your `surface` color and sized to the view, below the view's subviews but above its own drawing. One casts a dark drop shadow down and right, the other a light one up and left; together they read as a raised surface.

```
subviews (a button's title, a label you add)          drawn on top
dark layer, light layer                               opaque, filled with surface
the view's own drawing (a UILabel's text, an image)   covered
```

`pressDown()` and `pressUp(settle:)` recolor those two layers to fake the pressed, inset look. The view repaints itself on a light/dark change (the iOS 17 trait API, or a hidden helper subview on iOS 15 and 16), so the palette needs no update when the appearance changes.

Limits: the palette is one process-wide value, read on each repaint, so every surface ends up with the last palette you set; the layers are opaque, so a view that draws its own content is covered; `removeNeumorphism()` takes the effect and its watcher back off, for a reused cell.

## Layout
```
Package.swift   ┐
Sources/        │  the package SwiftPM builds and ships
Tests/          ┘

README.md       ┐
LICENSE         │  docs and license, at the root by convention
CHANGELOG.md    ┘

Examples/       a drop-in demo file (the GIF above)
Docs/           the README GIF
.github/        CI workflow
.spi.yml        Swift Package Index config
```
It's a **UIKit** library (no SwiftUI API).

## License
MIT. See [LICENSE](LICENSE).
