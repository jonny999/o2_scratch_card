import SwiftUI

enum Screen: Hashable {
    case scratchView
    case activateView
}

struct MainView: View {
    @State private var path = NavigationPath()
    @State private var viewModel = MainViewModel()

    var body: some View {
        NavigationStack(path: $path) {
            VStack {
                CardView(title: viewModel.title, caption: viewModel.caption, captionColor: viewModel.captionColor)
                HStack(spacing: 8) {
                    Button("Scratch") {
                        path.append(Screen.scratchView)
                    }
                    .frame(maxWidth: .infinity)
                    .buttonStyle(.borderedProminent)
                    .disabled(!viewModel.canScratch)
                    Button("Activate") {
                        path.append(Screen.activateView)
                    }
                    .buttonStyle(.borderedProminent)
                    .frame(maxWidth: .infinity)
                    .disabled(!viewModel.canActivate)
                }
                .frame(maxWidth: .infinity)
                .padding(.horizontal)
                Spacer()
            }
            .navigationDestination(for: Screen.self) { screen in
                switch screen {
                case .scratchView:
                    ScratchCardView(viewModel: ScratchCardViewModel(card: viewModel.card))
                case .activateView:
                    ActivateCardView(viewModel: ActivateCardViewModel(card: viewModel.card))
                }
            }
        }
        .padding(.horizontal)
    }
}

private struct CardView: View {
    let title: String
    let caption: String
    let captionColor: Color

    var body: some View {
        let blurrRadius = 4.0
        let width = UIScreen.main.bounds.width - (blurrRadius * 2 + 32)
        let height = width / 1.586
        return VStack(spacing: 8) {
            Text(title)
                .multilineTextAlignment(.center)
                .font(.headline)
                .foregroundColor(.primary)

            Text(caption)
                .font(.subheadline)
                .foregroundColor(captionColor)
        }
        .frame(width: width, height: height)
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.1), radius: blurrRadius, x: 0, y: 2)
        .padding()
    }
}

#Preview {
    MainView()
}
