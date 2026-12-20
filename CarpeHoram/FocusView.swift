//
//  FocusView.swift
//  CarpeHoram
//
//  Created by Sabrina Corrado on 20/12/2026.
//

import SwiftUI

struct FocusView: View {
    
    @StateObject var viewModel = ViewModel()
    @State private var tapped = false
    
    var body: some View {
        
        ZStack {
            
            Color.lightVellum.edgesIgnoringSafeArea(.all)
            VStack {
                Spacer()
                Text(viewModel.secondsToMinutesAndSeconds(viewModel.workTimeRemaining))
                    .font(.custom("Palatino", size: 100))
                    .foregroundColor(.ink)
                
                Spacer()
                
                HStack(alignment: .center, spacing: 30) {
                    
                    if viewModel.focusTimerMode == .running || viewModel.focusTimerMode == .paused {
                        
                        Button(action: {
                            viewModel.resetTimers()
                        }) {
                            Image(systemName: "xmark")
                                .foregroundColor(.ink)
                                .font(.system(size: 30))
                                .bold()
                        }
                    }
                    
                    Button(action: {
                        if viewModel.focusTimerMode == .running || viewModel.focusTimerMode == .paused {
                            viewModel.pauseTimers()
                            tapped.toggle()
                        } else {
                            viewModel.startWorkTimer()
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
                    }.padding()
                    
                    HStack {
                        
                        if viewModel.focusTimerMode == .running || viewModel.focusTimerMode == .paused {
                            
                            Button(action: {
                                viewModel.advanceOneMinuteForward()
                            }) {
                                Image(systemName: "arrow.trianglehead.clockwise")
                                    .foregroundColor(.ink)
                                    .font(.system(size: 30))
                                    .bold()
                            }
                        }
                        
                    }.padding()
                }
                
            }.padding(.bottom, 10)
        }
    }
}

#Preview {
    FocusView()
}
