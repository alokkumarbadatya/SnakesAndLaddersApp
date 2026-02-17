import SwiftUI

// MARK: - Menu View  (iOS 26 Liquid Glass design)
struct MenuView: View {
    var game: GameModel
    @State private var selectedCount: Int = 2
    @State private var pulse: Bool = false
    @State private var gradientPhase: CGFloat = 0

    var body: some View {
        ZStack {
            // ── iOS 26 Mesh Gradient background ──────────────────────────
            MeshGradient(
                width: 3, height: 3,
                points: [
                    [0.0, 0.0], [0.5, 0.0], [1.0, 0.0],
                    [0.0, 0.5], [0.5, 0.5], [1.0, 0.5],
                    [0.0, 1.0], [0.5, 1.0], [1.0, 1.0]
                ],
                colors: [
                    Color(red: 0.04, green: 0.04, blue: 0.15),
                    Color(red: 0.06, green: 0.08, blue: 0.22),
                    Color(red: 0.04, green: 0.04, blue: 0.12),
                    Color(red: 0.08, green: 0.04, blue: 0.20),
                    Color(red: 0.12, green: 0.06, blue: 0.28),
                    Color(red: 0.06, green: 0.08, blue: 0.18),
                    Color(red: 0.04, green: 0.06, blue: 0.14),
                    Color(red: 0.06, green: 0.10, blue: 0.20),
                    Color(red: 0.04, green: 0.04, blue: 0.12)
                ]
            )
            .ignoresSafeArea()
            .animation(.easeInOut(duration: 4).repeatForever(autoreverses: true), value: gradientPhase)

            // Ambient orbs
            ZStack {
                ForEach(0..<5, id: \.self) { i in
                    let orb = orbData[i]
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [orb.color.opacity(0.35), .clear],
                                center: .center,
                                startRadius: 0,
                                endRadius: 100
                            )
                        )
                        .frame(width: 200, height: 200)
                        .offset(x: orb.x + (pulse ? 14 : -14),
                                y: orb.y + (pulse ? -10 : 10))
                        .animation(
                            .easeInOut(duration: Double(2 + i) * 0.8)
                                .repeatForever(autoreverses: true),
                            value: pulse
                        )
                }
            }

            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    Spacer(minLength: 60)

                    // ── Title ─────────────────────────────────────────────
                    VStack(spacing: 6) {
                        // Snake icon with glass pill — iOS 26 style
                        ZStack {
                            // iOS 26 .glassEffect background
                            RoundedRectangle(cornerRadius: 28)
                                .fill(.ultraThinMaterial)
                                .glassEffect(in: RoundedRectangle(cornerRadius: 28))
                                .frame(width: 90, height: 90)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 28)
                                        .stroke(.white.opacity(0.2), lineWidth: 1)
                                )
                                .shadow(color: .purple.opacity(0.3), radius: 20)

