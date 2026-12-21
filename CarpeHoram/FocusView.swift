//
//  FocusView.swift
//  CarpeHoram
//
//  Created by Sabrina Corrado on 20/12/2026.
//

import SwiftUI

struct FocusView: View {
    
    @StateObject var viewModel = ViewModel()
    @ObservedObject var soundscapePlayer: SoundscapePlayer
    @State private var tapped = false
    
    var body: some View {
        
        ZStack {
            
            Color("focusColor").edgesIgnoringSafeArea(.all)
            VStack {
                Spacer()

                VStack(spacing: 18) {
                    Image("FocusIllustration")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 240, height: 240)
                        .accessibilityLabel("Illustration of a ship sailing over a whale")

                    Text(viewModel.secondsToMinutesAndSeconds(viewModel.workTimeRemaining))
                        .font(.custom("Palatino", size: 100))
                        .foregroundColor(.ink)

                    SoundscapeMenu(player: soundscapePlayer)
                        .padding(.horizontal, 12)
                        .padding(.bottom, 8)
                }

                Spacer()

                HStack(alignment: .center, spacing: 30) {
                    
                    Group {
                        if viewModel.focusTimerMode == .running || viewModel.focusTimerMode == .paused {
                            Button(action: {
                                viewModel.resetTimers()
                                soundscapePlayer.stopPlayback()
                                Task {
                                    await PomodoroLiveActivityController.end()
                                }
                            }) {
                                Image(systemName: "xmark")
                                    .foregroundColor(.ink)
                                    .font(.system(size: 30))
                                    .bold()
                            }
                        } else {
                            Color.clear
                        }
                    }
                    .frame(width: 44, height: 44)
                    
                    Button(action: {
                        if viewModel.focusTimerMode == .running {
                            viewModel.pauseTimers()
                            soundscapePlayer.pauseSelectedSound()
                            Task {
                                await PomodoroLiveActivityController.startOrUpdate(
                                    remainingSeconds: viewModel.workTimeRemaining,
                                    isPaused: true
                                )
                            }
                            tapped.toggle()
                        } else if viewModel.focusTimerMode == .paused {
                            viewModel.startWorkTimer()
                            soundscapePlayer.startSelectedSound()
                            Task {
                                await PomodoroLiveActivityController.startOrUpdate(
                                    remainingSeconds: viewModel.workTimeRemaining,
                                    isPaused: false
                                )
                            }
                            tapped.toggle()
                        } else {
                            viewModel.startWorkTimer()
                            soundscapePlayer.startSelectedSound()
                            Task {
                                await PomodoroLiveActivityController.startOrUpdate(
                                    remainingSeconds: viewModel.workTimeRemaining,
                                    isPaused: false
                                )
                            }
                            tapped.toggle()
                        }
                    }) {
                        ZStack {
                            Circle().frame(width: 90, height: 90)
                                .foregroundColor(.darkVellum)
                                .overlay(
                                    Image(systemName: viewModel.focusTimerMode == .running ? "pause.fill" : "play.fill")
                                        .foregroundColor(.ink)
                                        .font(.system(size: 34))
                                        .bold()

                                )
                        }
                    }
                    .padding()
                    .accessibilityIdentifier("timer.playPause.focus")
                    
                    Group {
                        if viewModel.focusTimerMode == .running || viewModel.focusTimerMode == .paused {
                            Button(action: {
                                viewModel.advanceOneMinuteForward()
                            }) {
                                Image(systemName: "arrow.trianglehead.clockwise")
                                    .foregroundColor(.ink)
                                    .font(.system(size: 30))
                                    .bold()
                            }
                        } else {
                            Color.clear
                        }
                    }
                    .frame(width: 44, height: 44)
                }
                
            }
            .padding(.bottom, 10)
            .overlay(alignment: .topLeading) {
                Button {
                    Task {
                        await PomodoroLiveActivityController.startOrUpdate(
                            remainingSeconds: viewModel.workTimeRemaining,
                            isPaused: viewModel.focusTimerMode != .running
                        )
                    }
                } label: {
                    Image(systemName: "rectangle.on.rectangle")
                        .font(.system(size: 22, weight: .medium))
                        .foregroundStyle(Color.ink)
                        .padding(20)
                        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 14))
                }
                .accessibilityLabel("Show timer on Lock Screen")
                .accessibilityIdentifier("timer.liveActivity")
                .padding(.top, 15)
                .offset(x: -8)
            }
        }
        .onChange(of: viewModel.currentPhase) { previousPhase, newPhase in
            if previousPhase == .focus && newPhase != .focus {
                soundscapePlayer.playFocusCompletionAlert()
            }
        }
    }
}

#Preview {
    FocusView(soundscapePlayer: SoundscapePlayer())
}
