import UIKit

/// The colors the neumorphic surface needs. Every value has a sensible default, so a
/// host app injects only what it wants to override via ``Neumorphism/configure(_:)``.
/// Pass dynamic (light/dark) `UIColor`s for automatic dark mode.
public struct NeumorphicColors: Sendable {
    /// The view's own fill color, the base of the raised surface.
    public let surface: UIColor
    /// The darker, shaded corner of the raised look (bottom-right in light mode).
    public let darkShadow: UIColor
    /// The lighter, highlighted corner of the raised look (top-left in light mode).
    public let lightShadow: UIColor
    /// The fill shown while a button is pressed, giving the inset look.
    public let bottom: UIColor

    /// Creates a palette. Every parameter has a default, so pass only what you override.
    /// Pass dynamic (light/dark) `UIColor`s so the look follows the interface style.
    public init(
        surface: UIColor = .systemBackground,
        darkShadow: UIColor = .systemGray,
        lightShadow: UIColor = .white,
        bottom: UIColor = .black
    ) {
        self.surface = surface
        self.darkShadow = darkShadow
        self.lightShadow = lightShadow
        self.bottom = bottom
    }
}
