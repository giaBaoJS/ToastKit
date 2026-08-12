import SwiftUI
import ToastKit

@main
struct ToastKitDemoApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
                .toastKit() // install the ToastKit overlay once, at the root
        }
    }
}
