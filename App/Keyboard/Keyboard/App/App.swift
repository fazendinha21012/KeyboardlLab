import SwiftUI

@main
struct KeyboardLabApp: App {
    @Environment(\.scenePhase) private var phase

    var body: some Scene {
        WindowGroup { ContentView() }
            .onChange(of: phase) { newPhase in
                if newPhase == .background {
                    LogUploader.uploadIfChanged()
                }
            }
    }
}
