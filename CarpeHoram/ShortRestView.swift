//
//  ShortRestView.swift
//  CarpeHoram
//
//  Created by Sabrina Corrado on 20/12/2026.
//


// debugga la pausa. C'è il problema dello stack non allineato e i bottoni a causa dell'altro HStack è disallineato.

// aggiungi frecce a dx e sx così puoi passare dal timer breve al lungo. O il componente ufficiale per switchare || vedi come si chiama T-T

import SwiftUI

struct ShortRestView: View {
    
    @StateObject var viewModel = ViewModel()
    @State private var tapped = false
    
    var body: some View {
        ZStack {
            
            Color.verdigris.edgesIgnoringSafeArea(.all)
            VStack {
                
                Spacer()
                
                Text(viewModel.secondsToMinutesAndSeconds(viewModel.shortBreakTimeRemaining))
                    .font(.custom("Palatino", size: 100))
                    .foregroundColor(.lightVellum)
                
                Spacer()
                
                HStack(alignment: .center, spacing: 30) {
                    
                    if viewModel.shortBreakTimerMode == .running || viewModel.shortBreakTimerMode == .paused {
                        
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
                        if viewModel.shortBreakTimerMode == .running || viewModel.shortBreakTimerMode == .paused {
                            viewModel.pauseTimers()
                            tapped.toggle()
                        } else {
                            viewModel.startShortBreakTimer()
                            tapped.toggle()
                        }
                        
                    }) {
                        ZStack {
                            Circle().frame(width: 90, height: 90)
                                .foregroundColor(.darkVellum)
                                .overlay(
                                    Image(systemName: viewModel.shortBreakTimerMode == .running ? "pause.fill" : "play.fill")
                                        .foregroundColor(.ink)
                                        .font(.system(size: 34))
                                        .bold()

                                )
                        }
                    }.padding()
                    
                    
                    // qui è il problema dell'allineamento del bottone secondo me!
                    HStack {
                        
                        if viewModel.shortBreakTimerMode == .running || viewModel.shortBreakTimerMode == .paused {
                            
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
    ShortRestView()
}
