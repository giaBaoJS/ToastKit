import Foundation
#if canImport(UIKit)
import UIKit
#endif

/// Posts VoiceOver announcements for presented toasts.
///
/// On iOS the toast's title and message are announced via
/// `UIAccessibility.post(notification: .announcement, ...)` so VoiceOver users
/// hear transient toasts they might otherwise miss. On macOS this is a
/// graceful no-op.
enum ToastAccessibility {

    /// Announces a toast's content to assistive technologies.
    @MainActor
    static func announce(_ toast: Toast) {
        let text = [toast.title, toast.message]
            .compactMap { $0 }
            .joined(separator: ". ")
        guard !text.isEmpty else { return }
        #if canImport(UIKit) && !os(watchOS)
        UIAccessibility.post(notification: .announcement, argument: text)
        #endif
    }
}
