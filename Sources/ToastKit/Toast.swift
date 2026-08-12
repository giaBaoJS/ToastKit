import SwiftUI

/// A single toast notification: a short, transient message presented over your UI.
///
/// A `Toast` is a plain value. Create one and hand it to a ``ToastCenter``:
///
/// ```swift
/// ToastCenter.shared.present(
///     Toast(
///         message: "Profile saved",
///         title: "Success",
///         style: .success,
///         duration: .seconds(2),
///         position: .top
///     )
/// )
/// ```
///
/// For the common cases, use the semantic factory helpers:
///
/// ```swift
/// ToastCenter.shared.present(.success("Saved"))
/// ToastCenter.shared.present(.error("Upload failed", title: "Network"))
/// ```
public struct Toast: Identifiable, Equatable, Sendable {

    /// How long a toast stays on screen before auto-dismissing.
    public enum Duration: Equatable, Sendable {
        /// Dismiss automatically after the given number of seconds.
        case seconds(Double)
        /// Never auto-dismiss. The toast stays until dismissed by gesture,
        /// ``ToastCenter/dismissCurrent()`` or ``ToastCenter/dismissAll()``.
        case infinite

        /// The library default: 3 seconds.
        public static let `default` = Duration.seconds(3)
    }

    /// The screen edge a toast is anchored to.
    public enum Position: Equatable, Sendable {
        /// Present the toast at the top of the screen; swipe up dismisses it.
        case top
        /// Present the toast at the bottom of the screen; swipe down dismisses it.
        case bottom
    }

    /// The semantic look of a toast.
    public enum Style: Equatable, Sendable {
        /// Neutral informational styling (blue).
        case info
        /// Positive confirmation styling (green).
        case success
        /// Cautionary styling (orange).
        case warning
        /// Failure styling (red).
        case error
        /// A fully custom ``ToastStyle``.
        case custom(ToastStyle)

        /// The concrete ``ToastStyle`` this case resolves to.
        public var resolved: ToastStyle {
            switch self {
            case .info: return .info
            case .success: return .success
            case .warning: return .warning
            case .error: return .error
            case .custom(let style): return style
            }
        }
    }

    /// A stable identity for the toast, used for queueing and transitions.
    public let id: UUID

    /// The main text of the toast.
    public var message: String

    /// An optional emphasized title rendered above ``message``.
    public var title: String?

    /// The semantic or custom style of the toast. Defaults to ``Style-swift.enum/info``.
    public var style: Style

    /// An SF Symbol name that overrides the style's default icon.
    ///
    /// When `nil`, the icon from ``ToastStyle/icon`` is used.
    public var icon: String?

    /// How long the toast stays visible. Defaults to ``Duration-swift.enum/default`` (3 seconds).
    public var duration: Duration

    /// The screen edge the toast is presented from. Defaults to ``Position-swift.enum/bottom``.
    public var position: Position

    /// An action invoked when the user taps the toast.
    ///
    /// Tapping does not dismiss the toast automatically; call
    /// ``ToastCenter/dismissCurrent()`` from the handler if you want that.
    public var onTap: (@MainActor @Sendable () -> Void)?

    /// Creates a toast.
    ///
    /// - Parameters:
    ///   - message: The main text of the toast.
    ///   - title: An optional emphasized title shown above the message.
    ///   - style: The semantic or custom style. Defaults to `.info`.
    ///   - icon: An SF Symbol name that overrides the style's icon. Defaults to `nil`.
    ///   - duration: How long the toast stays visible. Defaults to 3 seconds.
    ///   - position: The screen edge to present from. Defaults to `.bottom`.
    ///   - onTap: An action invoked when the user taps the toast.
    public init(
        message: String,
        title: String? = nil,
        style: Style = .info,
        icon: String? = nil,
        duration: Duration = .default,
        position: Position = .bottom,
        onTap: (@MainActor @Sendable () -> Void)? = nil
    ) {
        self.id = UUID()
        self.message = message
        self.title = title
        self.style = style
        self.icon = icon
        self.duration = duration
        self.position = position
        self.onTap = onTap
    }

    /// The icon actually rendered: the per-toast ``icon`` override when set,
    /// otherwise the style's ``ToastStyle/icon``.
    public var resolvedIcon: String? {
        icon ?? style.resolved.icon
    }

    public static func == (lhs: Toast, rhs: Toast) -> Bool {
        lhs.id == rhs.id
            && lhs.message == rhs.message
            && lhs.title == rhs.title
            && lhs.style == rhs.style
            && lhs.icon == rhs.icon
            && lhs.duration == rhs.duration
            && lhs.position == rhs.position
    }
}

// MARK: - Semantic factories

public extension Toast {

    /// Creates an info-styled toast: `center.present(.info("Syncing…"))`.
    static func info(
        _ message: String,
        title: String? = nil,
        duration: Duration = .default,
        position: Position = .bottom,
        onTap: (@MainActor @Sendable () -> Void)? = nil
    ) -> Toast {
        Toast(message: message, title: title, style: .info, duration: duration, position: position, onTap: onTap)
    }

    /// Creates a success-styled toast: `center.present(.success("Saved"))`.
    static func success(
        _ message: String,
        title: String? = nil,
        duration: Duration = .default,
        position: Position = .bottom,
        onTap: (@MainActor @Sendable () -> Void)? = nil
    ) -> Toast {
        Toast(message: message, title: title, style: .success, duration: duration, position: position, onTap: onTap)
    }

    /// Creates a warning-styled toast: `center.present(.warning("Low storage"))`.
    static func warning(
        _ message: String,
        title: String? = nil,
        duration: Duration = .default,
        position: Position = .bottom,
        onTap: (@MainActor @Sendable () -> Void)? = nil
    ) -> Toast {
        Toast(message: message, title: title, style: .warning, duration: duration, position: position, onTap: onTap)
    }

    /// Creates an error-styled toast: `center.present(.error("Upload failed"))`.
    static func error(
        _ message: String,
        title: String? = nil,
        duration: Duration = .default,
        position: Position = .bottom,
        onTap: (@MainActor @Sendable () -> Void)? = nil
    ) -> Toast {
        Toast(message: message, title: title, style: .error, duration: duration, position: position, onTap: onTap)
    }
}
