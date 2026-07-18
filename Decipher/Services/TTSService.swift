import AVFoundation

class TTSService {
    private let synthesizer = AVSpeechSynthesizer()

    func speak(_ text: String) {
        let utterance = AVSpeechUtterance(string: text)
        utterance.voice = AVSpeechSynthesisVoice(identifier: "com.apple.voice.premium.en-US.Evan")
        utterance.rate = AVSpeechUtteranceDefaultSpeechRate
        utterance.volume = 1.0
        synthesizer.speak(utterance)
    }

    func speakVerdict(claim: String, verdict: Verdict) {
        switch verdict {
        case .true:
            speak("True.")
        case .false:
            speak("False.")
        case .unverified:
            speak("Could not verify that claim.")
        }
    }
}
