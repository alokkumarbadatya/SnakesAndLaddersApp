import SwiftUI

// MARK: - Content View (iOS 26 root)
struct ContentView: View {
    @State private var game = GameModel()   // iOS 26: @State works with @Observable

    var body: some View {
        ZStack {
            switch game.phase {
            case .menu:
                MenuView(game: game)
                    .transition(.asymmetric(
                        insertion:  .move(edge: .leading).combined(with: .opacity),
                        removal:    .move(edge: .leading).combined(with: .opacity)
                    ))

            case .playing, .gameOver:
                GameView(game: game)
                    .transition(.asymmetric(
                        insertion:  .move(edge: .trailing).combined(with: .opacity),
                        removal:    .move(edge: .trailing).combined(with: .opacity)
                    ))
            }
        }
        .animation(.spring(response: 0.48, dampingFraction: 0.82), value: game.phase)
    }
}

#Preview {
    ContentView()
}
