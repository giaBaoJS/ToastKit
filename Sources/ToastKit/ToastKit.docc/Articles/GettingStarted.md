# Getting Started

Install ToastKit, attach the overlay once, and present your first toast.

## Overview

ToastKit has three moving parts:

1. ``Toast`` — a value describing what to show.
2. ``ToastCenter`` — an observable queue that decides *when* it shows.
3. The ``SwiftUICore/View/toastKit(center:)`` modifier — the overlay that
   renders the current toast above your UI.

## Install

Add the package in Xcode (**File ▸ Add Package Dependencies…**) or in your
`Package.swift`:

```swift
dependencies: [
    .package(url: "https://github.com/giaBaoJS/ToastKit", from: "0.1.0")
]
```

## Attach the overlay

Apply `.toastKit()` once, at the root of the hierarchy — typically the content
of your `WindowGroup` — so toasts render above everything, inside the safe area:

```swift
import SwiftUI
import ToastKit

@main struct MyApp: App {
    var body: some Scene {
        WindowGroup {
            RootView()
                .toastKit()
        }
    }
}
```

## Present toasts

Use the semantic factories for the common cases:

```swift
ToastCenter.shared.present(.success("Saved"))
ToastCenter.shared.present(.warning("Storage almost full", title: "Heads up"))
ToastCenter.shared.present(.error("Upload failed", duration: .seconds(5)))
```

Or build a fully configured ``Toast``:

```swift
ToastCenter.shared.present(
    Toast(
        message: "New version available",
        title: "Update",
        style: .info,
        duration: .infinite,       // stays until dismissed
        position: .top,            // slides in from the top
        onTap: { openAppStore() }  // tap action
    )
)
```

Presenting while a toast is on screen enqueues the new one; the queue drains
FIFO, one toast at a time. Dismiss programmatically with
``ToastCenter/dismissCurrent()`` or ``ToastCenter/dismissAll()`` — users can
also swipe a toast toward its edge (up for `.top`, down for `.bottom`).

## Inject a center

The shared singleton is a convenience, not a requirement. Create centers for
previews, tests, or separate windows:

```swift
let center = ToastCenter()
ContentView().toastKit(center: center)
center.present(.info("Scoped to this hierarchy"))
```
