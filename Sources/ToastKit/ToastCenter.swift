import Foundation
import SwiftUI

/// The presentation engine of ToastKit: a FIFO queue that shows one toast at a
/// time and auto-dismisses it after its duration.
///
/// Attach a center to your view hierarchy once with ``SwiftUICore/View/toastKit(center:)``,
/// then present toasts from anywhere on the main actor:
///
/// ```swift
/// @main struct MyApp: App {
///     var body: some Scene {
///         WindowGroup {
///             RootView()
///                 .toastKit() // uses ToastCenter.shared
///         }
///     }
/// }
///
/// // Later, e.g. in a view model:
/// ToastCenter.shared.present(.success("Saved"))
/// ```
///
/// For previews, tests, or multi-window apps, create your own instances and
/// inject them — nothing in ToastKit requires the shared singleton:
///
/// ```swift
/// let center = ToastCenter()
/// ContentView().toastKit(center: center)
/// ```
///
/// ### Queueing semantics
/// - ``present(_:)`` shows the toast immediately when nothing is on screen,
///   otherwise appends it to ``pending``.
/// - Only one toast is ever visible; when the current toast is dismissed
///   (timer, gesture, or API) the next pending toast is shown automatically.
/// - ``dismissAll()`` clears both the visible toast and the queue.
@MainActor
public final class ToastCenter: ObservableObject {

    /// The app-wide default center used by ``SwiftUICore/View/toastKit(center:)``
    /// when no center is passed explicitly.
    public static let shared = ToastCenter()

    /// The toast currently on screen, or `nil` when none is visible.
    @Published public private(set) var currentToast: Toast?

    /// Toasts waiting to be shown, in FIFO order.
    @Published public private(set) var pending: [Toast] = []

    private let scheduler: ToastScheduling
    private var dismissTask: ToastScheduledTask?

    /// Creates a toast center.
    ///
    /// - Parameter scheduler: The scheduler used for auto-dismiss timers.
    ///   Pass `nil` (the default) to use ``TaskToastScheduler``; inject a
    ///   manual scheduler in tests to control time deterministically.
    public init(scheduler: ToastScheduling? = nil) {
        self.scheduler = scheduler ?? TaskToastScheduler()
    }

    /// Presents a toast.
    ///
    /// If no toast is currently visible the toast is shown immediately;
    /// otherwise it is appended to the FIFO ``pending`` queue and shown when
    /// its turn comes.
    ///
    /// - Parameter toast: The toast to present.
    public func present(_ toast: Toast) {
        if currentToast == nil {
            show(toast)
        } else {
            pending.append(toast)
        }
    }

    /// Dismisses the toast currently on screen, if any, and immediately shows
    /// the next pending toast.
    ///
    /// Cancels the auto-dismiss timer of the outgoing toast. Does nothing when
    /// no toast is visible.
    public func dismissCurrent() {
        dismissTask?.cancel()
        dismissTask = nil
        guard currentToast != nil else { return }
        currentToast = nil
        if !pending.isEmpty {
            show(pending.removeFirst())
        }
    }

    /// Dismisses the visible toast and discards every pending toast.
    public func dismissAll() {
        dismissTask?.cancel()
        dismissTask = nil
        pending.removeAll()
        currentToast = nil
    }

    // MARK: - Private

    private func show(_ toast: Toast) {
        currentToast = toast
        ToastAccessibility.announce(toast)
        switch toast.duration {
        case .seconds(let interval):
            let id = toast.id
            dismissTask = scheduler.schedule(after: interval) { [weak self] in
                guard let self, self.currentToast?.id == id else { return }
                self.dismissCurrent()
            }
        case .infinite:
            dismissTask = nil
        }
    }
}
