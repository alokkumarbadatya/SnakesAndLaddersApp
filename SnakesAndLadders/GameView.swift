import SwiftUI

// MARK: - Game View (iOS 26)
struct GameView: View {
    var game: GameModel
    @State private var showWinner = false

    var body: some View {
        ZStack {
            // Background — MeshGradient
            MeshGradient(
                width: 3, height: 3,
                points: [
                    [0,0],[0.5,0],[1,0],
                    [0,0.5],[0.5,0.5],[1,0.5],
                    [0,1],[0.5,1],[1,1]
                ],
                colors: [
                    Color(red:0.04,green:0.04,blue:0.10),
                    Color(red:0.05,green:0.05,blue:0.14),
                    Color(red:0.04,green:0.04,blue:0.10),
                    Color(red:0.06,green:0.04,blue:0.16),
                    Color(red:0.08,green:0.05,blue:0.20),
                    Color(red:0.05,green:0.06,blue:0.15),
                    Color(red:0.04,green:0.05,blue:0.12),
                    Color(red:0.05,green:0.06,blue:0.16),
                    Color(red:0.04,green:0.04,blue:0.10)
                ]
            )
            .ignoresSafeArea()

            // Confetti overlay
            if game.showConfetti {
                ConfettiView()
                    .transition(.opacity)
            }

            VStack(spacing: 0) {
                // ── Top Bar ──────────────────────────────────────────
                TopBar(game: game)
                    .padding(.horizontal, 16)
                    .padding(.top, 8)

                // ── Score Panel ───────────────────────────────────────
                ScorePanelView(game: game)
                    .padding(.horizontal, 14)
                    .padding(.top, 12)
                    .padding(.bottom, 8)

                // ── Board ─────────────────────────────────────────────
                ZStack {
                    // iOS 26 glass frame around board
                    RoundedRectangle(cornerRadius: 20)
                        .fill(.clear)
                        .glassEffect(in: RoundedRectangle(cornerRadius: 20))
                        .overlay(
                            RoundedRectangle(cornerRadius: 20)
                                .stroke(
                                    LinearGradient(
                                        colors: [
                                            Color.white.opacity(0.22),
                                            Color.white.opacity(0.06)
                                        ],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    ),
                                    lineWidth: 1.5
                                )
                        )
                        .shadow(color: .purple.opacity(0.18), radius: 24)

                    BoardView(game: game)
                        .clipShape(RoundedRectangle(cornerRadius: 18))
                        .padding(3)
                }
                .padding(.horizontal, 12)

                Spacer(minLength: 6)

                // ── Message Banner ────────────────────────────────────
                if !game.message.isEmpty {
                    MessageBanner(message: game.message, result: game.moveResult)
                        .padding(.horizontal, 16)
                        .padding(.bottom, 6)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                        .animation(.spring(response: 0.4, dampingFraction: 0.75), value: game.message)
                }

                // ── Controls ──────────────────────────────────────────
                ControlsPanel(game: game)
                    .padding(.horizontal, 16)
                    .padding(.bottom, 20)
            }
        }
        .onChange(of: game.phase) { phase in
            if phase == .gameOver {
                Task { @MainActor in
                    try? await Task.sleep(for: .milliseconds(1_000))
                    showWinner = true
                }
            }
        }
        .sheet(isPresented: $showWinner) {
            WinnerSheet(game: game, isShowing: $showWinner)
                .presentationDetents([.large])
                .presentationDragIndicator(.visible)
                // iOS 26: presentationBackground with glass
                .presentationBackground(.ultraThinMaterial)
        }
    }
}

// MARK: - Top Bar
struct TopBar: View {
    var game: GameModel

    var body: some View {
        HStack(spacing: 12) {
            // Menu
            Button {
                game.goToMenu()
            } label: {
                Image(systemName: "house.fill")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.8))
                    .frame(width: 40, height: 40)
                    .background {
                        Circle()
                            .glassEffect(in: Circle())
                            .overlay(Circle().stroke(.white.opacity(0.15), lineWidth: 1))
                    }
            }
            .buttonStyle(.plain)

