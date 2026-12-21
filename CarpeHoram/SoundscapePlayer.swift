import AVFAudio
import Combine
import SwiftUI
import UIKit

struct SoundscapeTrack: Identifiable, Hashable {
    let id: String
    let title: String
    let symbol: String
    let assetName: String

    static let all: [SoundscapeTrack] = [
        SoundscapeTrack(id: "medieval", title: "Medieval Music", symbol: "music.note", assetName: "MedievalMusic"),
        SoundscapeTrack(id: "fantasy", title: "Fantasy Ambient", symbol: "sparkles", assetName: "FantasyAmbient"),
        SoundscapeTrack(id: "water", title: "Floodwater Ambience", symbol: "water.waves", assetName: "FloodWater")
    ]
}

@MainActor
final class SoundscapePlayer: ObservableObject {
    @Published private(set) var selectedTrackID: String?
    @Published private(set) var currentTrackID: String?
    @Published private(set) var isPlaying = false
    @Published private(set) var playbackError: String?

    private var player: AVAudioPlayer?
    private var alertPlayer: AVAudioPlayer?

    var selectedTrack: SoundscapeTrack? {
        SoundscapeTrack.all.first { $0.id == selectedTrackID }
    }

    var currentTrack: SoundscapeTrack? {
        SoundscapeTrack.all.first { $0.id == currentTrackID }
    }

    func selectTrack(_ trackID: String?) {
        player?.stop()
        player = nil
        currentTrackID = nil
        isPlaying = false
        selectedTrackID = trackID
        playbackError = nil
    }

    func startSelectedSound() {
        guard let track = selectedTrack else {
            return
        }

        alertPlayer?.stop()
        alertPlayer = nil

        if currentTrackID == track.id, let player {
            isPlaying = player.play()
            return
        }

        guard let asset = NSDataAsset(name: track.assetName) else {
            playbackError = "Audio not found: \(track.title)"
            return
        }

        do {
            try AVAudioSession.sharedInstance().setCategory(.playback, options: [.mixWithOthers])
            let newPlayer = try AVAudioPlayer(data: asset.data)
            newPlayer.numberOfLoops = -1
            newPlayer.prepareToPlay()
            player?.stop()
            player = newPlayer
            currentTrackID = track.id
            isPlaying = newPlayer.play()
            playbackError = isPlaying ? nil : "Unable to play audio."
        } catch {
            playbackError = "Unable to load \(track.title)."
            isPlaying = false
        }
    }

    func playFocusCompletionAlert() {
        player?.stop()
        player = nil
        currentTrackID = nil
        isPlaying = false
        playbackError = nil

        guard let asset = NSDataAsset(name: "FocusComplete") else {
            playbackError = "Focus completion audio not found."
            return
        }

        do {
            try AVAudioSession.sharedInstance().setCategory(.playback, options: [.mixWithOthers])
            let newPlayer = try AVAudioPlayer(data: asset.data)
            newPlayer.numberOfLoops = 0
            newPlayer.prepareToPlay()
            alertPlayer?.stop()
            alertPlayer = newPlayer
            if !newPlayer.play() {
                playbackError = "Unable to play focus completion audio."
            }
        } catch {
            playbackError = "Unable to load focus completion audio."
        }
    }

    func pauseSelectedSound() {
        player?.pause()
        isPlaying = false
    }

    func stopPlayback() {
        player?.stop()
        alertPlayer?.stop()
        alertPlayer = nil
        player = nil
        currentTrackID = nil
        isPlaying = false
        playbackError = nil
    }

    func stop() {
        stopPlayback()
        selectedTrackID = nil
    }
}

struct SoundscapeMenu: View {
    @ObservedObject var player: SoundscapePlayer

    private var selection: Binding<String> {
        Binding(
            get: { player.selectedTrackID ?? "none" },
            set: { trackID in
                player.selectTrack(trackID == "none" ? nil : trackID)
            }
        )
    }

    var body: some View {
        Menu {
            Picker("Sound", selection: selection) {
                Label("None", systemImage: "speaker.slash.fill")
                    .tag("none")
                    .accessibilityIdentifier("soundscape.none")

                ForEach(SoundscapeTrack.all) { track in
                    Label(track.title, systemImage: track.symbol)
                        .tag(track.id)
                        .accessibilityIdentifier("soundscape.\(track.id)")
                }
            }
        } label: {
            HStack(spacing: 12) {
                Label("Sound", systemImage: "speaker.wave.2.fill")
                Image(systemName: "chevron.up.chevron.down")
                    .font(.system(size: 14, weight: .semibold))
            }
            .font(.system(size: 19, weight: .semibold))
            .foregroundStyle(Color.ink)
            .padding(.horizontal, 24)
            .padding(.vertical, 16)
            .frame(minHeight: 60)
            .glassEffect(
                .regular.interactive(),
                in: RoundedRectangle(cornerRadius: 16, style: .continuous)
            )
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("soundscape.menu")
        .accessibilityValue(player.isPlaying ? "Playing" : "Stopped")
    }
}
