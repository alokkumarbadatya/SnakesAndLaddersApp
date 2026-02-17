import SwiftUI

// MARK: - iOS 26 Dice View
struct DiceView: View {
    let value: Int
    let isRolling: Bool
    let accentColor: Color

    @State private var spin: Double = 0
    @State private var bounce: Bool = false

    private var dots: [(CGFloat, CGFloat)] {
        switch value {
        case 1: return [(0.5, 0.5)]
        case 2: return [(0.28, 0.28),(0.72, 0.72)]
        case 3: return [(0.28, 0.28),(0.5, 0.5),(0.72, 0.72)]
        case 4: return [(0.28, 0.28),(0.72, 0.28),(0.28, 0.72),(0.72, 0.72)]
        case 5: return [(0.28, 0.28),(0.72, 0.28),(0.5, 0.5),(0.28, 0.72),(0.72, 0.72)]
        case 6: return [(0.28, 0.22),(0.72, 0.22),(0.28, 0.5),(0.72, 0.5),(0.28, 0.78),(0.72, 0.78)]
        default: return [(0.5, 0.5)]
        }
    }

    var body: some View {
        ZStack {
            // iOS 26 glass dice body
            RoundedRectangle(cornerRadius: 15)
                .fill(.ultraThinMaterial)
                .glassEffect(in: RoundedRectangle(cornerRadius: 15))
                .frame(width: 68, height: 68)
                .overlay(
                    RoundedRectangle(cornerRadius: 15)
                        .stroke(
                            isRolling ? accentColor.opacity(0.6) : .white.opacity(0.2),
                            lineWidth: isRolling ? 2 : 1
                        )
                )
                .shadow(
                    color: isRolling ? accentColor.opacity(0.4) : .black.opacity(0.3),
                    radius: isRolling ? 14 : 6
                )

            // White face with dots
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.white.opacity(0.92))
                .frame(width: 54, height: 54)
                .overlay(
                    // Top gloss
                    RoundedRectangle(cornerRadius: 10)
                        .fill(LinearGradient(colors: [.white.opacity(0.6),.clear], startPoint: .top, endPoint: .center))
                        .frame(width: 44, height: 26)
                        .offset(y: -10)
                )

            // Dots
            ZStack {
                ForEach(0..<dots.count, id: \.self) { i in
                    Circle()
                        .fill(Color(red: 0.1, green: 0.06, blue: 0.2))
                        .frame(width: 9, height: 9)
                        .shadow(color: .black.opacity(0.2), radius: 1, y: 1)
                        .offset(x: (dots[i].0 - 0.5) * 44,
                                y: (dots[i].1 - 0.5) * 44)
                }
            }
        }
        .rotationEffect(.degrees(spin))
        .scaleEffect(bounce ? 0.88 : 1.0)
        .onChange(of: isRolling) { rolling in
            if rolling {
                withAnimation(.linear(duration: 0.08).repeatForever(autoreverses: false)) {
                    spin += 360
                }
                withAnimation(.easeInOut(duration: 0.08).repeatForever(autoreverses: true)) {
                    bounce = true
                }
            } else {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.55)) {
                    spin   = 0
                    bounce = false
                }
            }
        }
    }
}

// MARK: - Score Panel
struct ScorePanelView: View {
    var game: GameModel

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                ForEach(game.players) { p in
                    PlayerCard(
                        player: p,
                        isCurrent: game.currentPlayerIndex == p.id && game.phase == .playing
                    )
                }
            }
            .padding(.horizontal, 2)
        }
    }
}

// MARK: - Player Score Card (iOS 26 glass)
struct PlayerCard: View {
    let player: Player
    let isCurrent: Bool

