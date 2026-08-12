import SwiftUI
import ToastKit

struct ContentView: View {

    @State private var position: Toast.Position = .bottom
    @State private var tapCount = 0

    private var center: ToastCenter { .shared }

    var body: some View {
        NavigationStack {
            List {
                Section("Position") {
                    Picker("Position", selection: $position) {
                        Text("Top").tag(Toast.Position.top)
                        Text("Bottom").tag(Toast.Position.bottom)
                    }
                    .pickerStyle(.segmented)
                }

                Section("Semantic styles") {
                    Button("Info") {
                        center.present(.info("Syncing your library…", position: position))
                    }
                    Button("Success") {
                        center.present(.success("Profile saved", position: position))
                    }
                    Button("Warning") {
                        center.present(.warning("Storage almost full", title: "Heads up", position: position))
                    }
                    Button("Error") {
                        center.present(.error("Could not upload photo", title: "Network error", position: position))
                    }
                }

                Section("Queueing") {
                    Button("Enqueue 3 toasts") {
                        center.present(.info("First in, first out", title: "Toast 1 of 3", duration: .seconds(1.5), position: position))
                        center.present(.success("One at a time", title: "Toast 2 of 3", duration: .seconds(1.5), position: position))
                        center.present(.warning("Then the queue drains", title: "Toast 3 of 3", duration: .seconds(1.5), position: position))
                    }
                    Button("Dismiss current") { center.dismissCurrent() }
                    Button("Dismiss all", role: .destructive) { center.dismissAll() }
                }

                Section("Custom style") {
                    Button("Branded toast") {
                        let brand = ToastStyle(
                            background: Color(red: 0.16, green: 0.11, blue: 0.38),
                            foreground: Color(red: 0.98, green: 0.86, blue: 0.60),
                            icon: "sparkles",
                            cornerRadius: 20,
                            shadow: ToastShadow(color: .black.opacity(0.35), radius: 14, y: 6)
                        )
                        center.present(
                            Toast(
                                message: "Fully custom colors, icon, radius and shadow",
                                title: "ToastKit",
                                style: .custom(brand),
                                position: position
                            )
                        )
                    }
                    Button("Icon override") {
                        center.present(
                            Toast(
                                message: "Success style with a star icon",
                                style: .success,
                                icon: "star.fill",
                                position: position
                            )
                        )
                    }
                }

                Section("Interaction") {
                    Button("Tappable toast (count: \(tapCount))") {
                        center.present(
                            Toast(
                                message: "Tap me to bump the counter",
                                title: "Tap action",
                                style: .info,
                                duration: .seconds(5),
                                position: position,
                                onTap: { tapCount += 1 }
                            )
                        )
                    }
                    Button("Sticky toast (swipe to dismiss)") {
                        center.present(
                            Toast(
                                message: position == .top
                                    ? "This one never auto-dismisses — swipe it up"
                                    : "This one never auto-dismisses — swipe it down",
                                title: "Infinite duration",
                                style: .warning,
                                duration: .infinite,
                                position: position
                            )
                        )
                    }
                }
            }
            .navigationTitle("ToastKit Demo")
        }
    }
}

#Preview {
    ContentView()
        .toastKit()
}
