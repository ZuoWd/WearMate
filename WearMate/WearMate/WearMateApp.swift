import SwiftUI
import FirebaseCore

@main
struct WearMateApp: App {
    @State private var atelier: Atelier

    init() {
        FirebaseApp.configure()
        _atelier = State(initialValue: Atelier())
    }

    var body: some Scene {
        WindowGroup {
            Threshold()
                .environment(atelier)
                .modifier(HueInjector())
        }
    }
}
