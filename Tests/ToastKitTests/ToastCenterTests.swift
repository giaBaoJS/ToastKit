import XCTest
@testable import ToastKit

/// A deterministic scheduler test double: it records scheduled auto-dismiss
/// actions and lets tests fire them synchronously, so no test ever sleeps.
@MainActor
final class ManualScheduler: ToastScheduling {

    final class Token: ToastScheduledTask {
        private(set) var isCancelled = false
        func cancel() { isCancelled = true }
    }

    struct Entry {
        let interval: TimeInterval
        let action: @MainActor @Sendable () -> Void
        let token: Token
    }

    private(set) var entries: [Entry] = []

    var scheduledCount: Int { entries.count }
    var lastInterval: TimeInterval? { entries.last?.interval }

    @discardableResult
    func schedule(
        after interval: TimeInterval,
        _ action: @escaping @MainActor @Sendable () -> Void
    ) -> ToastScheduledTask {
        let token = Token()
        entries.append(Entry(interval: interval, action: action, token: token))
        return token
    }

    /// Fires the most recently scheduled action if it has not been cancelled.
    func fireLast() {
        guard let entry = entries.last, !entry.token.isCancelled else { return }
        entry.action()
    }
}

final class ToastCenterTests: XCTestCase {

    // MARK: - Presentation & queueing

    @MainActor
    func testPresentShowsToastImmediatelyWhenIdle() {
        let center = ToastCenter(scheduler: ManualScheduler())
        let toast = Toast(message: "Hello")

        center.present(toast)

        XCTAssertEqual(center.currentToast, toast)
        XCTAssertTrue(center.pending.isEmpty)
    }

    @MainActor
    func testOnlyOneToastVisibleAtATime() {
        let center = ToastCenter(scheduler: ManualScheduler())
        let first = Toast(message: "First")
        let second = Toast(message: "Second")

        center.present(first)
        center.present(second)

        XCTAssertEqual(center.currentToast, first)
        XCTAssertEqual(center.pending, [second])
    }

    @MainActor
    func testQueuePreservesFIFOOrder() {
        let center = ToastCenter(scheduler: ManualScheduler())
        let toasts = (0..<4).map { Toast(message: "Toast \($0)") }

        toasts.forEach { center.present($0) }

        XCTAssertEqual(center.currentToast, toasts[0])
        XCTAssertEqual(center.pending, Array(toasts[1...]))

        center.dismissCurrent()
        XCTAssertEqual(center.currentToast, toasts[1])
        center.dismissCurrent()
        XCTAssertEqual(center.currentToast, toasts[2])
        center.dismissCurrent()
        XCTAssertEqual(center.currentToast, toasts[3])
        center.dismissCurrent()
        XCTAssertNil(center.currentToast)
    }

    // MARK: - Dismissal

    @MainActor
    func testDismissCurrentAdvancesToNextPendingToast() {
        let center = ToastCenter(scheduler: ManualScheduler())
        let first = Toast(message: "First")
        let second = Toast(message: "Second")
        center.present(first)
        center.present(second)

        center.dismissCurrent()

        XCTAssertEqual(center.currentToast, second)
        XCTAssertTrue(center.pending.isEmpty)
    }

    @MainActor
    func testDismissCurrentWithEmptyQueueClearsCurrent() {
        let center = ToastCenter(scheduler: ManualScheduler())
        center.present(Toast(message: "Only"))

        center.dismissCurrent()

        XCTAssertNil(center.currentToast)
        XCTAssertTrue(center.pending.isEmpty)
    }

    @MainActor
    func testDismissCurrentWhenNothingVisibleIsANoOp() {
        let center = ToastCenter(scheduler: ManualScheduler())
        center.dismissCurrent()
        XCTAssertNil(center.currentToast)
    }

    @MainActor
    func testDismissAllClearsCurrentAndPending() {
        let center = ToastCenter(scheduler: ManualScheduler())
        (0..<3).forEach { center.present(Toast(message: "Toast \($0)")) }

        center.dismissAll()

        XCTAssertNil(center.currentToast)
        XCTAssertTrue(center.pending.isEmpty)
    }

    // MARK: - Timer behavior

    @MainActor
    func testAutoDismissSchedulesTimerWithToastDuration() {
        let scheduler = ManualScheduler()
        let center = ToastCenter(scheduler: scheduler)

        center.present(Toast(message: "Timed", duration: .seconds(2.5)))

        XCTAssertEqual(scheduler.scheduledCount, 1)
        XCTAssertEqual(scheduler.lastInterval, 2.5)
    }

    @MainActor
    func testTimerFiringDismissesToastAndShowsNext() {
        let scheduler = ManualScheduler()
        let center = ToastCenter(scheduler: scheduler)
        let first = Toast(message: "First", duration: .seconds(1))
        let second = Toast(message: "Second", duration: .seconds(1))
        center.present(first)
        center.present(second)

        scheduler.fireLast() // first toast's timer elapses

        XCTAssertEqual(center.currentToast, second)
        XCTAssertEqual(scheduler.scheduledCount, 2, "the next toast schedules its own timer")
    }

    @MainActor
    func testInfiniteDurationSchedulesNoTimer() {
        let scheduler = ManualScheduler()
        let center = ToastCenter(scheduler: scheduler)

        center.present(Toast(message: "Sticky", duration: .infinite))

        XCTAssertEqual(scheduler.scheduledCount, 0)
        XCTAssertEqual(center.currentToast?.message, "Sticky")
    }

    @MainActor
    func testManualDismissCancelsPendingTimer() {
        let scheduler = ManualScheduler()
        let center = ToastCenter(scheduler: scheduler)
        center.present(Toast(message: "First", duration: .seconds(5)))
        center.present(Toast(message: "Second", duration: .infinite))

        center.dismissCurrent() // user dismissed before the timer fired
        XCTAssertEqual(center.currentToast?.message, "Second")

        // The stale timer must not dismiss the second toast.
        scheduler.entries.first?.action()
        XCTAssertEqual(center.currentToast?.message, "Second")
        XCTAssertTrue(scheduler.entries.first?.token.isCancelled ?? false)
    }

    @MainActor
    func testStaleTimerForPreviousToastDoesNotDismissReplacement() {
        let scheduler = ManualScheduler()
        let center = ToastCenter(scheduler: scheduler)
        center.present(Toast(message: "First", duration: .seconds(1)))
        center.dismissAll()
        center.present(Toast(message: "Second", duration: .infinite))

        // Even if the first timer's action somehow ran, it guards on toast id.
        scheduler.entries.first?.action()

        XCTAssertEqual(center.currentToast?.message, "Second")
    }

    // MARK: - Shared instance

    @MainActor
    func testSharedInstanceIsStable() {
        XCTAssertTrue(ToastCenter.shared === ToastCenter.shared)
    }
}
