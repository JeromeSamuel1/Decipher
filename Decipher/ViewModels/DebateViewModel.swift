import SwiftUI
import AudioToolbox
import Observation

@MainActor
@Observable
class DebateViewModel {
    var phase: AppPhase = .setup
    var config = DebateConfig(
        userAName: "Ray",
        userBName: "Jerome",
        topic: "What's better, cats or dogs?",
        userAStance: "Cats are better",
        userBStance: "Dogs are better"
    )
    var currentSpeaker = ""
    var timerSeconds = 20
    var currentRound = 1
    var currentTranscription = ""
    var fullTranscription = ""
    var isTranscribing = false
    var debugLog: [String] = []

    let totalRounds = 5
    let roundDuration = 20
    let chunkInterval = 3

    private let recorder = SpeechService()
    private let transcriber = TranscriptionService()
    private var timer: Timer?
    private var chunkTimer: Timer?

    func startDebate() {
        guard !config.userAName.isEmpty, !config.userBName.isEmpty else { return }
        currentSpeaker = "A"
        currentRound = 1
        timerSeconds = roundDuration
        currentTranscription = ""
        fullTranscription = ""
        debugLog = []
        debugLog.append("🎬 Mic test: \(config.topic)")
        phase = .debate

        Task {
            let permitted = await recorder.requestPermission()
            guard permitted else {
                debugLog.append("❌ Mic permission denied")
                return
            }
            debugLog.append("🎙️ Mic ready!")
            try? await Task.sleep(nanoseconds: 500_000_000)
            startRound()
        }
    }

    private func startRound() {
        let speaker = currentSpeaker == "A" ? config.userAName : config.userBName
        debugLog.append("⏱️ Round \(currentRound) — \(speaker) (20s)")
        fullTranscription = ""
        currentTranscription = ""
        do {
            try recorder.startNewChunk()
            startTimer()
            startChunkTimer()
        } catch {
            debugLog.append("❌ Record error: \(error.localizedDescription)")
        }
    }

    private func startTimer() {
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            guard let self else { return }
            guard timerSeconds > 0 else {
                switchSpeaker()
                return
            }
            timerSeconds -= 1
        }
    }

    private func startChunkTimer() {
        chunkTimer?.invalidate()
        chunkTimer = Timer.scheduledTimer(withTimeInterval: TimeInterval(chunkInterval), repeats: true) { [weak self] _ in
            self?.sendCurrentChunk()
        }
    }

    private func sendCurrentChunk() {
        guard let audioURL = recorder.finishChunk() else { return }
        isTranscribing = true

        Task {
            do {
                let text = try await transcriber.transcribe(audioURL: audioURL)
                if !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    fullTranscription += (fullTranscription.isEmpty ? "" : " ") + text
                    currentTranscription = fullTranscription
                    debugLog.append("📝 + \"\(text)\"")
                }
            } catch {
                debugLog.append("⚠️ Chunk error: \(error.localizedDescription)")
            }
            isTranscribing = false
            try? recorder.startNewChunk()
        }
    }

    private func switchSpeaker() {
        chunkTimer?.invalidate()
        timer?.invalidate()

        recorder.finishChunk()
        let speaker = currentSpeaker == "A" ? config.userAName : config.userBName
        debugLog.append("🔔 \(speaker)'s time up")

        AudioServicesPlaySystemSound(1109)
        AudioServicesPlaySystemSound(1519)

        moveToNext()
    }

    private func moveToNext() {
        if currentSpeaker == "A" {
            currentSpeaker = "B"
        } else {
            if currentRound >= totalRounds {
                endDebate()
                return
            }
            currentRound += 1
            currentSpeaker = "A"
        }
        timerSeconds = roundDuration
        currentTranscription = ""
        fullTranscription = ""
        startRound()
    }

    private func endDebate() {
        recorder.reset()
        timer?.invalidate()
        chunkTimer?.invalidate()
        debugLog.append("🏁 Mic test complete!")
        phase = .results
    }
}
