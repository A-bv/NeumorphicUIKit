# NeumorphicUIKit

**A soft, raised neumorphic look for UIKit cards, buttons and containers, in your own colors.**

[![CI](https://github.com/A-bv/NeumorphicUIKit/actions/workflows/ci.yml/badge.svg)](https://github.com/A-bv/NeumorphicUIKit/actions/workflows/ci.yml)
![Swift 5.9](https://img.shields.io/badge/Swift-5.9-F05138?logo=swift&logoColor=white)
![iOS 15+](https://img.shields.io/badge/iOS-15%2B-007AFF?logo=apple&logoColor=white)
![SPM](https://img.shields.io/badge/SPM-compatible-success)
[![License: MIT](https://img.shields.io/badge/License-MIT-lightgrey)](LICENSE)

![NeumorphicUIKit demo: a raised card and a button that presses, following light and dark](Docs/demo.gif)

Neumorphic controls look molded from the background, with a light edge on one side and a soft shadow on the other.

The full API reference is hosted on the [Swift Package Index](https://swiftpackageindex.com/A-bv/NeumorphicUIKit/documentation).

## Install
In Xcode, **File ▸ Add Package Dependencies…** and paste:

```
https://github.com/A-bv/NeumorphicUIKit
```

## Usage
**1. Set your colors once, at launch:**

```swift
import NeumorphicUIKit

Neumorphism.configure(NeumorphicColors(
    surface: .myBackground,    // the view's fill color
    darkShadow: .myDarkEdge,   // the darker, shaded corner
    lightShadow: .myLightEdge, // the lighter, highlighted corner
    bottom: .myPressedFill))   // the fill shown while a button is pressed
```

For dark mode, give each color a light and a dark variant. The look then follows the system on its own.

**2. Raise a view.** Call this once, e.g. in `viewDidLoad`. The shadow then follows the view's size:

```swift
card.neumorphism(cornerRadius: 16)
```

- **Labels and images:** put them in a plain container and raise the container, or the look covers them.
- **Clipping:** don't clip a raised view, since its shadow is drawn outside its bounds.

**3. For a button, raise it the same way, then forward its touches:**

```swift
button.addTarget(self, action: #selector(down), for: .touchDown)
button.addTarget(self, action: #selector(up), for: [.touchUpInside, .touchUpOutside, .touchCancel])

@objc func down() { button.pressDown() }            // finger down: pressed look
@objc func up()   { button.pressUp(settle: true) }  // finger up: back to raised
```

See the full view controller in [`Examples/DemoApp`](Examples/DemoApp).

## Accessibility

**Grade: 2/3.** Every WCAG 2.1 AA criterion reviewed on December 27, 2026, two still open.

**To reach 3/3:** make the demo button's title darker in light mode, let it grow with the user's text size, then listen to it with VoiceOver.

## Architecture

The library adds its own parts to the view you raise:

- **Layers:** sit behind the view's subviews. One casts a dark shadow down and right, the other a light shadow up and left.
- **Helper:** an invisible view, always the same size as yours. When your view is resized, the helper resizes the layers.

Both shadows fall outside the view, so they can't draw a real pushed-in look. When pressed, the view swaps the two shadows and changes its fill to look pushed in.

A layer keeps a fixed color, so the library repaints both when the system switches between light and dark. The whole app shares the four colors you set at launch. If you change them later, a view shows the new ones at its next press or repaint.

## Tests

```sh
xcodebuild test -scheme NeumorphicUIKit -destination 'platform=iOS Simulator,name=iPhone 17'
```

The tests cover the shadows, the pressed look, resizing and removing the look.

## License
MIT. See [LICENSE](LICENSE).
