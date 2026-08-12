# Contributing to ToastKit

Thanks for your interest in improving ToastKit! Contributions of all kinds are
welcome — bug reports, feature ideas, documentation fixes, and pull requests.

## Getting set up

1. Fork and clone the repository.
2. Open the package (`Package.swift`) in Xcode 15+ / Swift 5.9+, or work from
   the command line:

   ```sh
   swift build
   swift test
   ```

3. For the demo app:

   ```sh
   brew install xcodegen   # if needed
   cd Examples/ToastKitDemo
   xcodegen generate
   open ToastKitDemo.xcodeproj
   ```

## Guidelines

- **Tests** — new behavior in `ToastCenter` or the model types should come with
  unit tests. Use the injectable `ToastScheduling` seam instead of sleeping in
  tests.
- **Warnings** — the package builds warning-free; please keep it that way,
  including under strict concurrency checking.
- **Docs** — public API needs `///` doc comments (DocC style, with examples
  where useful). User-facing changes should be reflected in the README and, if
  relevant, the DocC articles.
- **Style** — follow the existing code style; prefer small, focused types.
- **Commits** — use [Conventional Commits](https://www.conventionalcommits.org)
  (`feat:`, `fix:`, `docs:`, `test:`, `chore:`…).
- **Changelog** — add a line to `CHANGELOG.md` under *Unreleased* for anything
  user-visible.

## Pull requests

1. Create a feature branch from `main`.
2. Make your change, with tests and docs.
3. Ensure `swift build` and `swift test` pass locally (CI runs both plus the
   demo app build).
4. Open a PR describing the motivation and the approach.

## Reporting bugs

Please include the ToastKit version, platform (iOS/macOS + OS version), a
minimal reproduction (ideally a snippet using `ToastCenter` directly), and
what you expected versus what happened.
