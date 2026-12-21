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
    @Published var currentPhase: TimerPhase = .focus
    @Published var completedSessionCount = 0
    @Published var lastCompletedSessionType = ""
    @Published var lastCompletedSessionDuration = 0

    private var completedPomodoros = 0

    enum TimerPhase {
        case focus
        case shortBreak
        case longBreak
    }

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
                self.completeWorkSession()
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
                self.completeShortBreakSession()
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
                self.completeLongBreakSession()
            }
        }
        longBreakTimerMode = .running
    }

    func completeWorkSession() {
        workTimer?.invalidate()
        completedPomodoros += 1
        recordCompletedSession(type: "focus", duration: focusDuration)
        workTimeRemaining = focusDuration * 60

        if completedPomodoros == 3 {
            currentPhase = .longBreak
            startLongBreakTimer()
        } else {
            currentPhase = .shortBreak
            startShortBreakTimer()
        }

        focusTimerMode = .start
    }

    func completeShortBreakSession() {
        breakTimer?.invalidate()
        recordCompletedSession(type: "rest", duration: shortRestDuration)
        shortBreakTimerMode = .start
        shortBreakTimeRemaining = shortRestDuration * 60
        currentPhase = .focus
    }

    func completeLongBreakSession() {
        breakTimer?.invalidate()
        recordCompletedSession(type: "rest", duration: longRestDuration)
        longBreakTimerMode = .start
        longBreakTimeRemaining = longRestDuration * 60
        completedPomodoros = 0
        currentPhase = .focus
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
        currentPhase = .focus
        completedPomodoros = 0
        workTimeRemaining = focusDuration * 60
        shortBreakTimeRemaining = shortRestDuration * 60
        longBreakTimeRemaining = longRestDuration * 60
    }

    private func recordCompletedSession(type: String, duration: Int) {
        lastCompletedSessionType = type
        lastCompletedSessionDuration = duration
        completedSessionCount += 1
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
