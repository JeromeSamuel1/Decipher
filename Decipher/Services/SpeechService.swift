import AVFoundation

@MainActor
class SpeechService {
    private var recorder: AVAudioRecorder?
    private var currentFileURL: URL?
    private var chunkIndex = 0

    var isRecording: Bool { recorder?.isRecording ?? false }

    func requestPermission() async -> Bool {
        await withCheckedContinuation { continuation in
            AVAudioSession.sharedInstance().requestRecordPermission { granted in
                continuation.resume(returning: granted)
            }
        }
    }

    func startNewChunk() throws {
        let dir = FileManager.default.temporaryDirectory
        currentFileURL = dir.appendingPathComponent("chunk_\(chunkIndex)_\(UUID().uuidString).m4a")
        chunkIndex += 1

        let settings: [String: Any] = [
            AVFormatIDKey: Int(kAudioFormatMPEG4AAC),
            AVSampleRateKey: 44100.0,
            AVNumberOfChannelsKey: 1,
            AVEncoderAudioQualityKey: AVAudioQuality.high.rawValue,
        ]

        let session = AVAudioSession.sharedInstance()
        try session.setCategory(.record, mode: .default)
        try session.setActive(true)

        recorder = try AVAudioRecorder(url: currentFileURL!, settings: settings)
        recorder?.record()
    }

    func finishChunk() -> URL? {
        recorder?.stop()
        recorder = nil
        try? AVAudioSession.sharedInstance().setActive(false)
        let url = currentFileURL
        currentFileURL = nil
        return url
    }

    func reset() {
        recorder?.stop()
        recorder = nil
        currentFileURL = nil
        chunkIndex = 0
        try? AVAudioSession.sharedInstance().setActive(false)
    }
}
