import SwiftUI

struct ScratchCardView: View {
    @State private var viewModel: ScratchCardViewModel

    init(viewModel: ScratchCardViewModel) {
        self.viewModel = viewModel
    }

    var body: some View {
        VStack(spacing: 16) {
            if viewModel.isLoading {
                ProgressView()
                    .padding()
            } else {
                Text(viewModel.title)
                    .font(.headline)
                    .multilineTextAlignment(.center)
                    .foregroundColor(.primary)
                    .padding()
            }
            Button("Scratch") {
                viewModel.didTapScratch()
            }
            .frame(maxWidth: .infinity)
            .buttonStyle(.borderedProminent)
            .disabled(!viewModel.canScratch || viewModel.isLoading)
        }
        .alert("Error", isPresented: $viewModel.showError) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(viewModel.errorMessage ?? "")
        }
        .onDisappear {
            viewModel.didDisappear()
        }
    }
}

#Preview {
    ScratchCardView(viewModel: ScratchCardViewModel(card: ScratchCard()))
}
