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

**2. Raise a view once it has its final size,** since the shadow is drawn to fit it:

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

The library adds two layers behind a view's subviews, one for each shadow:

- **Raised:** one shadow falls down and right, the other up and left.
- **Pressed:** the two shadows swap, so the view looks pushed in.
- **Light and dark:** the view repaints its layers when the system's appearance changes.

The whole app shares the four colors. New ones show on a view at its next press or repaint.

## Tests

```sh
xcodebuild test -scheme NeumorphicUIKit -destination 'platform=iOS Simulator,name=iPhone 17'
```

The tests cover the shadows, the pressed look, resizing and removing the look.

## License
MIT. See [LICENSE](LICENSE).
