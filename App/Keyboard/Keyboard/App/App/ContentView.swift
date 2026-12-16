import SwiftUI

struct ContentView: View {
    @State private var lastUpload = "—"

    private let timer = Timer.publish(every: 300, on: .main, in: .common).autoconnect()

    var body: some View {
        VStack(spacing: 20) {
            Text("KeyboardLab").font(.title)
            Text("Last upload: \(lastUpload)").font(.footnote)
            Button("Upload now") {
                LogUploader.uploadIfChanged()
                lastUpload = ISO8601DateFormatter().string(from: Date())
            }
        }
        .padding()
        .onReceive(timer) { _ in
            LogUploader.uploadIfChanged()
            lastUpload = ISO8601DateFormatter().string(from: Date())
        }
    }
}