            Spacer()

            VStack(spacing: 1) {
                Text("🐍 Snakes & Ladders 🪜")
                    .font(.system(size: 15, weight: .black, design: .rounded))
                    .foregroundStyle(.white)
                Text("\(game.players.count) Players  •  100 Squares")
                    .font(.system(size: 10, weight: .medium, design: .rounded))
                    .foregroundStyle(.white.opacity(0.45))
            }

            Spacer()

            // Reset
            Button {
                game.restartGame()
            } label: {
                Image(systemName: "arrow.counterclockwise")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(.white.opacity(0.8))
                    .frame(width: 40, height: 40)
                    .background {
                        Circle()
                            .glassEffect(in: Circle())
                            .overlay(Circle().stroke(.white.opacity(0.15), lineWidth: 1))
                    }
            }
            .buttonStyle(.plain)
        }
    }
}

// MARK: - Controls Panel
struct ControlsPanel: View {
    var game: GameModel

    var current: Player? { game.currentPlayer }

    var body: some View {
        VStack(spacing: 10) {

            // Turn indicator
            if let p = current, game.phase == .playing {
                HStack(spacing: 10) {
                    Circle()
                        .fill(p.color)
                        .frame(width: 12, height: 12)
                        .shadow(color: p.color.opacity(0.7), radius: 4)

                    Text("\(p.name) ki baari")
                        .font(.system(size: 14, weight: .bold, design: .rounded))
                        .foregroundStyle(p.color)

                    Spacer()

                    if p.position > 0 {
                        HStack(spacing: 4) {
                            Image(systemName: "mappin.fill")
                                .font(.system(size: 11))
                                .foregroundStyle(p.color.opacity(0.7))
                            Text("Square \(p.position)")
                                .font(.system(size: 13, weight: .heavy, design: .rounded))
                                .foregroundStyle(.white)
                            Text("/ 100")
                                .font(.system(size: 11, design: .rounded))
                                .foregroundStyle(.white.opacity(0.4))
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .background {
                    RoundedRectangle(cornerRadius: 14)
                        .fill(p.color.opacity(0.10))
                        .glassEffect(in: RoundedRectangle(cornerRadius: 14))
                        .overlay(
                            RoundedRectangle(cornerRadius: 14)
                                .stroke(p.color.opacity(0.30), lineWidth: 1.2)
                        )
                }
            }

            // Dice + Roll button row
            HStack(spacing: 16) {
                // Dice
                DiceView(
                    value: game.diceValue,
                    isRolling: game.isRolling,
                    accentColor: current?.color ?? .yellow
                )

                // Roll button — iOS 26 prominent style
                Button {
                    game.rollDice()
                } label: {
                    HStack(spacing: 10) {
                        if game.isRolling || game.isAnimating {
                            ProgressView()
                                .progressViewStyle(
                                    CircularProgressViewStyle(tint: .black)
                                )
                                .scaleEffect(0.85)
                        } else {
                            Image(systemName: "dice.fill")
                                .font(.system(size: 20, weight: .bold))
                        }
                        Text(
                            game.isRolling    ? "Roll Ho Raha Hai..." :
                            game.isAnimating  ? "Chal Raha Hai..." :
                                               "Dice Pheko!"
                        )
                        .font(.system(size: 18, weight: .black, design: .rounded))
                    }
                    .foregroundStyle(.black)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background {
                        let canRoll = !game.isRolling && !game.isAnimating && game.phase == .playing
                        RoundedRectangle(cornerRadius: 18)
                            .fill(
                                canRoll ?
                                LinearGradient(
                                    colors: [
                                        current?.color ?? .yellow,
                                        (current?.color ?? .yellow).opacity(0.65)
                                    ],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                                : LinearGradient(colors: [.gray.opacity(0.5),.gray.opacity(0.4)],
                                                 startPoint: .leading, endPoint: .trailing)
                            )
                            .shadow(
                                color: canRoll ? (current?.color ?? .yellow).opacity(0.5) : .clear,
                                radius: 14, y: 4
                            )
                    }
                }
                .buttonStyle(.plain)
                .disabled(game.isRolling || game.isAnimating || game.phase != .playing)
            }
        }
    }
}

// MARK: - Winner Sheet (iOS 26)
struct WinnerSheet: View {
    var game: GameModel
    @Binding var isShowing: Bool

    var winner: Player? { game.players.first(where: \.hasWon) }

    var body: some View {
        ZStack {
            // Background tint
            Color(red: 0.04, green: 0.04, blue: 0.12)
                .ignoresSafeArea()

            ConfettiView()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 24) {
                    Spacer(minLength: 20)

                    // Trophy
                    ZStack {
                        Circle()
                            .fill(Color.yellow.opacity(0.15))
                            .frame(width: 130, height: 130)
                            .blur(radius: 30)
                        Circle()
                            .fill(.ultraThinMaterial)
                            .glassEffect(in: Circle())
                            .frame(width: 110, height: 110)
                            .overlay(Circle().stroke(.white.opacity(0.2), lineWidth: 1))
                        Text("🏆")
                            .font(.system(size: 60))
                    }

                    // Winner
                    if let w = winner {
                        VStack(spacing: 10) {
                            Text("Mubarak Ho!")
                                .font(.system(size: 20, weight: .bold, design: .rounded))
                                .foregroundStyle(.white.opacity(0.7))

                            HStack(spacing: 10) {
                                Circle()
                                    .fill(w.color)
                                    .frame(width: 26, height: 26)
                                    .shadow(color: w.color.opacity(0.7), radius: 6)
                                Text(w.name)
                                    .font(.system(size: 38, weight: .black, design: .rounded))
                                    .foregroundStyle(
                                        LinearGradient(colors: [w.color, w.color.opacity(0.7)],
                                                       startPoint: .leading, endPoint: .trailing)
                                    )
                            }

                            Text("Jeet Gaya! 🎉")
                                .font(.system(size: 28, weight: .heavy, design: .rounded))
                                .foregroundStyle(.white)

                            Text("Square 100 pe pahuncha!")
                                .font(.system(size: 15, weight: .medium, design: .rounded))
                                .foregroundStyle(.white.opacity(0.55))

                            // Stats
                            HStack(spacing: 20) {
                                StatBadge(icon: "arrow.up.right", label: "Seedhiyan", value: "\(w.ladderClimbs)")
                                StatBadge(icon: "arrow.down.right", label: "Saap Bite", value: "\(w.snakeBites)")
                                StatBadge(icon: "dice", label: "Moves", value: "\(w.totalMoves)")
                            }
                            .padding(.top, 6)
                        }
                    }

                    // Final standings — iOS 26 glass list
                    VStack(spacing: 0) {
                        HStack {
                            Text("Final Positions")
                                .font(.system(size: 14, weight: .semibold, design: .rounded))
                                .foregroundStyle(.white.opacity(0.5))
                            Spacer()
                        }
                        .padding(.horizontal, 20)
                        .padding(.bottom, 10)

                        VStack(spacing: 8) {
                            ForEach(game.players.sorted(by: { $0.position > $1.position })) { p in
                                HStack(spacing: 14) {
                                    Circle()
                                        .fill(p.color)
                                        .frame(width: 22, height: 22)
                                        .overlay(Circle().stroke(.white.opacity(0.4), lineWidth: 1.2))
                                    Text(p.name)
                                        .font(.system(size: 15, weight: .semibold, design: .rounded))
                                        .foregroundStyle(.white)
                                    Spacer()
                                    if p.hasWon {
                                        Label("Winner", systemImage: "trophy.fill")
                                            .font(.system(size: 12, weight: .bold, design: .rounded))
                                            .foregroundStyle(.yellow)
                                            .padding(.horizontal, 10)
                                            .padding(.vertical, 4)
                                            .background(
                                                Capsule().fill(.yellow.opacity(0.15))
                                                    .overlay(Capsule().stroke(.yellow.opacity(0.35), lineWidth: 1))
                                            )
                                    } else {
                                        Text("Square \(p.position)")
                                            .font(.system(size: 13, design: .rounded))
                                            .foregroundStyle(.white.opacity(0.5))
                                    }
                                }
                                .padding(.horizontal, 18)
                                .padding(.vertical, 11)
                                .background {
                                    RoundedRectangle(cornerRadius: 14)
                                        .glassEffect(in: RoundedRectangle(cornerRadius: 14))
                                        .overlay(RoundedRectangle(cornerRadius: 14).stroke(.white.opacity(0.08), lineWidth: 1))
                                }
                                .padding(.horizontal, 16)
                            }
                        }
                    }

                    Spacer(minLength: 10)

                    // Buttons
                    VStack(spacing: 12) {
                        // Dobara Khelo
                        Button {
                            isShowing = false
                            Task { @MainActor in
                                try? await Task.sleep(for: .milliseconds(300))
                                game.restartGame()
                            }
                        } label: {
                            HStack(spacing: 10) {
                                Image(systemName: "arrow.counterclockwise.circle.fill")
                                    .font(.system(size: 20))
                                Text("Dobara Khelo!")
                                    .font(.system(size: 19, weight: .black, design: .rounded))
                            }
                            .foregroundStyle(.black)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background {
                                RoundedRectangle(cornerRadius: 18)
                                    .fill(
                                        LinearGradient(
                                            colors: [Color(red:1,green:0.84,blue:0.2), Color(red:1,green:0.55,blue:0.12)],
                                            startPoint: .topLeading, endPoint: .bottomTrailing
                                        )
                                    )
                                    .shadow(color: .orange.opacity(0.5), radius: 14, y: 5)
                            }
                        }
                        .buttonStyle(.plain)
                        .padding(.horizontal, 20)

                        // Menu
                        Button {
                            isShowing = false
                            Task { @MainActor in
                                try? await Task.sleep(for: .milliseconds(300))
                                game.goToMenu()
                            }
                        } label: {
                            HStack(spacing: 8) {
                                Image(systemName: "house.fill")
                                Text("Main Menu pe Jao")
                                    .font(.system(size: 16, weight: .semibold, design: .rounded))
                            }
                            .foregroundStyle(.white.opacity(0.7))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background {
                                RoundedRectangle(cornerRadius: 18)
                                    .glassEffect(in: RoundedRectangle(cornerRadius: 18))
                                    .overlay(RoundedRectangle(cornerRadius: 18).stroke(.white.opacity(0.12), lineWidth: 1))
                            }
                        }
                        .buttonStyle(.plain)
                        .padding(.horizontal, 20)
                    }
                    .padding(.bottom, 40)
                }
            }
        }
    }
}

// MARK: - Stat Badge
struct StatBadge: View {
    let icon: String
    let label: String
    let value: String

    var body: some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(.white.opacity(0.6))
            Text(value)
                .font(.system(size: 20, weight: .black, design: .rounded))
                .foregroundStyle(.white)
            Text(label)
                .font(.system(size: 10, weight: .medium, design: .rounded))
                .foregroundStyle(.white.opacity(0.4))
        }
        .frame(width: 80)
        .padding(.vertical, 12)
        .background {
            RoundedRectangle(cornerRadius: 14)
                .glassEffect(in: RoundedRectangle(cornerRadius: 14))
                .overlay(RoundedRectangle(cornerRadius: 14).stroke(.white.opacity(0.10), lineWidth: 1))
        }
    }
}

#Preview {
    let g = GameModel()
    g.setupGame(playerCount: 3)
    return GameView(game: g)
}
