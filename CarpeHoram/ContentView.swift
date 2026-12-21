//
//  ContentView.swift
//  CarpeHoram
//
//  Created by Sabrina Corrado on 20/12/2026.
//

import SwiftUI

enum AppTab: String, CaseIterable {
    case pomodoro = "POMODORO"
    case rest = "REST"
    case stats = "STATS"
}

struct ContentView: View {
    
    @StateObject private var viewModel = ViewModel()
    @State private var selectedTab: AppTab = .pomodoro

    var body: some View {
        ZStack {
            
            VStack(spacing: 0) {
                
                switch selectedTab {
                    
                case .pomodoro:
                    FocusView(viewModel: viewModel)
                case .rest:
                    ShortRestView(viewModel: viewModel)
                case .stats:
                    StatsView()
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                }

                // Barra di selezione - simile a ClickAlarmClock
                
                HStack(spacing: 28) {
                    ForEach(AppTab.allCases, id: \.self) { tab in
                        Text(tab.rawValue.uppercased())
                            .font(.custom("Palatino-Bold", size: 20))
                            .tracking(2)
                            .foregroundStyle(selectedTab == tab ? Color.cinnabar : Color.ink)
                            .contentShape(Rectangle())
                            .onTapGesture {
                                selectedTab = tab
                            }
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(Color.lightVellum)
                .padding()
                }
            }
        }
    }

    
#Preview {
    ContentView()
}
