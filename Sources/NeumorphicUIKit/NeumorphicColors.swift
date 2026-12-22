import UIKit

/// The four colors the neumorphic surface uses. Each has a default, but two of them
/// (`lightShadow` is `.white`, `bottom` is `.black`) are fixed, so the default palette does
/// not fully follow dark mode. Pass dynamic (light/dark) `UIColor`s, for example a color set
/// from your asset catalog, so the look adapts.
public struct NeumorphicColors: Sendable {
    /// The view's own fill color, the base of the raised surface.
    public let surface: UIColor
    /// The darker shadow, cast toward the bottom-right of the view.
    public let darkShadow: UIColor
    /// The lighter highlight, cast toward the top-left of the view.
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
