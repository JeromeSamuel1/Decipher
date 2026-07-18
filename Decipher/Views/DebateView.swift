import SwiftUI

struct DebateView: View {
    @Bindable var viewModel: DebateViewModel

    var body: some View {
        VStack(spacing: 16) {
            header
            timerBar
            transcriptionDisplay
            console
        }
        .padding(.horizontal)
        .padding(.vertical, 8)
    }

    private var header: some View {
        HStack {
            VStack(alignment: .leading) {
                Text("Round \(viewModel.currentRound)/\(viewModel.totalRounds)")
                    .font(.headline)
                    .foregroundColor(.secondary)
                Text("\(speakerName)'s turn")
                    .font(.title2.bold())
                    .foregroundColor(speakerColor)
            }
            Spacer()
            Text("\(viewModel.timerSeconds)")
                .font(.system(size: 56, weight: .bold, design: .monospaced))
                .foregroundColor(viewModel.timerSeconds <= 5 ? .red : .primary)
                .contentTransition(.numericText())
        }
    }

    private var timerBar: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: 8)
                    .fill(.gray.opacity(0.15))
                    .frame(height: 12)
                RoundedRectangle(cornerRadius: 8)
                    .fill(speakerColor)
                    .frame(
                        width: geo.size.width * CGFloat(viewModel.timerSeconds) / CGFloat(viewModel.roundDuration),
                        height: 12
                    )
                    .animation(.linear(duration: 1), value: viewModel.timerSeconds)
            }
        }
        .frame(height: 12)
    }

    private var transcriptionDisplay: some View {
        VStack(spacing: 8) {
            Text("Transcription")
                .font(.caption)
                .foregroundColor(.secondary)
                .frame(maxWidth: .infinity, alignment: .leading)

            if viewModel.isTranscribing {
                VStack(spacing: 12) {
                    ProgressView()
                        .scaleEffect(1.5)
                    Text("Transcribing audio...")
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(RoundedRectangle(cornerRadius: 16).fill(.gray.opacity(0.06)))
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(speakerColor.opacity(0.3), lineWidth: 2)
                )
            } else {
                Text(viewModel.currentTranscription.isEmpty
                     ? "Speak into the mic..."
                     : viewModel.currentTranscription)
                    .font(.system(size: 28, weight: .medium))
                    .foregroundColor(viewModel.currentTranscription.isEmpty ? .secondary : .primary)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
                    .multilineTextAlignment(.center)
                    .padding(20)
                    .background(RoundedRectangle(cornerRadius: 16).fill(.gray.opacity(0.06)))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(speakerColor.opacity(0.3), lineWidth: 2)
                    )
            }
        }
    }

    private var console: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text("Log")
                .font(.caption.weight(.semibold))
                .foregroundColor(.secondary)

            ScrollViewReader { proxy in
                ScrollView {
                    LazyVStack(alignment: .leading, spacing: 2) {
                        ForEach(Array(viewModel.debugLog.enumerated()), id: \.offset) { _, entry in
                            Text(entry)
                                .font(.system(size: 10, design: .monospaced))
                                .foregroundColor(.primary)
                        }
                    }
                    .onChange(of: viewModel.debugLog.count) { _, _ in
                        withAnimation {
                            proxy.scrollTo(viewModel.debugLog.count - 1, anchor: .bottom)
                        }
                    }
                }
                .frame(height: 120)
                .padding(6)
                .background(RoundedRectangle(cornerRadius: 8).fill(.black.opacity(0.05)))
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(.gray.opacity(0.2), lineWidth: 1)
                )
            }
        }
    }

    private var speakerName: String {
        viewModel.currentSpeaker == "A" ? viewModel.config.userAName : viewModel.config.userBName
    }

    private var speakerColor: Color {
        viewModel.currentSpeaker == "A" ? .blue : .green
    }
}
