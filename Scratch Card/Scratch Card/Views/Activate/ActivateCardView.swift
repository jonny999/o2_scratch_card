import SwiftUI

struct ActivateCardView: View {
    @State var viewModel: ActivateCardViewModel

    var body: some View {
        VStack(spacing: 16) {
            if viewModel.isLoading {
                ProgressView()
                    .padding()
            } else {
                Text(viewModel.title)
                    .font(.headline)
                    .foregroundColor(viewModel.titleColor)
                    .multilineTextAlignment(.center)
                    .foregroundColor(.primary)
                    .padding()
            }
            Button("Activate") {
                viewModel.didTapActivate()
            }
            .frame(maxWidth: .infinity)
            .buttonStyle(.borderedProminent)
            .disabled(!viewModel.canActivate || viewModel.isLoading)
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
    ActivateCardView(viewModel: ActivateCardViewModel(card: ScratchCard()))
}
