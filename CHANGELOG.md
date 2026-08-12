# Changelog

All notable changes to this project are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [0.1.0] - 2026-08-12

### Added

- `Toast` value type with `message`, optional `title`, semantic `style`
  (`.info` / `.success` / `.warning` / `.error` / `.custom(ToastStyle)`),
  SF Symbol icon override, `duration` (`.seconds(_:)` / `.infinite`),
  `position` (`.top` / `.bottom`), and `onTap` action.
- Semantic factory helpers: `.info(_:)`, `.success(_:)`, `.warning(_:)`,
  `.error(_:)`.
- `ToastCenter`: `@MainActor` observable FIFO queue showing one toast at a
  time, with auto-dismiss timers, `present(_:)`, `dismissCurrent()`,
  `dismissAll()`, a shared default instance, and injectable instances.
- `ToastScheduling` timer abstraction (default `TaskToastScheduler`) for
  deterministic unit testing.
- `.toastKit(center:)` view modifier rendering the overlay with spring
  move + fade transitions, safe-area awareness, and position-aware layout.
- Swipe-to-dismiss gesture (up for top toasts, down for bottom toasts) with
  rubber-banding, plus tap action support.
- `ToastStyle` / `ToastShadow` theming with light/dark-friendly semantic
  presets.
- Accessibility: VoiceOver announcements on iOS, combined accessibility
  element with a "Dismiss" action, Dynamic Type–friendly layout, and Reduce
  Motion support (crossfade instead of spring move).
- DocC catalog with *Getting Started* and *Theming* articles.
- SwiftUI demo app (`Examples/ToastKitDemo`, XcodeGen-based).
- CI workflow: `swift build`, `swift test`, and demo app simulator build on
  macOS.

[0.1.0]: https://github.com/giaBaoJS/ToastKit/releases/tag/0.1.0
