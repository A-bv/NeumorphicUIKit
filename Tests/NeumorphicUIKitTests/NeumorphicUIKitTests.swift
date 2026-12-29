import Testing
import UIKit
@testable import NeumorphicUIKit
@testable import DemoApp

// Serialized because every test shares the `Neumorphism.colors` singleton; running them in
// parallel lets one test's `configure` race into another's assertions.
@Suite(.serialized)
@MainActor
struct NeumorphicUIKitTests {
    @Test func neumorphismInsertsTheTwoNamedShadowLayers() {
        let view = UIView(frame: CGRect(x: 0, y: 0, width: 80, height: 80))
        view.neumorphism(cornerRadius: 10, shadowRadius: 5)

        let names = Set((view.layer.sublayers ?? []).compactMap(\.name))
        #expect(names.contains(NeumorphicLayerName.dark))
        #expect(names.contains(NeumorphicLayerName.light))
    }

    @Test func refreshRepaintsShadowsSynchronously() {
        configureStandardPalette()
        let view = UIView(frame: CGRect(x: 0, y: 0, width: 80, height: 80))
        view.neumorphism(cornerRadius: 10, shadowRadius: 5)

        // Re-inject a new light-shadow color, then refresh, the repaint lands
        // synchronously, so an appearance change shows the right shadow immediately.
        Neumorphism.configure(NeumorphicColors(
            surface: .white, darkShadow: .gray, lightShadow: .green, bottom: .black))
        view.refreshNeumorphicShadows()

        #expect(shadowLayer(view, NeumorphicLayerName.light)?.shadowColor
            == UIColor.green.resolvedColor(with: view.traitCollection).cgColor)
    }

    @Test func pressTogglesBetweenPressedAndRestingFills() {
        configureStandardPalette()
        let view = UIView(frame: CGRect(x: 0, y: 0, width: 80, height: 80))
        view.neumorphism()
        func lightFill() -> CGColor? { shadowLayer(view, NeumorphicLayerName.light)?.backgroundColor }

        view.pressDown()
        #expect(lightFill() == UIColor.gray.resolvedColor(with: view.traitCollection).cgColor)

        view.pressUp()
        #expect(lightFill() == UIColor.white.resolvedColor(with: view.traitCollection).cgColor)
    }

    @Test func refreshKeepsShadowSizeWhenBoundsCollapse() {
        let view = UIView(frame: CGRect(x: 0, y: 0, width: 80, height: 80))
        view.neumorphism()

        // A view sized by a fixed frame (not constraints) can report zero bounds after
        // layout, the shadow must keep its created size through a repaint, not vanish.
        view.bounds = .zero
        view.refreshNeumorphicShadows()

        #expect(shadowLayer(view, NeumorphicLayerName.light)?.frame.size == CGSize(width: 80, height: 80))
    }

    @Test func resizeUpdatesShadowFrameAndCornerToBounds() {
        let view = UIView(frame: CGRect(x: 0, y: 0, width: 80, height: 44))
        view.neumorphism(cornerRadius: 22)

        // The view grows (as a Dynamic Type control would); resizing must follow.
        view.bounds = CGRect(x: 0, y: 0, width: 120, height: 70)
        view.resizeNeumorphicShadows(cornerRadius: 35)

        let dark = shadowLayer(view, NeumorphicLayerName.dark)
        #expect(dark?.frame.size == CGSize(width: 120, height: 70))
        #expect(dark?.cornerRadius == 35)
    }

    @Test func neumorphismIsIdempotentAndDoesNotStackLayers() {
        let view = UIView(frame: CGRect(x: 0, y: 0, width: 80, height: 80))
        view.neumorphism()
        view.neumorphism()

        let shadows = (view.layer.sublayers ?? []).filter {
            $0.name == NeumorphicLayerName.light || $0.name == NeumorphicLayerName.dark
        }
        #expect(shadows.count == 2)
    }

    @Test func settleHoldsThePressedLookThenSettlesToResting() async {
        configureStandardPalette()
        let view = UIView(frame: CGRect(x: 0, y: 0, width: 80, height: 80))
        view.neumorphism()
        func lightFill() -> CGColor? { shadowLayer(view, NeumorphicLayerName.light)?.backgroundColor }

        view.pressDown()
        view.pressUp(settle: true)
        // Still pressed right after touch-up (synchronous, so deterministic).
        #expect(lightFill() == UIColor.gray.resolvedColor(with: view.traitCollection).cgColor)

        // ...and settles to resting once the hold elapses. Poll for it instead of racing a
        // fixed sleep against the 0.2s timer, which is flaky on a loaded CI runner.
        await waitUntil { lightFill() == UIColor.white.resolvedColor(with: view.traitCollection).cgColor }
        #expect(lightFill() == UIColor.white.resolvedColor(with: view.traitCollection).cgColor)
    }

    // MARK: Test helpers

    /// Yields to the main run loop until `condition` holds or `timeout` elapses, so a queued
    /// settle work item can fire. Avoids racing a fixed sleep against a real timer.
    private func waitUntil(timeout: TimeInterval = 2, _ condition: () -> Bool) async {
        let deadline = Date().addingTimeInterval(timeout)
        while !condition() && Date() < deadline {
            try? await Task.sleep(nanoseconds: 10_000_000)
        }
    }

    /// The named shadow sublayer of `view`, if present. Most tests read a shadow's color or
    /// geometry through this, instead of repeating the sublayer-by-name lookup.
    private func shadowLayer(_ view: UIView, _ name: String) -> CALayer? {
        (view.layer.sublayers ?? []).first { $0.name == name }
    }

    /// Injects the palette most tests share: four distinct opaque colors, so each layer's fill
    /// and shadow can be told apart in an assertion.
    private func configureStandardPalette() {
        Neumorphism.configure(NeumorphicColors(
            surface: .white, darkShadow: .gray, lightShadow: .red, bottom: .black))
    }

    @available(iOS 17, *)
    @Test func appearanceChangeRepaintsShadowsAfterRepeatedRestyle() {
        // A dark-aware dark-shadow color: red in light, green in dark.
        Neumorphism.configure(NeumorphicColors(
            surface: .white,
            darkShadow: UIColor { $0.userInterfaceStyle == .dark ? .green : .red },
            lightShadow: .white,
            bottom: .black))

        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 200, height: 200))
        window.overrideUserInterfaceStyle = .light
        let view = UIView(frame: CGRect(x: 0, y: 0, width: 80, height: 80))
        window.addSubview(view)
        window.makeKeyAndVisible()

        // Restyle more than once: the trait observer must not stack, and must still fire.
        view.neumorphism()
        view.neumorphism()
        window.layoutIfNeeded()

        func darkShadowColor() -> CGColor? { shadowLayer(view, NeumorphicLayerName.dark)?.shadowColor }
        #expect(darkShadowColor() == UIColor.red.cgColor)

        // Flip appearance; the iOS 17 observer should repaint to the dark variant.
        window.overrideUserInterfaceStyle = .dark
        window.layoutIfNeeded()
        #expect(darkShadowColor() == UIColor.green.cgColor)
    }

    @available(iOS 17, *)
    @Test func increasingContrastRepaintsShadows() {
        // A contrast-aware dark-shadow color: red at normal contrast, green at high contrast.
        Neumorphism.configure(NeumorphicColors(
            surface: .white,
            darkShadow: UIColor { $0.accessibilityContrast == .high ? .green : .red },
            lightShadow: .white,
            bottom: .black))

        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 200, height: 200))
        let view = UIView(frame: CGRect(x: 0, y: 0, width: 80, height: 80))
        window.addSubview(view)
        window.makeKeyAndVisible()
        view.neumorphism()

        func darkShadowColor() -> CGColor? { shadowLayer(view, NeumorphicLayerName.dark)?.shadowColor }
        #expect(darkShadowColor() == UIColor.red.cgColor)

        // Increase Contrast changes the colors without touching light/dark; the view must
        // still repaint itself to the high-contrast variant on its own.
        window.traitOverrides.accessibilityContrast = .high
        window.layoutIfNeeded()
        #expect(darkShadowColor() == UIColor.green.cgColor)
    }

    @Test func legacyHelperRepaintsHostWhenAppearanceChanges() {
        // The pre-iOS 17 fallback. Red in light, green in dark.
        Neumorphism.configure(NeumorphicColors(
            surface: .white,
            darkShadow: UIColor { $0.userInterfaceStyle == .dark ? .green : .red },
            lightShadow: .white,
            bottom: .black))

        // Give the host bare named shadow layers *without* neumorphism(), so no iOS 17
        // observer exists and only the helper can drive the repaint.
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 200, height: 200))
        window.overrideUserInterfaceStyle = .light
        let host = UIView(frame: CGRect(x: 0, y: 0, width: 80, height: 80))
        window.addSubview(host)
        window.makeKeyAndVisible()
        for name in [NeumorphicLayerName.light, NeumorphicLayerName.dark] {
            let layer = CALayer()
            layer.name = name
            host.layer.addSublayer(layer)
        }
        host.refreshNeumorphicShadows()

        host.addSubview(NeumorphicTraitObserver())

        func darkShadowColor() -> CGColor? { shadowLayer(host, NeumorphicLayerName.dark)?.shadowColor }
        #expect(darkShadowColor() == UIColor.red.cgColor)

        window.overrideUserInterfaceStyle = .dark
        window.layoutIfNeeded()
        #expect(darkShadowColor() == UIColor.green.cgColor)
    }

    @Test func pressDownDuringPendingSettleKeepsThePressedLook() async {
        configureStandardPalette()
        let view = UIView(frame: CGRect(x: 0, y: 0, width: 80, height: 80))
        view.neumorphism()
        func lightFill() -> CGColor? { shadowLayer(view, NeumorphicLayerName.light)?.backgroundColor }

        view.pressDown()
        view.pressUp(settle: true)   // schedules a settle-to-resting in 0.2s
        view.pressDown()             // a fresh press must cancel that pending settle

        // Wait well past the original settle window; the stale timer must not fire and flip
        // the view back to resting mid-press.
        try? await Task.sleep(nanoseconds: 400_000_000)
        #expect(lightFill() == UIColor.gray.resolvedColor(with: view.traitCollection).cgColor)
    }

    @Test func pressDownRecolorsBothLayersInLightMode() {
        configureStandardPalette()
        let view = UIView(frame: CGRect(x: 0, y: 0, width: 80, height: 80))
        view.neumorphism()
        let tc = view.traitCollection

        view.pressDown()
        // All four pressed-state assignments, not just the light layer's fill.
        #expect(shadowLayer(view, NeumorphicLayerName.light)?.backgroundColor == UIColor.gray.resolvedColor(with: tc).cgColor)
        #expect(shadowLayer(view, NeumorphicLayerName.light)?.shadowColor == UIColor.gray.withAlphaComponent(0.5).resolvedColor(with: tc).cgColor)
        #expect(shadowLayer(view, NeumorphicLayerName.dark)?.backgroundColor == UIColor.black.resolvedColor(with: tc).cgColor)
        #expect(shadowLayer(view, NeumorphicLayerName.dark)?.shadowColor == UIColor.red.resolvedColor(with: tc).cgColor)
    }

    @available(iOS 17, *)
    @Test func pressDownUsesFullStrengthShadowInDarkMode() {
        configureStandardPalette()
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 200, height: 200))
        window.overrideUserInterfaceStyle = .dark
        let view = UIView(frame: CGRect(x: 0, y: 0, width: 80, height: 80))
        window.addSubview(view)
        window.makeKeyAndVisible()
        view.neumorphism()

        view.pressDown()
        // In dark mode the light layer's shadow is the full dark-shadow color, not the
        // half-alpha variant used in light mode, this exercises the isDark branch.
        #expect(shadowLayer(view, NeumorphicLayerName.light)?.shadowColor
            == UIColor.gray.resolvedColor(with: view.traitCollection).cgColor)
    }

    @Test func operationsOnAnUnstyledViewAreSafeNoOps() async {
        let bare = UIView(frame: CGRect(x: 0, y: 0, width: 60, height: 60))

        // None of these were preceded by neumorphism(); all must be harmless no-ops.
        bare.pressDown()
        bare.pressUp(settle: true)
        bare.refreshNeumorphicShadows()
        bare.resizeNeumorphicShadows(cornerRadius: 10)
        // Let the scheduled settle work item fire; it must not crash on a view with no shadows.
        try? await Task.sleep(nanoseconds: 300_000_000)

        let named = (bare.layer.sublayers ?? []).filter {
            $0.name == NeumorphicLayerName.light || $0.name == NeumorphicLayerName.dark
        }
        #expect(named.isEmpty)
    }

    @Test func neumorphismAppliesGeometryAndRasterization() {
        let view = UIView(frame: CGRect(x: 0, y: 0, width: 100, height: 100))
        view.layer.cornerRadius = 12          // cornerRadius defaults to the view's own value
        view.neumorphism(shadowRadius: 7)

        let dark = shadowLayer(view, NeumorphicLayerName.dark)
        let light = shadowLayer(view, NeumorphicLayerName.light)
        #expect(dark?.cornerRadius == 12)
        #expect(light?.cornerRadius == 12)
        #expect(dark?.shadowRadius == 7)
        // The two layers cast mirrored offsets, this is what makes the surface look raised.
        #expect(dark?.shadowOffset == CGSize(width: 7, height: 7))
        #expect(light?.shadowOffset == CGSize(width: -7, height: -7))
        #expect(dark?.shouldRasterize == true)
        #expect(dark?.rasterizationScale == view.traitCollection.displayScale)
    }

    @available(iOS 17, *)
    @Test func removeNeumorphismClearsLayersObserverAndRegistration() {
        // A dark-aware color, so a stray repaint after removal would change an observable color.
        Neumorphism.configure(NeumorphicColors(
            surface: .white,
            darkShadow: UIColor { $0.userInterfaceStyle == .dark ? .green : .red },
            lightShadow: .white,
            bottom: .black))
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 200, height: 200))
        window.overrideUserInterfaceStyle = .light
        let view = UIView(frame: CGRect(x: 0, y: 0, width: 80, height: 80))
        window.addSubview(view)
        window.makeKeyAndVisible()
        view.neumorphism()                         // adds the layers and the iOS 17 registration
        view.addSubview(NeumorphicTraitObserver())  // also exercise removal of the legacy observer

        #expect(shadowLayer(view, NeumorphicLayerName.dark) != nil)
        #expect(view.subviews.contains { $0 is NeumorphicTraitObserver })

        view.removeNeumorphism()

        // The layers and the legacy observer are gone.
        #expect(NeumorphicLayerName.all.allSatisfy { shadowLayer(view, $0) == nil })
        #expect(view.subviews.contains { $0 is NeumorphicTraitObserver } == false)

        // The iOS 17 registration is gone too: a bare named layer added back is left untouched
        // when the appearance flips, because nothing observes the change any more. If removal
        // stopped unregistering, this layer would be repainted to the dark variant.
        let probe = CALayer()
        probe.name = NeumorphicLayerName.dark
        probe.shadowColor = UIColor.blue.cgColor
        view.layer.addSublayer(probe)
        window.overrideUserInterfaceStyle = .dark
        window.layoutIfNeeded()
        #expect(probe.shadowColor == UIColor.blue.cgColor)
    }

    @available(iOS 17, *)
    @Test func restylingThenRemovingLeavesNoLeftoverObserver() {
        // Guards the iOS 17 de-dup: each restyle must replace the previous appearance
        // registration, not stack a second one, so removal clears every registration. A
        // dark-aware color, so a leftover registration's repaint would change an observable color.
        Neumorphism.configure(NeumorphicColors(
            surface: .white,
            darkShadow: UIColor { $0.userInterfaceStyle == .dark ? .green : .red },
            lightShadow: .white,
            bottom: .black))
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 200, height: 200))
        window.overrideUserInterfaceStyle = .light
        let view = UIView(frame: CGRect(x: 0, y: 0, width: 80, height: 80))
        window.addSubview(view)
        window.makeKeyAndVisible()

        // Restyle more than once, then remove. Removal unregisters the one current
        // registration; a second restyle that had stacked an extra one would outlive it.
        view.neumorphism()
        view.neumorphism()
        view.removeNeumorphism()

        // A bare named layer added back must stay untouched when the appearance flips: with no
        // registration left, nothing repaints it. A leaked registration would repaint it green.
        let probe = CALayer()
        probe.name = NeumorphicLayerName.dark
        probe.shadowColor = UIColor.blue.cgColor
        view.layer.addSublayer(probe)
        window.overrideUserInterfaceStyle = .dark
        window.layoutIfNeeded()
        #expect(probe.shadowColor == UIColor.blue.cgColor)
    }

    @Test func installingTheLegacyObserverTwiceKeepsOne() {
        // Covers the pre-iOS 17 install path's de-dup by calling it directly. The
        // #available gate that chooses this path over the iOS 17 trait API is never
        // taken here: CI runs a current simulator, so that branch stays unexercised.
        let view = UIView(frame: CGRect(x: 0, y: 0, width: 80, height: 80))
        view.installLegacyAppearanceObserver()
        view.installLegacyAppearanceObserver()
        #expect(view.subviews.filter { $0 is NeumorphicTraitObserver }.count == 1)
    }

    @Test func opaqueLayersCoverAViewsOwnContent() {
        // The package's main documented limit: a view that draws its own content is covered.
        Neumorphism.configure(NeumorphicColors(
            surface: .white, darkShadow: .lightGray, lightShadow: .white, bottom: .black))
        let label = UILabel(frame: CGRect(x: 0, y: 0, width: 80, height: 40))
        label.text = "ABC"
        label.textColor = .black
        label.backgroundColor = .white

        func darkPixels() -> Int {
            let image = UIGraphicsImageRenderer(bounds: label.bounds).image { ctx in
                label.layer.render(in: ctx.cgContext)
            }
            guard let cg = image.cgImage,
                  let data = cg.dataProvider?.data,
                  let ptr = CFDataGetBytePtr(data) else { return -1 }
            var dark = 0
            for y in 0..<cg.height {
                for x in 0..<cg.width {
                    let o = y * cg.bytesPerRow + x * 4
                    if ptr[o] < 64 && ptr[o + 1] < 64 && ptr[o + 2] < 64 { dark += 1 }
                }
            }
            return dark
        }

        let before = darkPixels()
        label.neumorphism()
        let after = darkPixels()
        #expect(before > 0)    // the black text drew dark pixels
        #expect(after == 0)    // the opaque layers now cover them
    }

    @Test func configureStoresTheInjectedPalette() {
        Neumorphism.configure(NeumorphicColors(
            surface: .red, darkShadow: .green, lightShadow: .blue, bottom: .black))

        #expect(Neumorphism.colors.surface == .red)
        #expect(Neumorphism.colors.darkShadow == .green)
        #expect(Neumorphism.colors.lightShadow == .blue)
        #expect(Neumorphism.colors.bottom == .black)
    }

    @available(iOS 17, *)
    @Test func appearanceChangeDuringAPressKeepsThePressedLook() {
        // `bottom` is the dark layer's pressed fill; make it dark-aware so a pressed repaint
        // (bottom) is told apart from a resting one (surface) after the appearance flips.
        Neumorphism.configure(NeumorphicColors(
            surface: .white,
            darkShadow: .gray,
            lightShadow: .white,
            bottom: UIColor { $0.userInterfaceStyle == .dark ? .green : .red }))
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 200, height: 200))
        window.overrideUserInterfaceStyle = .light
        let view = UIView(frame: CGRect(x: 0, y: 0, width: 80, height: 80))
        window.addSubview(view)
        window.makeKeyAndVisible()
        view.neumorphism()

        view.pressDown()
        func darkFill() -> CGColor? { shadowLayer(view, NeumorphicLayerName.dark)?.backgroundColor }
        // Pressed: the dark layer is filled with `bottom` (red in light).
        #expect(darkFill() == UIColor.red.cgColor)

        // Flip appearance while still pressed. The repaint must keep the pressed fill (the dark
        // variant of `bottom`, green), not revert to the resting surface (white).
        window.overrideUserInterfaceStyle = .dark
        window.layoutIfNeeded()
        #expect(darkFill() == UIColor.green.cgColor)
    }

    @Test func theShadowFollowsTheViewSizeWithoutAManualResizeCall() {
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 300, height: 300))
        let view = UIView(frame: CGRect(x: 0, y: 0, width: 80, height: 44))
        window.addSubview(view)
        window.makeKeyAndVisible()
        view.neumorphism(cornerRadius: 10)

        // The view grows, as a Dynamic Type control would. No resizeNeumorphicShadows() call;
        // the package's own size watcher must follow the new bounds on the next layout pass.
        view.frame = CGRect(x: 0, y: 0, width: 160, height: 90)
        window.layoutIfNeeded()

        #expect(shadowLayer(view, NeumorphicLayerName.dark)?.frame.size == CGSize(width: 160, height: 90))
    }

    @Test func aViewRaisedInViewDidLoadFollowsItsAutoLayoutSize() {
        // Raise the view before it has a size, as a call in viewDidLoad does, then let Auto
        // Layout size it. The shadows must follow each new size with no manual resize call.
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 400, height: 800))
        let card = UIView()
        card.translatesAutoresizingMaskIntoConstraints = false
        window.addSubview(card)
        window.makeKeyAndVisible()
        NSLayoutConstraint.activate([
            card.topAnchor.constraint(equalTo: window.topAnchor),
            card.leadingAnchor.constraint(equalTo: window.leadingAnchor),
            card.widthAnchor.constraint(equalTo: window.widthAnchor, multiplier: 0.5),
            card.heightAnchor.constraint(equalToConstant: 120),
        ])
        card.neumorphism(cornerRadius: 16)   // raised while still at its zero start size

        for width in [400.0, 700.0, 300.0] {
            window.frame.size.width = width
            window.layoutIfNeeded()
            #expect(shadowLayer(card, NeumorphicLayerName.dark)?.frame.size == CGSize(width: width / 2, height: 120))
        }
    }

    @Test func theDemoButtonTitleMeetsAAContrastInLightMode() {
        // The demo's light-mode title (0x4C5666) on its surface (0xE0E5EC) must clear the WCAG
        // 2.1 AA ratio of 4.5:1 that the earlier 0x6B7A90 title (3.45:1) missed. Keep these two
        // values in step with DemoViewController.
        func luminance(_ hex: UInt) -> Double {
            func channel(_ c: Double) -> Double {
                c <= 0.03928 ? c / 12.92 : pow((c + 0.055) / 1.055, 2.4)
            }
            let r = channel(Double((hex >> 16) & 0xFF) / 255)
            let g = channel(Double((hex >> 8) & 0xFF) / 255)
            let b = channel(Double(hex & 0xFF) / 255)
            return 0.2126 * r + 0.7152 * g + 0.0722 * b
        }
        let title = luminance(0x4C5666)
        let surface = luminance(0xE0E5EC)
        let ratio = (max(title, surface) + 0.05) / (min(title, surface) + 0.05)
        #expect(ratio >= 4.5)
    }

    @Test func theDemoButtonGrowsWithLargerText() {
        // The button sizes to its title, so a larger text size is not clipped: at the largest
        // accessibility text size it must be wider than at the default size.
        guard #available(iOS 17, *) else { return }   // the text-size override needs iOS 17+
        func buttonWidth(_ category: UIContentSizeCategory) -> CGFloat {
            let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 600, height: 380))
            window.traitOverrides.preferredContentSizeCategory = category
            let vc = DemoViewController()
            window.rootViewController = vc
            window.makeKeyAndVisible()
            window.layoutIfNeeded()
            vc.view.layoutIfNeeded()
            return vc.view.subviews.compactMap { $0 as? UIButton }.first?.bounds.width ?? 0
        }
        #expect(buttonWidth(.accessibilityExtraExtraExtraLarge) > buttonWidth(.large))
    }

    @Test func theDemoButtonWiresTheFingerSlideEvents() {
        // The press must end when the finger slides off the button, and return when it slides back.
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 600, height: 380))
        let vc = DemoViewController()
        window.rootViewController = vc
        window.makeKeyAndVisible()
        window.layoutIfNeeded()

        let button = vc.view.subviews.compactMap { $0 as? UIButton }.first!
        #expect(button.actions(forTarget: vc, forControlEvent: .touchDragEnter) == ["down"])  // slides back on: pressed
        #expect(button.actions(forTarget: vc, forControlEvent: .touchDragExit) == ["up"])      // slides off: raised
        #expect(button.actions(forTarget: vc, forControlEvent: .touchDown) == ["down"])
        #expect(button.actions(forTarget: vc, forControlEvent: .touchUpInside) == ["up"])
    }
}