    var body: some View {
        VStack(spacing: 7) {
            // Avatar
            ZStack {
                if isCurrent {
                    Circle()
                        .strokeBorder(player.color, lineWidth: 2.5)
                        .frame(width: 48, height: 48)
                }

                Circle()
                    .fill(player.color.opacity(0.18))
                    .frame(width: 44, height: 44)

                Circle()
                    .fill(player.color)
                    .frame(width: 34, height: 34)
                    .overlay(Circle().stroke(.white.opacity(0.4), lineWidth: 1.5))
                    .shadow(color: player.color.opacity(0.5), radius: 5)
                    .overlay(
                        Text(player.emoji)
                            .font(.system(size: 16))
                    )

                if player.hasWon {
                    Text("👑")
                        .font(.system(size: 14))
                        .offset(y: -26)
                }
            }

            Text(player.name)
                .font(.system(size: 10, weight: .bold, design: .rounded))
                .foregroundStyle(isCurrent ? .white : .white.opacity(0.65))
                .lineLimit(1)

            // Position badge
            HStack(spacing: 2) {
                Image(systemName: "mappin.circle.fill")
                    .font(.system(size: 9))
                    .foregroundStyle(player.color)
                Text(player.position == 0 ? "—" : "\(player.position)")
                    .font(.system(size: 13, weight: .black, design: .rounded))
                    .foregroundStyle(player.color)
            }

            if player.lastRoll > 0 {
                Text("🎲 \(player.lastRoll)")
                    .font(.system(size: 10, design: .rounded))
                    .foregroundStyle(.white.opacity(0.4))
            }
        }
        .frame(width: 76)
        .padding(.vertical, 10)
        .padding(.horizontal, 6)
        .background {
            // iOS 26 Liquid Glass card
            RoundedRectangle(cornerRadius: 18)
                .fill(isCurrent ? player.color.opacity(0.18) : .clear)
                .glassEffect(in: RoundedRectangle(cornerRadius: 18))
                .overlay(
                    RoundedRectangle(cornerRadius: 18)
                        .stroke(
                            isCurrent ? player.color.opacity(0.5) : .white.opacity(0.10),
                            lineWidth: isCurrent ? 2 : 1
                        )
                )
        }
    }
}

// MARK: - Message Banner (iOS 26 glass)
struct MessageBanner: View {
    let message: String
    let result: MoveResult

    var tintColor: Color {
        switch result {
        case .snake:    return .red
        case .ladder:   return .green
        case .win:      return .yellow
        case .overshoot: return .orange
        default:        return .white
        }
    }

    var icon: String {
        switch result {
        case .snake:    return "🐍"
        case .ladder:   return "🪜"
        case .win:      return "🏆"
        case .overshoot: return "🔄"
        default:        return "📍"
        }
    }

    var body: some View {
        HStack(spacing: 10) {
            Text(icon)
                .font(.system(size: 20))

            Text(message)
                .font(.system(size: 13, weight: .semibold, design: .rounded))
                .foregroundStyle(.white)
                .multilineTextAlignment(.leading)
                .lineLimit(2)

            Spacer()
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 11)
        .background {
            // iOS 26 tinted glass
            RoundedRectangle(cornerRadius: 16)
                .fill(tintColor.opacity(0.15))
                .glassEffect(in: RoundedRectangle(cornerRadius: 16))
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(tintColor.opacity(0.35), lineWidth: 1.2)
                )
        }
        .shadow(color: tintColor.opacity(0.25), radius: 10)
    }
}

// MARK: - Legend Pill
struct LegendView: View {
    var body: some View {
        HStack(spacing: 22) {
            HStack(spacing: 5) {
                Text("🐍")
                Text("Saap = Neeche")
            }
            HStack(spacing: 5) {
                Text("🪜")
                Text("Seedhi = Upar")
            }
        }
        .font(.system(size: 11, weight: .medium, design: .rounded))
        .foregroundStyle(.white.opacity(0.55))
        .padding(.horizontal, 18)
        .padding(.vertical, 8)
        .background {
            Capsule()
                .glassEffect(in: Capsule())
                .overlay(Capsule().stroke(.white.opacity(0.12), lineWidth: 1))
        }
    }
}

// MARK: - Confetti
struct ConfettiView: View {
    @State private var particles: [ConfettiParticle] = []

    struct ConfettiParticle: Identifiable {
        let id = UUID()
        var x: CGFloat
        var y: CGFloat
        var color: Color
        var rotation: Double
        var size: CGFloat
        var opacity: Double
    }

    let colors: [Color] = [.red,.cyan,.yellow,.purple,.green,.orange,.pink,.mint]

    var body: some View {
        ZStack {
            ForEach(particles) { p in
                RoundedRectangle(cornerRadius: 2)
                    .fill(p.color)
                    .frame(width: p.size, height: p.size * 0.5)
                    .rotationEffect(.degrees(p.rotation))
                    .position(x: p.x, y: p.y)
                    .opacity(p.opacity)
            }
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
        .onAppear { spawnConfetti() }
    }

    func spawnConfetti() {
        let count = 60
        particles = (0..<count).map { _ in
            ConfettiParticle(
                x: CGFloat.random(in: 0...400),
                y: -20,
                color: colors.randomElement()!,
                rotation: Double.random(in: 0...360),
                size: CGFloat.random(in: 6...14),
                opacity: 1
            )
        }
        withAnimation(.easeOut(duration: 2.5)) {
            for i in particles.indices {
                particles[i].y       = CGFloat.random(in: 400...900)
                particles[i].x      += CGFloat.random(in: -80...80)
                particles[i].rotation += Double.random(in: 180...540)
                particles[i].opacity  = 0
            }
        }
    }
}
