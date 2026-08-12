import XCTest
@testable import ToastKit

final class ToastTests: XCTestCase {

    // MARK: - Defaults

    @MainActor
    func testToastDefaults() {
        let toast = Toast(message: "Hello")

        XCTAssertEqual(toast.message, "Hello")
        XCTAssertNil(toast.title)
        XCTAssertEqual(toast.style, .info)
        XCTAssertNil(toast.icon)
        XCTAssertEqual(toast.duration, .seconds(3))
        XCTAssertEqual(toast.position, .bottom)
        XCTAssertNil(toast.onTap)
    }

    @MainActor
    func testDefaultDurationIsThreeSeconds() {
        XCTAssertEqual(Toast.Duration.default, .seconds(3))
    }

    @MainActor
    func testEachToastGetsAUniqueIdentity() {
        XCTAssertNotEqual(Toast(message: "A").id, Toast(message: "A").id)
    }

    // MARK: - Style resolution

    @MainActor
    func testSemanticStylesResolveToPresets() {
        XCTAssertEqual(Toast.Style.info.resolved, .info)
        XCTAssertEqual(Toast.Style.success.resolved, .success)
        XCTAssertEqual(Toast.Style.warning.resolved, .warning)
        XCTAssertEqual(Toast.Style.error.resolved, .error)
    }

    @MainActor
    func testCustomStyleResolvesToItself() {
        let custom = ToastStyle(
            background: .purple,
            foreground: .white,
            icon: "sparkles",
            cornerRadius: 20,
            shadow: .none
        )
        XCTAssertEqual(Toast.Style.custom(custom).resolved, custom)
    }

    @MainActor
    func testStylePresetDefaults() {
        XCTAssertEqual(ToastStyle.info.icon, "info.circle.fill")
        XCTAssertEqual(ToastStyle.success.icon, "checkmark.circle.fill")
        XCTAssertEqual(ToastStyle.warning.icon, "exclamationmark.triangle.fill")
        XCTAssertEqual(ToastStyle.error.icon, "xmark.octagon.fill")

        for preset in [ToastStyle.info, .success, .warning, .error] {
            XCTAssertEqual(preset.cornerRadius, 12)
            XCTAssertEqual(preset.shadow, .default)
            XCTAssertEqual(preset.foreground, .white)
        }
    }

    @MainActor
    func testIconOverrideWinsOverStyleIcon() {
        let styled = Toast(message: "Hi", style: .success)
        XCTAssertEqual(styled.resolvedIcon, "checkmark.circle.fill")

        let overridden = Toast(message: "Hi", style: .success, icon: "star.fill")
        XCTAssertEqual(overridden.resolvedIcon, "star.fill")

        let bare = Toast(message: "Hi", style: .custom(ToastStyle(background: .black, foreground: .white)))
        XCTAssertNil(bare.resolvedIcon)
    }

    // MARK: - Ergonomic factories

    @MainActor
    func testSemanticFactoriesSetStyleAndMessage() {
        XCTAssertEqual(Toast.info("i").style, .info)
        XCTAssertEqual(Toast.success("s").style, .success)
        XCTAssertEqual(Toast.warning("w").style, .warning)
        XCTAssertEqual(Toast.error("e").style, .error)
        XCTAssertEqual(Toast.success("Saved").message, "Saved")
    }

    @MainActor
    func testSemanticFactoriesForwardArguments() {
        let toast = Toast.error(
            "Upload failed",
            title: "Network",
            duration: .infinite,
            position: .top
        )

        XCTAssertEqual(toast.title, "Network")
        XCTAssertEqual(toast.duration, .infinite)
        XCTAssertEqual(toast.position, .top)
    }

    @MainActor
    func testErgonomicPresentationFlow() {
        let center = ToastCenter(scheduler: ManualScheduler())
        center.present(.success("Saved"))

        XCTAssertEqual(center.currentToast?.message, "Saved")
        XCTAssertEqual(center.currentToast?.style, .success)
    }

    // MARK: - Tap handler

    @MainActor
    func testOnTapHandlerIsStored() {
        var tapped = false
        let toast = Toast(message: "Tap me", onTap: { tapped = true })

        toast.onTap?()

        XCTAssertTrue(tapped)
    }

    // MARK: - Equatable

    @MainActor
    func testEqualityIgnoresTapHandler() {
        var toast = Toast(message: "Same")
        let copy = toast
        toast.onTap = {}
        XCTAssertEqual(toast, copy, "equality is value-based and ignores the closure")
    }
}
