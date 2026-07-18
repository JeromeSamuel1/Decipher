import SwiftUI

struct ResultsView: View {
    let viewModel: DebateViewModel

    var body: some View {
        VStack(spacing: 24) {
            Spacer()
            Text("Mic Test Complete!")
                .font(.largeTitle.bold())

            VStack(spacing: 12) {
                Text("\(viewModel.config.userAName)")
                    .font(.title2.bold())
                    .foregroundColor(.blue)
                Text("vs")
                    .foregroundColor(.secondary)
                Text("\(viewModel.config.userBName)")
                    .font(.title2.bold())
                    .foregroundColor(.green)
            }

            Text("Topic: \(viewModel.config.topic)")
                .foregroundColor(.secondary)

            ScrollView {
                VStack(alignment: .leading, spacing: 4) {
                    ForEach(Array(viewModel.debugLog.enumerated()), id: \.offset) { _, entry in
                        Text(entry)
                            .font(.system(size: 12, design: .monospaced))
                    }
                }
            }
            .frame(maxHeight: 200)

            Spacer()

            Button("Test Again") {
                viewModel.phase = .setup
            }
            .buttonStyle(.borderedProminent)
            .font(.title2)
        }
        .padding()
    }
}