                            Text("🐍")
                                .font(.system(size: 50))
                                .scaleEffect(pulse ? 1.08 : 0.94)
                                .animation(.easeInOut(duration: 1.4).repeatForever(autoreverses: true), value: pulse)
                        }
                        .padding(.bottom, 16)

                        Text("Snakes &")
                            .font(.system(size: 40, weight: .black, design: .rounded))
                            .foregroundStyle(.white.opacity(0.9))

                        Text("Ladders")
                            .font(.system(size: 52, weight: .black, design: .rounded))
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [Color(red: 1, green: 0.78, blue: 0.2),
                                             Color(red: 1, green: 0.45, blue: 0.2)],
                                    startPoint: .leading, endPoint: .trailing
                                )
                            )

                        // iOS 26 glass badge
                        Text("100 Squares  •  Classic Board Game")
                            .font(.system(size: 13, weight: .medium, design: .rounded))
                            .foregroundStyle(.white.opacity(0.55))
                            .padding(.horizontal, 16)
                            .padding(.vertical, 7)
                            .background {
                                Capsule()
                                    .fill(.ultraThinMaterial)
                                    .glassEffect(in: Capsule())
                                    .overlay(Capsule().stroke(.white.opacity(0.18), lineWidth: 1))
                            }
                            .padding(.top, 4)
                    }
                    .padding(.bottom, 36)

                    // ── Player Count Card ─────────────────────────────────
                    VStack(spacing: 22) {
                        Text("Kitne Players?")
                            .font(.system(size: 20, weight: .bold, design: .rounded))
                            .foregroundStyle(.white)

                        HStack(spacing: 14) {
                            ForEach(1...4, id: \.self) { n in
                                PlayerCountTile(
                                    count: n,
                                    isSelected: selectedCount == n,
                                    color: game.playerColors[n-1]
                                ) {
                                    withAnimation(.spring(response: 0.35, dampingFraction: 0.68)) {
                                        selectedCount = n
                                    }
                                }
                            }
                        }

                        // Player previews
                        HStack(spacing: 18) {
                            ForEach(0..<selectedCount, id: \.self) { i in
                                VStack(spacing: 8) {
                                    ZStack {
                                        Circle()
                                            .fill(game.playerColors[i].opacity(0.25))
                                            .frame(width: 52, height: 52)
                                        Circle()
                                            .fill(game.playerColors[i])
                                            .frame(width: 40, height: 40)
                                            .shadow(color: game.playerColors[i].opacity(0.6), radius: 10)
                                        Text(game.playerEmojis[i])
                                            .font(.system(size: 20))
                                    }
                                    Text(game.playerNames[i])
                                        .font(.system(size: 11, weight: .semibold, design: .rounded))
                                        .foregroundStyle(.white.opacity(0.75))
                                }
                                .transition(.scale.combined(with: .opacity))
                            }
                        }
                        .frame(minHeight: 80)
                        .animation(.spring(response: 0.4, dampingFraction: 0.7), value: selectedCount)
                    }
                    .padding(26)
                    .background {
                        // iOS 26 Liquid Glass card
                        RoundedRectangle(cornerRadius: 28)
                            .fill(.ultraThinMaterial)
                            .glassEffect(in: RoundedRectangle(cornerRadius: 28))
                            .overlay(
                                RoundedRectangle(cornerRadius: 28)
                                    .stroke(.white.opacity(0.15), lineWidth: 1)
                            )
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 28)

                    // ── Start Button — iOS 26 .borderedProminent ──────────
                    Button {
                        game.setupGame(playerCount: selectedCount)
                    } label: {
                        HStack(spacing: 12) {
                            Image(systemName: "gamecontroller.fill")
                                .font(.system(size: 20, weight: .bold))
                            Text("Khel Shuru Karo!")
                                .font(.system(size: 20, weight: .black, design: .rounded))
                            Image(systemName: "dice.fill")
                                .font(.system(size: 18, weight: .bold))
                        }
                        .foregroundStyle(.black)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 18)
                        .background {
                            RoundedRectangle(cornerRadius: 20)
                                .fill(
                                    LinearGradient(
                                        colors: [Color(red:1,green:0.84,blue:0.2),
                                                 Color(red:1,green:0.56,blue:0.12)],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .shadow(color: .orange.opacity(0.55), radius: 18, y: 6)
                        }
                    }
                    .buttonStyle(.plain)
                    .padding(.horizontal, 20)

                    Text("Saap aur Seedhi ka classic khel")
                        .font(.system(size: 12, design: .rounded))
                        .foregroundStyle(.white.opacity(0.28))
                        .padding(.top, 18)
                        .padding(.bottom, 40)
                }
            }
        }
        .onAppear { pulse = true; gradientPhase = 1 }
    }

    // Orb data
    struct OrbData { let x: CGFloat; let y: CGFloat; let color: Color }
    let orbData: [OrbData] = [
        OrbData(x: -120, y: -280, color: .purple),
        OrbData(x: 130,  y: -200, color: .cyan),
        OrbData(x: -90,  y: -20,  color: .indigo),
        OrbData(x: 110,  y: 60,   color: .teal),
        OrbData(x: -40,  y: 240,  color: .purple)
    ]
}

// MARK: - Player Count Tile
struct PlayerCountTile: View {
    let count: Int
    let isSelected: Bool
    let color: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Text("\(count)")
                    .font(.system(size: 28, weight: .black, design: .rounded))
                    .foregroundStyle(isSelected ? .black : .white)
                Text(count == 1 ? "Solo" : "Players")
                    .font(.system(size: 10, weight: .semibold, design: .rounded))
                    .foregroundStyle(isSelected ? .black.opacity(0.6) : .white.opacity(0.45))
            }
            .frame(width: 72, height: 72)
            .background {
                if isSelected {
                    // iOS 26: solid color with glow
                    RoundedRectangle(cornerRadius: 18)
                        .fill(color)
                        .shadow(color: color.opacity(0.55), radius: 14, y: 4)
                } else {
                    // iOS 26: glass tile
                    RoundedRectangle(cornerRadius: 18)
                        .fill(.ultraThinMaterial)
                        .glassEffect(in: RoundedRectangle(cornerRadius: 18))
                        .overlay(
                            RoundedRectangle(cornerRadius: 18)
                                .stroke(.white.opacity(0.15), lineWidth: 1)
                        )
                }
            }
        }
        .buttonStyle(.plain)
        .scaleEffect(isSelected ? 1.06 : 1.0)
        .animation(.spring(response: 0.3, dampingFraction: 0.65), value: isSelected)
    }
}

#Preview {
    MenuView(game: GameModel())
}
