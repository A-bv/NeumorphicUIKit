# ``NeumorphicUIKit``

Soft, "raised" neumorphic depth for UIKit cards, buttons and containers, using your own colors.

## Overview

NeumorphicUIKit renders a two-light-source neumorphic shadow on a `UIView` and keeps it
correct through presses and light/dark switches. The shadow layers are opaque and fill the
view, so they cover a view that draws its own content (a `UILabel`, a `UIImageView`): style
a view whose content is in subviews, or wrap a self-drawing view in a plain container.

Inject your palette once with ``Neumorphism/configure(_:)``. Then, on a view, call
``UIKit/UIView/neumorphism(cornerRadius:shadowRadius:)`` once it has its final size (for an
Auto Layout view, from `viewDidLayoutSubviews`, not `viewDidLoad`). For a button, forward
its touch events to ``UIKit/UIView/pressDown()`` and ``UIKit/UIView/pressUp(settle:)`` for
the pressed look. If a styled view changes size, call
``UIKit/UIView/resizeNeumorphicShadows(cornerRadius:)`` from its layout pass.
``UIKit/UIView/removeNeumorphism()`` takes the effect back off, for a reused cell.

The palette adapts to light and dark when you pass dynamic colors (a color set from your
asset catalog is the simplest). See the [README](https://github.com/A-bv/NeumorphicUIKit)
for a walkthrough and a drop-in example.

## Topics

### Setup
- ``Neumorphism``
- ``NeumorphicColors``

### Styling a view
- ``UIKit/UIView/neumorphism(cornerRadius:shadowRadius:)``
- ``UIKit/UIView/removeNeumorphism()``
- ``UIKit/UIView/resizeNeumorphicShadows(cornerRadius:)``
- ``UIKit/UIView/refreshNeumorphicShadows()``

### Button presses
- ``UIKit/UIView/pressDown()``
- ``UIKit/UIView/pressUp(settle:)``
