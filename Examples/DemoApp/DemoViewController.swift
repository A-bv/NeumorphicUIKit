import UIKit
import NeumorphicUIKit

// A small, self-contained demo that ties the README snippets together: inject a
// palette once, raise a card, and drive a button's pressed look from its touches.
//
// To run it, add NeumorphicUIKit to an iOS app via Swift Package Manager, drop this
// file in, and make `DemoViewController` the root view controller. Call
// `Neumorphism.configure(.demo)` once at launch, e.g. in the app delegate's
// `application(_:didFinishLaunchingWithOptions:)`, before any styled view appears.
//
// The palette below uses dynamic (light/dark) colors, which is what makes the
// automatic light/dark switch visible.

extension NeumorphicColors {
    /// A sample soft-gray palette with light and dark variants.
    static let demo = NeumorphicColors(
        surface: .demo(light: 0xE0E5EC, dark: 0x2A2D32),
        darkShadow: .demo(light: 0xA3B1C6, dark: 0x181A1E),
        lightShadow: .demo(light: 0xFFFFFF, dark: 0x363A42),
        bottom: .demo(light: 0xC8CED9, dark: 0x1E2025))
}

final class DemoViewController: UIViewController {
    private let card = UIView()
    private let button = UIButton(type: .custom)

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .demo(light: 0xE0E5EC, dark: 0x2A2D32)

        card.bounds = CGRect(x: 0, y: 0, width: 140, height: 140)
        view.addSubview(card)

        button.setTitle("Button", for: .normal)
        // Dark enough to clear WCAG AA contrast (4.5:1) on the light surface.
        button.setTitleColor(.demo(light: 0x4C5666, dark: 0xAEB6C2), for: .normal)
        // A scalable font so the title follows the user's text size.
        button.titleLabel?.font = UIFontMetrics(forTextStyle: .body)
            .scaledFont(for: .systemFont(ofSize: 20, weight: .semibold))
        button.titleLabel?.adjustsFontForContentSizeCategory = true
        // Drive the pressed look from the button's own touch events. Tracking the drag events too
        // means the press ends if the finger slides off the button, and returns if it slides back.
        button.addTarget(self, action: #selector(down), for: [.touchDown, .touchDragEnter])
        button.addTarget(self, action: #selector(up), for: [.touchUpInside, .touchUpOutside, .touchDragExit, .touchCancel])
        sizeButtonToTitle()
        view.addSubview(button)

        // Re-lay out when the user changes their text size, so the button keeps fitting its title.
        NotificationCenter.default.addObserver(
            self, selector: #selector(textSizeChanged),
            name: UIContentSizeCategory.didChangeNotification, object: nil)

        // Raise both views up front; styled once, they keep themselves correct on size changes
        // (the button as its text grows), light/dark, and contrast, with no further calls.
        card.neumorphism(cornerRadius: 30, shadowRadius: 10)
        button.neumorphism(cornerRadius: 22, shadowRadius: 8)
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        sizeButtonToTitle()
        let gap: CGFloat = 28
        let total = card.bounds.width + gap + button.bounds.width
        let startX = view.bounds.midX - total / 2
        card.center = CGPoint(x: startX + card.bounds.width / 2, y: view.bounds.midY)
        button.center = CGPoint(x: startX + card.bounds.width + gap + button.bounds.width / 2,
                                y: view.bounds.midY)
    }

    /// Sizes the button to its title plus padding, so a larger text size is never clipped.
    private func sizeButtonToTitle() {
        let title = button.titleLabel?.intrinsicContentSize ?? CGSize(width: 80, height: 24)
        button.bounds = CGRect(x: 0, y: 0, width: ceil(title.width) + 56, height: ceil(title.height) + 32)
    }

    @objc private func textSizeChanged() { view.setNeedsLayout() }

    @objc private func down() { button.pressDown() }            // finger on the button: pressed look
    @objc private func up() { button.pressUp(settle: true) }    // finger up or off the button: back to raised
}

private extension UIColor {
    /// A dynamic color built from two `0xRRGGBB` values, one per interface style.
    static func demo(light: UInt, dark: UInt) -> UIColor {
        func rgb(_ hex: UInt) -> UIColor {
            UIColor(red: CGFloat((hex >> 16) & 0xFF) / 255,
                    green: CGFloat((hex >> 8) & 0xFF) / 255,
                    blue: CGFloat(hex & 0xFF) / 255,
                    alpha: 1)
        }
        return UIColor { $0.userInterfaceStyle == .dark ? rgb(dark) : rgb(light) }
    }
}
