//
//  LongTimerView.swift
//  CarpeHoram
//
//  Created by Sabrina Corrado on 20/12/2026.
//

import SwiftUI

struct LongTimerView: View {
    
    @StateObject var viewModel = ViewModel()
    @State private var tapped = false
    
    var body: some View {
        
       ZStack {
           
           Color.lapis.edgesIgnoringSafeArea(.all)
           VStack {
               Spacer()
               Image("LongRestIllustration")
                   .resizable()
                   .scaledToFit()
                   .frame(width: 300, height: 176)
                   .accessibilityLabel("Medieval illustration of a winged creature")
               Text(viewModel.secondsToMinutesAndSeconds(viewModel.longBreakTimeRemaining))
                   .font(.custom("Palatino", size: 100))
                   .foregroundColor(.lightVellum)
               
               Spacer()
               
               HStack(alignment: .center, spacing: 30) {
                   
                   Group {
                       if viewModel.longBreakTimerMode == .running || viewModel.longBreakTimerMode == .paused {
                           Button(action: {
                               viewModel.resetTimers()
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
                       if viewModel.longBreakTimerMode == .running || viewModel.longBreakTimerMode == .paused {
                           viewModel.pauseTimers()
                           tapped.toggle()
                       } else {
                           viewModel.startLongBreakTimer()
                           tapped.toggle()
                       }
                   }) {
                       ZStack {
                           Circle().frame(width: 90, height: 90)
                               .foregroundColor(.darkVellum)
                               .overlay(
                                   Image(systemName: viewModel.longBreakTimerMode == .running ? "pause.fill" : "play.fill")
                                       .foregroundColor(.ink)
                                       .font(.system(size: 34))
                                       .bold()

                               )
                       }
                   }
                   .padding()
                   .accessibilityIdentifier("timer.playPause.longRest")
                   
                   Group {
                       if viewModel.longBreakTimerMode == .running || viewModel.longBreakTimerMode == .paused {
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
               
           }.padding(.bottom, 10)
       }
    }
}

#Preview {
    LongTimerView()
}
