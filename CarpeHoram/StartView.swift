import SwiftUI

struct StartView: View {
    @ObservedObject var viewModel: ViewModel
    @ObservedObject var soundscapePlayer: SoundscapePlayer
    @State private var activePage: AppTab?

    var body: some View {
        ZStack {
            Color.lightVellum.ignoresSafeArea()

            VStack(spacing: 0) {
                Spacer()

                Text("Carpe Horam")
                    .font(.custom("Palatino", size: 44))
                    .bold()
                    .foregroundStyle(Color.ink)

                Spacer()
                
                //Aggiungi il disegno di una tromba in un bottone con disegno (fai la reference su Procreate). Quando si clicka si sente la tromba.
                    
                //Elimina la scritta così e aggiungi le lettere (sempre fatte da Procreate - no problem per copyright così)

                HStack(spacing: 28) {
                    ForEach(AppTab.allCases, id: \.self) { tab in
                        Button {
                            activePage = tab
                        } label: {
                            Text(tab.rawValue)
                                .font(.custom("Palatino-Bold", size: 20))
                                .tracking(2)
                                .foregroundStyle(Color.ink)
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .accessibilityIdentifier("start.open.\(tab.rawValue.lowercased())")
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(Color.lightVellum)
                .padding()
            }
        }
        .fullScreenCover(item: $activePage) { page in
            pageView(for: page)
                .overlay(alignment: .topTrailing) {
                    Button {
                        activePage = nil
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundStyle(Color.ink)
                            .frame(width: 44, height: 44)
                            .background(.ultraThinMaterial, in: Circle())
                    }
                    .accessibilityLabel("Close and return to Start")
                    .accessibilityIdentifier("page.close")
                    .padding(.top, 12)
                    .padding(.trailing, 16)
                }
        }
        .onChange(of: viewModel.currentPhase) { _, phase in
            activePage = phase == .focus ? .pomodoro : .rest
        }
    }

    @ViewBuilder
    private func pageView(for page: AppTab) -> some View {
        switch page {
        case .pomodoro:
            FocusView(viewModel: viewModel, soundscapePlayer: soundscapePlayer)
        case .rest:
            if viewModel.currentPhase == .longBreak {
                LongTimerView(viewModel: viewModel)
            } else {
                ShortRestView(viewModel: viewModel)
            }
        case .stats:
            StatsView()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
}

#Preview {
    StartView(viewModel: ViewModel(), soundscapePlayer: SoundscapePlayer())
}
