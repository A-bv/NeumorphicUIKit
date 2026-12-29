import UIKit

/// Names of the two shadow layers the library inserts. Prefixed so they cannot collide
/// with a sublayer the host view already owns. Internal so the tests can use the real names.
enum NeumorphicLayerName {
    static let light = "NeumorphicUIKit.lightShadow"
    static let dark = "NeumorphicUIKit.darkShadow"
    static let all = [light, dark]
}

public extension UIView {
    /// Adds the two offset shadow layers that create the neumorphic "raised" look and keeps
    /// them correct on their own: they repaint on any appearance change that affects the colors
    /// (light/dark, Increase Contrast) on every supported iOS version, with no further calls
    /// from the host.
    ///
    /// The layers are opaque and fill the view's bounds, so they cover content the view draws
    /// in its own layer (a `UILabel`'s text, a `UIImageView`'s image). Style a view whose
    /// content lives in subviews (a plain `UIView`, a `UIButton`), or wrap a self-drawing view
    /// in a plain container and style the container.
    ///
    /// The shadows follow the view's size on their own, so a view that grows or shrinks (an Auto
    /// Layout view, a control whose title grows with Dynamic Type) keeps its look with no further
    /// call. Do not clip the view (`clipsToBounds`, `masksToBounds`): the shadow is cast outside
    /// its bounds. `cornerRadius` defaults to the view's own `layer.cornerRadius`. Pass dynamic
    /// `UIColor`s (ones with light/dark or high-contrast variants) to ``Neumorphism/configure(_:)``
    /// for the automatic repaint to be visible.
    func neumorphism(cornerRadius: CGFloat? = nil, shadowRadius: CGFloat = 5) {
        // Re-styling a view (or a reused cell) replaces its shadows, not stacks a second pair.
        for name in NeumorphicLayerName.all {
            sublayer(named: name)?.removeFromSuperlayer()
        }
        let corner = cornerRadius ?? layer.cornerRadius
        for (name, direction) in [(NeumorphicLayerName.dark, CGFloat(1)), (NeumorphicLayerName.light, CGFloat(-1))] {
            let shadow = CALayer()
            shadow.name = name
            shadow.frame = layer.bounds
            shadow.cornerRadius = corner
            shadow.shadowOpacity = 1
            shadow.shadowRadius = shadowRadius
            shadow.shadowOffset = CGSize(width: direction * shadowRadius, height: direction * shadowRadius)
            shadow.shadowPerformanceBoost(scale: traitCollection.displayScale)
            layer.insertSublayer(shadow, at: 0)
        }
        applyRestingShadows()
        observeAppearanceChanges()
        installSizeObserver()
    }

    /// Removes everything ``neumorphism(cornerRadius:shadowRadius:)`` added: the two shadow
    /// layers, the appearance and size watchers, and any pending press. Call it before reusing a
    /// view (a reused cell) so the watchers are not kept alive.
    func removeNeumorphism() {
        cancelPendingSettle()
        isPressed = false
        for name in NeumorphicLayerName.all {
            sublayer(named: name)?.removeFromSuperlayer()
        }
        if #available(iOS 17, *), let previous = traitRegistration as? UITraitChangeRegistration {
            unregisterForTraitChanges(previous)
            traitRegistration = nil
        }
        subviews.compactMap { $0 as? NeumorphicTraitObserver }.forEach { $0.removeFromSuperview() }
        subviews.compactMap { $0 as? NeumorphicSizeObserver }.forEach { $0.removeFromSuperview() }
    }

    /// Pressed (inset) look. Call it on touch-down, or when the finger slides back onto the button.
    func pressDown() {
        cancelPendingSettle()
        isPressed = true
        applyPressedShadows()
    }

    /// Resting (raised) look. Call it on touch-up, or when the finger slides off the button.
    /// `settle` holds the pressed look for a beat first, so a quick tap stays visible.
    func pressUp(settle: Bool = false) {
        cancelPendingSettle()
        guard settle else { return applyRestingShadows() }
        let work = DispatchWorkItem { [weak self] in
            self?.pendingSettle = nil
            self?.applyRestingShadows()
        }
        pendingSettle = work
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2, execute: work)
    }

    /// Repaints the shadows for the current appearance. This happens automatically on any change
    /// that affects the colors (light/dark, Increase Contrast) on every supported iOS version,
    /// so calling it directly is rarely needed: it is a manual escape hatch.
    func refreshNeumorphicShadows() {
        // Repaint to the look the view is actually in: an appearance change mid-press must keep
        // a held control pressed, not snap it back to the raised look.
        if isPressed { applyPressedShadows() } else { applyRestingShadows() }
    }

    /// Resizes the shadow layers to the view's current `bounds` (and an optional new
    /// `cornerRadius`). The shadows already follow the view's size on their own, so this is
    /// rarely needed: reach for it to change the corner radius after a resize, or to force an
    /// immediate re-fit outside the normal layout pass.
    func resizeNeumorphicShadows(cornerRadius: CGFloat? = nil) {
        // Disable implicit animation so the shadow does not animate to the new frame.
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        for name in NeumorphicLayerName.all {
            guard let shadow = sublayer(named: name) else { continue }
            shadow.frame = layer.bounds
            if let cornerRadius { shadow.cornerRadius = cornerRadius }
        }
        CATransaction.commit()
    }
}

private extension UIView {
    // Stable, unique key for the per-view pending-settle work item. A `static let` pointer
    // sidesteps the mutable-static concerns of the `&someVar` associated-object idiom.
    static let pendingSettleKey = malloc(1)!

