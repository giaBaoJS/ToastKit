# Theming

Customize toast colors, icons, corner radius, and shadows with `ToastStyle`.

## Overview

Every toast resolves to a concrete ``ToastStyle`` — the four semantic cases
(`.info`, `.success`, `.warning`, `.error`) map to the built-in presets, and
`.custom(_:)` lets you supply your own.

## Semantic presets

| Style | Background | Icon |
| --- | --- | --- |
| ``ToastStyle/info`` | blue | `info.circle.fill` |
| ``ToastStyle/success`` | green | `checkmark.circle.fill` |
| ``ToastStyle/warning`` | orange | `exclamationmark.triangle.fill` |
| ``ToastStyle/error`` | red | `xmark.octagon.fill` |

All presets use white foregrounds, a 12-point continuous corner radius and the
soft ``ToastShadow/default`` shadow, and read well in both light and dark mode.

## Custom styles

Build a ``ToastStyle`` and wrap it in ``Toast/Style-swift.enum/custom(_:)``:

```swift
let brand = ToastStyle(
    background: Color("BrandPurple"),   // asset colors adapt to dark mode
    foreground: .white,
    icon: "sparkles",
    cornerRadius: 20,
    shadow: ToastShadow(color: .black.opacity(0.35), radius: 14, y: 6)
)

ToastCenter.shared.present(
    Toast(message: "Welcome back!", style: .custom(brand))
)
```

Using asset-catalog colors (or dynamic `Color` values) for `background` and
`foreground` gives you automatic light/dark adaptation.

## Per-toast icon overrides

Keep a semantic style but swap its symbol via ``Toast/icon``:

```swift
Toast(message: "Added to favorites", style: .success, icon: "star.fill")
```

Set a custom style's `icon` to `nil` to render text-only toasts.

## Shadows

``ToastShadow`` describes the drop shadow. Use ``ToastShadow/none`` for flat
designs, or tune color, radius and offsets:

```swift
ToastStyle(
    background: .black,
    foreground: .white,
    shadow: .none
)
```
