import SwiftUI

/// The visual appearance of a toast: colors, icon, corner radius, and shadow.
///
/// `ToastStyle` fully describes how a toast is rendered. ToastKit ships four
/// semantic presets — ``info``, ``success``, ``warning`` and ``error`` — and you
/// can build your own for branded toasts:
///
/// ```swift
/// let brand = ToastStyle(
///     background: Color(red: 0.15, green: 0.1, blue: 0.35),
///     foreground: .white,
///     icon: "sparkles",
///     cornerRadius: 16
/// )
/// center.present(Toast(message: "Welcome back!", style: .custom(brand)))
/// ```
public struct ToastStyle: Equatable, Sendable {

    /// The background color of the toast capsule.
    public var background: Color

    /// The color used for the toast's text and icon.
    public var foreground: Color

    /// The default SF Symbol name shown next to the message.
    ///
    /// A toast can override this per-instance via ``Toast/icon``.
    /// Set to `nil` to render the toast without an icon.
    public var icon: String?

    /// The corner radius of the toast container. Defaults to `12`.
    public var cornerRadius: CGFloat

    /// The drop shadow rendered beneath the toast. Defaults to ``ToastShadow/default``.
    public var shadow: ToastShadow

    /// Creates a toast style.
    ///
    /// - Parameters:
    ///   - background: The background color of the toast container.
    ///   - foreground: The color used for text and the icon.
    ///   - icon: An SF Symbol name to display, or `nil` for no icon.
    ///   - cornerRadius: The container corner radius. Defaults to `12`.
    ///   - shadow: The drop shadow configuration. Defaults to ``ToastShadow/default``.
    public init(
        background: Color,
        foreground: Color,
        icon: String? = nil,
        cornerRadius: CGFloat = 12,
        shadow: ToastShadow = .default
    ) {
        self.background = background
        self.foreground = foreground
        self.icon = icon
        self.cornerRadius = cornerRadius
        self.shadow = shadow
    }

    /// The style used by ``Toast/Style-swift.enum/info`` toasts: a blue capsule
    /// with an `info.circle.fill` icon.
    public static let info = ToastStyle(
        background: .blue,
        foreground: .white,
        icon: "info.circle.fill"
    )

    /// The style used by ``Toast/Style-swift.enum/success`` toasts: a green capsule
    /// with a `checkmark.circle.fill` icon.
    public static let success = ToastStyle(
        background: .green,
        foreground: .white,
        icon: "checkmark.circle.fill"
    )

    /// The style used by ``Toast/Style-swift.enum/warning`` toasts: an orange capsule
    /// with an `exclamationmark.triangle.fill` icon.
    public static let warning = ToastStyle(
        background: .orange,
        foreground: .white,
        icon: "exclamationmark.triangle.fill"
    )

    /// The style used by ``Toast/Style-swift.enum/error`` toasts: a red capsule
    /// with an `xmark.octagon.fill` icon.
    public static let error = ToastStyle(
        background: .red,
        foreground: .white,
        icon: "xmark.octagon.fill"
    )
}

/// A drop-shadow description used by ``ToastStyle``.
public struct ToastShadow: Equatable, Sendable {

    /// The shadow color, typically translucent black.
    public var color: Color

    /// The blur radius of the shadow.
    public var radius: CGFloat

    /// The horizontal shadow offset.
    public var x: CGFloat

    /// The vertical shadow offset.
    public var y: CGFloat

    /// Creates a shadow description.
    ///
    /// - Parameters:
    ///   - color: The shadow color. Defaults to 20% black.
    ///   - radius: The blur radius. Defaults to `10`.
    ///   - x: The horizontal offset. Defaults to `0`.
    ///   - y: The vertical offset. Defaults to `4`.
    public init(
        color: Color = .black.opacity(0.2),
        radius: CGFloat = 10,
        x: CGFloat = 0,
        y: CGFloat = 4
    ) {
        self.color = color
        self.radius = radius
        self.x = x
        self.y = y
    }

    /// The default toast shadow: a soft 20% black blur.
    public static let `default` = ToastShadow()

    /// A shadow configuration that renders no visible shadow.
    public static let none = ToastShadow(color: .clear, radius: 0, x: 0, y: 0)
}
