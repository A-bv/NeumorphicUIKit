import UIKit

/// An invisible, non-interactive helper view that keeps its host's neumorphic shadows matched to
/// the host's size. It is pinned to the host's bounds (its autoresizing mask tracks width and
/// height), so any layout that resizes the host resizes this view too, and its `layoutSubviews`
/// re-fits the shadows. That lets the package follow a view that changes size (an Auto Layout
/// view, a control whose title grows) without the host calling `resizeNeumorphicShadows()`.
final class NeumorphicSizeObserver: UIView {
    init() {
        super.init(frame: .zero)
        isUserInteractionEnabled = false
        backgroundColor = .clear
        autoresizingMask = [.flexibleWidth, .flexibleHeight]
    }

    required init?(coder: NSCoder) {
        fatalError("NeumorphicSizeObserver is created in code, never from a nib")
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        superview?.resizeNeumorphicShadows()
    }
}
