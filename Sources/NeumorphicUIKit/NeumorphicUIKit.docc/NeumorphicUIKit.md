# ``NeumorphicUIKit``

Add a soft, "raised" neumorphic look to any UIKit view, using your own colors.

## Overview

NeumorphicUIKit renders the two-light-source neumorphic shadow on any `UIView`
and keeps it correct through presses and light/dark switches.

Inject your palette once with ``Neumorphism/configure(_:)``. Then, on any view,
call `neumorphism(cornerRadius:shadowRadius:)` once it has its final size (for an
Auto Layout view, from `viewDidLayoutSubviews`, not `viewDidLoad`). For a button,
forward its touch events to `pressDown()` and `pressUp(settle:)` for the pressed
look. If a styled view changes size, call `resizeNeumorphicShadows(cornerRadius:)`
from its layout pass. `refreshNeumorphicShadows()` forces a repaint but is rarely
needed, since light and dark are handled for you.

The palette adapts to light and dark when you pass dynamic colors (a color set
from your asset catalog is the simplest). See the
[README](https://github.com/A-bv/NeumorphicUIKit) for a walkthrough and a drop-in
example.

## Topics

### Setup

- ``Neumorphism``
- ``NeumorphicColors``
