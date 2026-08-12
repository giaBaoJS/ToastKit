import Foundation

/// A handle to a scheduled auto-dismiss callback that can be cancelled.
public protocol ToastScheduledTask {
    /// Cancels the scheduled callback. Calling this after the callback has
    /// fired, or more than once, is a no-op.
    func cancel()
}

/// Schedules the auto-dismiss callback for a presented toast.
///
/// ``ToastCenter`` uses a scheduler instead of talking to the wall clock
/// directly so that time can be controlled in tests. The default
/// implementation, ``TaskToastScheduler``, sleeps on a `Task`. In unit tests,
/// inject a manual scheduler and fire the stored action synchronously:
///
/// ```swift
/// @MainActor final class ManualScheduler: ToastScheduling {
///     var actions: [() -> Void] = []
///     func schedule(after interval: TimeInterval,
///                   _ action: @escaping @MainActor @Sendable () -> Void) -> ToastScheduledTask {
///         actions.append(action)
///         return NoOpTask()
///     }
/// }
/// ```
@MainActor
public protocol ToastScheduling {
    /// Schedules `action` to run on the main actor after `interval` seconds.
    /// - Returns: A task handle that cancels the callback when its
    ///   ``ToastScheduledTask/cancel()`` is invoked.
    @discardableResult
    func schedule(
        after interval: TimeInterval,
        _ action: @escaping @MainActor @Sendable () -> Void
    ) -> ToastScheduledTask
}

/// The default scheduler used by ``ToastCenter``, backed by structured
/// concurrency (`Task.sleep`).
@MainActor
public final class TaskToastScheduler: ToastScheduling {

    /// Creates a task-based scheduler.
    public init() {}

    public func schedule(
        after interval: TimeInterval,
        _ action: @escaping @MainActor @Sendable () -> Void
    ) -> ToastScheduledTask {
        let task = Task { @MainActor in
            do {
                try await Task.sleep(nanoseconds: UInt64(max(0, interval) * 1_000_000_000))
            } catch {
                return // cancelled
            }
            action()
        }
        return TaskHandle(task: task)
    }

    private struct TaskHandle: ToastScheduledTask {
        let task: Task<Void, Never>
        func cancel() { task.cancel() }
    }
}
