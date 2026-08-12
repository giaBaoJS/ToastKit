import SwiftUI

/// The visual representation of a single ``Toast``.
///
/// Rendered by the ``SwiftUICore/View/toastKit(center:)`` modifier; you rarely
/// create this view yourself, but it is public so it can be embedded in custom
/// containers or previews.
public struct ToastView: View {

    private let toast: Toast
    private let onDismiss: (@MainActor () -> Void)?

    @State private var dragOffset: CGFloat = 0

    /// The drag distance (in points) that dismisses the toast.
    private static let dismissThreshold: CGFloat = 30

    /// Creates a toast view.
    ///
    /// - Parameters:
    ///   - toast: The toast to render.
    ///   - onDismiss: Called when the user swipes the toast away
    ///     (up for ``Toast/Position-swift.enum/top`` toasts, down for
    ///     ``Toast/Position-swift.enum/bottom`` toasts).
    public init(toast: Toast, onDismiss: (@MainActor () -> Void)? = nil) {
        self.toast = toast
        self.onDismiss = onDismiss
    }

    private var style: ToastStyle { toast.style.resolved }

    public var body: some View {
        HStack(alignment: .center, spacing: 10) {
            if let icon = toast.resolvedIcon {
                Image(systemName: icon)
                    .font(.body.weight(.semibold))
                    .accessibilityHidden(true)
            }
            VStack(alignment: .leading, spacing: 2) {
                if let title = toast.title {
                    Text(title)
                        .font(.subheadline.weight(.semibold))
                }
                Text(toast.message)
                    .font(.subheadline)
            }
            .multilineTextAlignment(.leading)
        }
        .foregroundStyle(style.foreground)
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: style.cornerRadius, style: .continuous)
                .fill(style.background)
                .shadow(
                    color: style.shadow.color,
                    radius: style.shadow.radius,
                    x: style.shadow.x,
                    y: style.shadow.y
                )
        )
        .offset(y: dragOffset)
        .gesture(dragToDismiss)
        .onTapGesture { toast.onTap?() }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(toast.onTap != nil ? .isButton : [])
        .accessibilityAction(named: Text("Dismiss")) { onDismiss?() }
    }

    private var dragToDismiss: some Gesture {
        DragGesture(minimumDistance: 10)
            .onChanged { value in
                // Only follow the finger toward the dismissal edge; resist the
                // opposite direction with a gentle rubber-band.
                let translation = value.translation.height
                switch toast.position {
                case .top:
                    dragOffset = translation < 0 ? translation : translation / 8
                case .bottom:
                    dragOffset = translation > 0 ? translation : translation / 8
                }
            }
            .onEnded { value in
                let translation = value.translation.height
                let dismissed: Bool
                switch toast.position {
                case .top: dismissed = translation < -Self.dismissThreshold
                case .bottom: dismissed = translation > Self.dismissThreshold
                }
                if dismissed {
                    onDismiss?()
                } else {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                        dragOffset = 0
                    }
                }
            }
    }
}
