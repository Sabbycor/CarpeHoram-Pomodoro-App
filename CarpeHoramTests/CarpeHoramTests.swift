import Foundation
import SwiftData
import Testing
@testable import CarpeHoram

@MainActor
struct CarpeHoramTests {
    @Test
    func timerButtonsCanStartPauseResumeAndReset() {
        let viewModel = ViewModel()

        viewModel.startWorkTimer()
        #expect(viewModel.focusTimerMode == .running)

        viewModel.pauseTimers()
        #expect(viewModel.focusTimerMode == .paused)

        viewModel.startWorkTimer()
        #expect(viewModel.focusTimerMode == .running)

        viewModel.resetTimers()
        #expect(viewModel.focusTimerMode == .start)
        #expect(viewModel.workTimeRemaining == 25 * 60)
        #expect(viewModel.currentPhase == .focus)
    }

    @Test
    func completedFocusStartsShortRestAndRecordsUnifiedRestType() {
        let viewModel = ViewModel()

        viewModel.completeWorkSession()

        #expect(viewModel.currentPhase == .shortBreak)
        #expect(viewModel.shortBreakTimerMode == .running)
        #expect(viewModel.shortBreakTimeRemaining == 5 * 60)
        #expect(viewModel.lastCompletedSessionType == "focus")
        #expect(viewModel.lastCompletedSessionDuration == 25)

        viewModel.completeShortBreakSession()

        #expect(viewModel.currentPhase == .focus)
        #expect(viewModel.lastCompletedSessionType == "rest")
        #expect(viewModel.lastCompletedSessionDuration == 5)
    }

    @Test
    func thirdFocusStartsLongRestAndCountsItAsRest() {
        let viewModel = ViewModel()

        viewModel.completeWorkSession()
        #expect(viewModel.currentPhase == .shortBreak)
        viewModel.completeShortBreakSession()

        viewModel.completeWorkSession()
        #expect(viewModel.currentPhase == .shortBreak)
        viewModel.completeShortBreakSession()

        viewModel.completeWorkSession()

        #expect(viewModel.currentPhase == .longBreak)
        #expect(viewModel.longBreakTimerMode == .running)
        #expect(viewModel.longBreakTimeRemaining == 15 * 60)
        #expect(viewModel.lastCompletedSessionType == "focus")
        #expect(viewModel.completedSessionCount == 5)

        viewModel.completeLongBreakSession()

        #expect(viewModel.currentPhase == .focus)
        #expect(viewModel.lastCompletedSessionType == "rest")
        #expect(viewModel.lastCompletedSessionDuration == 15)
        #expect(viewModel.completedSessionCount == 6)
    }

    @Test
    func selectedMusicStartsOnlyWhenFocusPlayStarts() {
        let soundscapePlayer = SoundscapePlayer()

        soundscapePlayer.selectTrack("medieval")

        #expect(soundscapePlayer.selectedTrackID == "medieval")
        #expect(soundscapePlayer.currentTrackID == nil)
        #expect(!soundscapePlayer.isPlaying)

        soundscapePlayer.startSelectedSound()

        #expect(soundscapePlayer.currentTrackID == "medieval")
        #expect(soundscapePlayer.isPlaying)
        #expect(!SoundscapeTrack.all.contains { $0.id == "sword" })
    }

    @Test
    func stoppingPlaybackKeepsSelectedSoundForNextFocus() {
        let soundscapePlayer = SoundscapePlayer()
        soundscapePlayer.selectTrack("medieval")
        soundscapePlayer.startSelectedSound()

        soundscapePlayer.stopPlayback()

        #expect(soundscapePlayer.selectedTrackID == "medieval")
        #expect(soundscapePlayer.currentTrackID == nil)
        #expect(!soundscapePlayer.isPlaying)
    }

    @Test
    func completedFocusAndRestFlowPersistsCorrectRecords() throws {
        let schema = Schema([FocusSession.self])
        let configuration = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: [configuration])
        let context = ModelContext(container)
        let viewModel = ViewModel()

        viewModel.completeWorkSession()
        try FocusSessionStore.saveLastCompletedSession(from: viewModel, in: context)
        viewModel.completeShortBreakSession()
        try FocusSessionStore.saveLastCompletedSession(from: viewModel, in: context)

        viewModel.completeWorkSession()
        try FocusSessionStore.saveLastCompletedSession(from: viewModel, in: context)
        viewModel.completeShortBreakSession()
        try FocusSessionStore.saveLastCompletedSession(from: viewModel, in: context)

        viewModel.completeWorkSession()
        try FocusSessionStore.saveLastCompletedSession(from: viewModel, in: context)
        viewModel.completeLongBreakSession()
        try FocusSessionStore.saveLastCompletedSession(from: viewModel, in: context)

        let sessions = try context.fetch(FetchDescriptor<FocusSession>())
        let focusSessions = sessions.filter { $0.type == "focus" }
        let restSessions = sessions.filter { $0.type == "rest" }

        #expect(sessions.count == 6)
        #expect(focusSessions.count == 3)
        #expect(focusSessions.map(\.durationMinutes).sorted() == [25, 25, 25])
        #expect(restSessions.count == 3)
        #expect(restSessions.map(\.durationMinutes).sorted() == [5, 5, 15])
        #expect(sessions.allSatisfy { $0.date <= .now })
    }
}
