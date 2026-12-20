//
//  SwiftUIView.swift
//  CarpeHoram
//
//  Created by Sabrina Corrado on 20/12/2026.
//

import Foundation
import Combine

class ViewModel: ObservableObject {

    @Published var focusDuration = 25
    @Published var shortRestDuration = 5
    @Published var longRestDuration = 15
    @Published var focusTimerMode: TimerMode = .start
    @Published var shortBreakTimerMode: TimerMode = .start
    @Published var longBreakTimerMode: TimerMode = .start
    @Published var workTimeRemaining = 25 * 60
    @Published var shortBreakTimeRemaining = 5 * 60
    @Published var longBreakTimeRemaining = 15 * 60

    var workTimer: Timer?
    var breakTimer: Timer?

    enum TimerMode {
        case start
        case running
        case paused
    }

    func startWorkTimer() {
        workTimer?.invalidate()
        workTimer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
            if self.workTimeRemaining > 0 {
                self.workTimeRemaining -= 1
            } else {
                self.workTimer?.invalidate()
                self.focusTimerMode = .paused
            }
        }
        focusTimerMode = .running
    }

    func startShortBreakTimer() {
        breakTimer?.invalidate()
        breakTimer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
            if self.shortBreakTimeRemaining > 0 {
                self.shortBreakTimeRemaining -= 1
            } else {
                self.breakTimer?.invalidate()
                self.shortBreakTimerMode = .paused
            }
        }
        shortBreakTimerMode = .running
    }

    func startLongBreakTimer() {
        breakTimer?.invalidate()
        breakTimer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
            if self.longBreakTimeRemaining > 0 {
                self.longBreakTimeRemaining -= 1
            } else {
                self.breakTimer?.invalidate()
                self.longBreakTimerMode = .paused
            }
        }
        longBreakTimerMode = .running
    }

    func pauseTimers() {
        workTimer?.invalidate()
        breakTimer?.invalidate()
        focusTimerMode = .paused
        shortBreakTimerMode = .paused
        longBreakTimerMode = .paused
    }

    func resetTimers() {
        workTimer?.invalidate()
        breakTimer?.invalidate()
        focusTimerMode = .start
        shortBreakTimerMode = .start
        longBreakTimerMode = .start
        workTimeRemaining = focusDuration * 60
        shortBreakTimeRemaining = shortRestDuration * 60
        longBreakTimeRemaining = longRestDuration * 60
    }

    func secondsToMinutesAndSeconds(_ seconds: Int) -> String {
        let minutes = seconds / 60
        let secs = seconds % 60
        return String(format: "%02d:%02d", minutes, secs)
    }

    func advanceOneMinuteForward() {
        let oneMinute = 60

        switch (focusTimerMode, shortBreakTimerMode, longBreakTimerMode) {
        case (.running, _, _): workTimeRemaining += oneMinute
        case (_, .running, _): shortBreakTimeRemaining += oneMinute
        case (_, _, .running): longBreakTimeRemaining += oneMinute
        default: resetTimers()
        }
    }
}
