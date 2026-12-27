# DemoApp

The demo from the [main README](../../README.md) GIF: a raised card and a button whose
pressed look follows its touches, in light and dark.

[`DemoViewController.swift`](DemoViewController.swift) is a single, self-contained view
controller, not a full Xcode project. It shows the main pieces: a palette, a raised view, a
wired button, and dynamic (light/dark) colors. Its views are a fixed size, so it does not
show a view that changes size.

## Use it
1. Add the package to a UIKit app target: **File > Add Package Dependencies…**, then paste
   `https://github.com/A-bv/NeumorphicUIKit`.
2. Add `DemoViewController.swift` to the target.
3. Call `Neumorphism.configure(.demo)` once at launch (for example in the app delegate's
   `application(_:didFinishLaunchingWithOptions:)`), and present `DemoViewController`.
