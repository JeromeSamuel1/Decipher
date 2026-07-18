import SwiftUI

struct SetupView: View {
    @Bindable var viewModel: DebateViewModel

    var body: some View {
        VStack(spacing: 24) {
            Spacer()

            Text("Decipher")
                .font(.system(size: 44, weight: .bold))
            Text("Real-time debate fact-checking")
                .foregroundColor(.secondary)

            Spacer()

            VStack(spacing: 16) {
                Group {
                    TextField("User A name", text: $viewModel.config.userAName)
                    TextField("User A's stance", text: $viewModel.config.userAStance)
                }
                .textFieldStyle(.roundedBorder)

                Divider()

                Group {
                    TextField("User B name", text: $viewModel.config.userBName)
                    TextField("User B's stance", text: $viewModel.config.userBStance)
                }
                .textFieldStyle(.roundedBorder)

                Divider()

                TextField("Debate topic", text: $viewModel.config.topic)
                    .textFieldStyle(.roundedBorder)
            }
            .padding(.horizontal)

            Spacer()

            Button("Start Debate") {
                viewModel.startDebate()
            }
            .buttonStyle(.borderedProminent)
            .font(.title2)
            .disabled(viewModel.config.userAName.isEmpty || viewModel.config.userBName.isEmpty)

            Spacer()
        }
        .padding()
    }
}
