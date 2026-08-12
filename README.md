# ToastKit

[![CI](https://github.com/giaBaoJS/ToastKit/actions/workflows/ci.yml/badge.svg)](https://github.com/giaBaoJS/ToastKit/actions/workflows/ci.yml)
[![Documentation](https://img.shields.io/badge/Documentation-DocC-blue.svg)](https://giabaojs.github.io/ToastKit/documentation/toastkit/)
![Swift 5.9+](https://img.shields.io/badge/Swift-5.9%2B-orange.svg)
![Platforms](https://img.shields.io/badge/Platforms-iOS%2016%2B%20%7C%20macOS%2013%2B-blue.svg)
![SPM](https://img.shields.io/badge/SPM-compatible-brightgreen.svg)
![License: MIT](https://img.shields.io/badge/License-MIT-lightgrey.svg)

<p align="center"><img src="docs/assets/demo.gif" width="320" alt="ToastKit demo — semantic styles, queueing, top/bottom positions and swipe to dismiss" /></p>

A polished, dependency-free SwiftUI toast / snackbar library.

- **Queued presentation** — FIFO queue, one toast at a time, automatic advance.
- **Semantic styles** — `.info`, `.success`, `.warning`, `.error`, plus fully custom `ToastStyle`s.
- **Auto-dismiss** — per-toast durations (`.seconds(_:)` or `.infinite`) with a cancellable timer.
- **Gestures** — swipe toward the edge to dismiss, optional tap actions.
- **Springy animations** — move + fade insertion/removal, position-aware (`.top` / `.bottom`).
- **Accessibility built in** — VoiceOver announcements, Dynamic Type–friendly layout, Reduce Motion honored (crossfade instead of spring move).
- **Testable by design** — inject a scheduler to control time; inject `ToastCenter` instances anywhere.
- **Concurrency-safe** — `@MainActor` presentation model, `Sendable` values, warning-free build.

## Installation

### Xcode

**File ▸ Add Package Dependencies…** and enter:

```
https://github.com/giaBaoJS/ToastKit
```

### Package.swift

```swift
dependencies: [
    .package(url: "https://github.com/giaBaoJS/ToastKit", from: "0.1.0")
],
targets: [
    .target(name: "MyApp", dependencies: ["ToastKit"])
]
```

## Quick start

Attach the overlay once at the root of your hierarchy, then present from
anywhere on the main actor:

```swift
import SwiftUI
import ToastKit

@main struct MyApp: App {
    var body: some Scene {
        WindowGroup {
            RootView()
                .toastKit() // uses ToastCenter.shared
        }
    }
}
```

```swift
ToastCenter.shared.present(.success("Saved"))
ToastCenter.shared.present(.error("Upload failed", title: "Network"))

ToastCenter.shared.present(
    Toast(
        message: "New version available",
        title: "Update",
        style: .info,
        duration: .infinite,
        position: .top,
        onTap: { openAppStore() }
    )
)
```

## API overview

| Type | Role |
| --- | --- |
| `Toast` | Value type describing one toast: `message`, `title`, `style`, `icon` override, `duration`, `position`, `onTap`. |
| `Toast.Style` | `.info` / `.success` / `.warning` / `.error` / `.custom(ToastStyle)`. |
| `Toast.Duration` | `.seconds(Double)` or `.infinite`; defaults to 3 seconds. |
| `Toast.Position` | `.top` or `.bottom`; controls anchor, transition edge, and swipe direction. |
| `ToastCenter` | `@MainActor ObservableObject` — FIFO queue: `present(_:)`, `dismissCurrent()`, `dismissAll()`, `currentToast`, `pending`. |
| `View.toastKit(center:)` | Installs the rendering overlay; defaults to `ToastCenter.shared`. |
| `ToastStyle` / `ToastShadow` | Visual theme: background, foreground, icon, corner radius, shadow. |
| `ToastScheduling` / `TaskToastScheduler` | Auto-dismiss timer abstraction; inject a fake in tests. |
| `ToastView` | The rendered toast, public for custom containers and previews. |

## Customization & theming

The four semantic styles come with sensible light/dark-friendly defaults. For
branded toasts, build a `ToastStyle`:

```swift
let brand = ToastStyle(
    background: Color("BrandPurple"), // asset colors adapt to dark mode
    foreground: .white,
    icon: "sparkles",
    cornerRadius: 20,
    shadow: ToastShadow(color: .black.opacity(0.35), radius: 14, y: 6)
)

ToastCenter.shared.present(Toast(message: "Welcome back!", style: .custom(brand)))
```

Per-toast icon overrides keep the semantic colors but swap the symbol:

```swift
Toast(message: "Added to favorites", style: .success, icon: "star.fill")
```

See the [hosted DocC documentation](https://giabaojs.github.io/ToastKit/documentation/toastkit/)
(source: `Sources/ToastKit/ToastKit.docc`) for the full *Getting Started* and
*Theming* articles.

## Accessibility

- **VoiceOver** — each presented toast posts an announcement (title + message)
  on iOS; a graceful no-op on macOS.
- **Dynamic Type** — text uses scalable fonts with no fixed heights, so toasts
  grow with the user's type size.
- **Reduce Motion** — when enabled, the spring move transition becomes a plain
  crossfade.
- **Rotor actions** — a "Dismiss" accessibility action is exposed on every
  toast; tappable toasts get the button trait.

## Demo app

An interactive demo covering styles, positions, queueing, custom themes, icon
overrides, tap actions, and sticky toasts lives in `Examples/ToastKitDemo`.

```sh
brew install xcodegen          # if needed
cd Examples/ToastKitDemo
xcodegen generate              # regenerates ToastKitDemo.xcodeproj
open ToastKitDemo.xcodeproj    # run the ToastKitDemo scheme on an iOS simulator
```

## Development

```sh
swift build          # library
swift test           # unit tests
```

## License

ToastKit is available under the MIT license. See [LICENSE](LICENSE).
