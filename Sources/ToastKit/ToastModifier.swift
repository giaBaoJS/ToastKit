import SwiftUI

public extension View {

    /// Installs ToastKit's presentation overlay on this view.
    ///
    /// Apply this once, at the root of your hierarchy (for example on the
    /// content of your `WindowGroup`). Any toast presented on `center` is then
    /// rendered above this view with spring insertion/removal transitions,
    /// anchored to the toast's ``Toast/position`` and inside the safe area.
    ///
    /// ```swift
    /// WindowGroup {
    ///     RootView()
    ///         .toastKit() // shared center
    /// }
    ///
    /// // or with an injected center:
    /// RootView().toastKit(center: myCenter)
    /// ```
    ///
    /// - Parameter center: The ``ToastCenter`` whose toasts this overlay
    ///   renders. Defaults to ``ToastCenter/shared``.
    /// - Returns: A view that renders toast overlays above the original content.
    @MainActor
    func toastKit(center: ToastCenter = .shared) -> some View {
        modifier(ToastKitModifier(center: center))
    }
}

/// The view modifier behind ``SwiftUICore/View/toastKit(center:)``.
struct ToastKitModifier: ViewModifier {

    @ObservedObject var center: ToastCenter
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        content.overlay {
            ZStack {
                if let toast = center.currentToast {
                    ToastView(toast: toast) {
                        center.dismissCurrent()
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .frame(
                        maxWidth: .infinity,
                        maxHeight: .infinity,
                        alignment: toast.position == .top ? .top : .bottom
                    )
                    .transition(transition(for: toast))
                    .id(toast.id)
                }
            }
            .animation(presentationAnimation, value: center.currentToast)
        }
    }

    /// A spring move-and-fade normally; a plain crossfade when the user has
    /// Reduce Motion enabled.
    private func transition(for toast: Toast) -> AnyTransition {
        guard !reduceMotion else { return .opacity }
        let edge: Edge = toast.position == .top ? .top : .bottom
        return .move(edge: edge).combined(with: .opacity)
    }

    private var presentationAnimation: Animation {
        reduceMotion
            ? .easeInOut(duration: 0.2)
            : .spring(response: 0.4, dampingFraction: 0.8)
    }
}
