import SwiftUI
import SwiftData

enum AppTab: String, CaseIterable, Identifiable {
    case pomodoro = "POMODORO"
    case rest = "REST"
    case stats = "STATS"

    var id: Self { self }
}

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @StateObject private var viewModel = ViewModel()
    @StateObject private var soundscapePlayer = SoundscapePlayer()

    var body: some View {
        StartView(viewModel: viewModel, soundscapePlayer: soundscapePlayer)
            .onChange(of: viewModel.completedSessionCount) { _, _ in
                do {
                    try FocusSessionStore.saveLastCompletedSession(
                        from: viewModel,
                        in: modelContext
                    )
                } catch {
                    print("Failed to save completed session: \(error)")
                }
            }
    }
}

#Preview {
    ContentView()
}