    /// The not-yet-fired `pressUp(settle:)` work item, if any.
    var pendingSettle: DispatchWorkItem? {
        get { objc_getAssociatedObject(self, UIView.pendingSettleKey) as? DispatchWorkItem }
        set { objc_setAssociatedObject(self, UIView.pendingSettleKey, newValue, .OBJC_ASSOCIATION_RETAIN_NONATOMIC) }
    }

    /// Cancels a queued settle so a fresh press (or an immediate resting flip) is not clobbered
    /// when the old timer fires.
    func cancelPendingSettle() {
        pendingSettle?.cancel()
        pendingSettle = nil
    }

    // Stable key for the stored trait-change registration, so a restyle can drop the
    // previous observer instead of stacking a new one on top of it.
    static let traitRegistrationKey = malloc(1)!

    /// The view's current appearance-change registration, if any. Stored as `Any?` so the
    /// property needs no iOS 17 availability annotation; callers cast at the use site.
    var traitRegistration: Any? {
        get { objc_getAssociatedObject(self, UIView.traitRegistrationKey) }
        set { objc_setAssociatedObject(self, UIView.traitRegistrationKey, newValue, .OBJC_ASSOCIATION_RETAIN_NONATOMIC) }
    }

    // Stable key for the pressed-state flag, so a repaint mid-press restores the pressed look
    // rather than the resting one.
    static let isPressedKey = malloc(1)!

    /// Whether the view is currently showing its pressed look.
    var isPressed: Bool {
        get { objc_getAssociatedObject(self, UIView.isPressedKey) as? Bool ?? false }
        set { objc_setAssociatedObject(self, UIView.isPressedKey, newValue, .OBJC_ASSOCIATION_RETAIN_NONATOMIC) }
    }

    func applyRestingShadows() {
        isPressed = false
        let colors = Neumorphism.colors
        for name in NeumorphicLayerName.all {
            guard let shadow = sublayer(named: name) else { continue }
            shadow.backgroundColor = colors.surface.resolvedColor(with: traitCollection).cgColor
            shadow.shadowColor = (name == NeumorphicLayerName.light ? colors.lightShadow : colors.darkShadow)
                .resolvedColor(with: traitCollection).cgColor
        }
    }

    func applyPressedShadows() {
        let colors = Neumorphism.colors
        let isDark = traitCollection.userInterfaceStyle == .dark
        // These are drop shadows, not inner shadows, so the inset look is faked by recoloring:
        // each layer is filled with the opposite tone of its name and casts the opposite shadow.
        if let light = sublayer(named: NeumorphicLayerName.light) {
            light.backgroundColor = colors.darkShadow.resolvedColor(with: traitCollection).cgColor
            light.shadowColor = (isDark ? colors.darkShadow : colors.darkShadow.withAlphaComponent(0.5))
                .resolvedColor(with: traitCollection).cgColor
        }
        if let down = sublayer(named: NeumorphicLayerName.dark) {
            down.backgroundColor = colors.bottom.resolvedColor(with: traitCollection).cgColor
            down.shadowColor = colors.lightShadow.resolvedColor(with: traitCollection).cgColor
        }
    }

    func sublayer(named name: String) -> CALayer? {
        (layer.sublayers ?? []).first { $0.name == name }
    }

    /// Sets the view up to repaint itself whenever the colors resolve differently (light/dark,
    /// Increase Contrast, and the like), so the host never has to. On iOS 17+ this uses the
    /// trait-change API directly on the shadowed view; earlier systems fall back to a helper
    /// subview that watches for the same changes.
    ///
    /// Either way re-styling (e.g. a reused cell) replaces the existing watcher rather than
    /// stacking a second one, so an appearance change repaints the view exactly once.
    func observeAppearanceChanges() {
        if #available(iOS 17, *) {
            if let previous = traitRegistration as? UITraitChangeRegistration {
                unregisterForTraitChanges(previous)
            }
            // Repaint on any trait that changes how a dynamic color resolves, not only
            // light/dark: Increase Contrast, interface level and display gamut shift it too.
            let colorTraits: [any UITraitDefinition.Type] = [
                UITraitUserInterfaceStyle.self,
                UITraitAccessibilityContrast.self,
                UITraitUserInterfaceLevel.self,
                UITraitDisplayGamut.self,
            ]
            traitRegistration = registerForTraitChanges(colorTraits) { (view: UIView, _) in
                view.refreshNeumorphicShadows()
            }
        } else {
            installLegacyAppearanceObserver()
        }
    }
}

extension UIView {
    /// Pre-iOS 17 fallback: one hidden `NeumorphicTraitObserver` subview watches for the
    /// appearance change. Replaces any existing one so a restyle does not stack observers.
    /// Internal (not private) so it can be tested without an iOS 15 or 16 runtime, the only
    /// systems where `observeAppearanceChanges()` calls it.
    func installLegacyAppearanceObserver() {
        subviews.compactMap { $0 as? NeumorphicTraitObserver }.forEach { $0.removeFromSuperview() }
        addSubview(NeumorphicTraitObserver())
    }

    /// Installs (or replaces) the helper that keeps the shadows matched to the view's size, so a
    /// resize is followed on its own. Replaces any existing one so a restyle does not stack them.
    /// Internal (not private) so the tests can exercise it directly.
    func installSizeObserver() {
        subviews.compactMap { $0 as? NeumorphicSizeObserver }.forEach { $0.removeFromSuperview() }
        let observer = NeumorphicSizeObserver()
        observer.frame = bounds
        addSubview(observer)
    }
}
