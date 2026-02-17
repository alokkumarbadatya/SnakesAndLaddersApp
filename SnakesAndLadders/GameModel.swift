import SwiftUI
import Observation

// MARK: - Player
struct Player: Identifiable {
    let id: Int
    let name: String
    let color: Color
    let emoji: String
    var position: Int = 0
    var hasWon: Bool = false
    var lastRoll: Int = 0
    var totalMoves: Int = 0
    var snakeBites: Int = 0
    var ladderClimbs: Int = 0
}

// MARK: - Game Phase
enum GamePhase: Equatable {
    case menu
    case playing
    case gameOver
}

// MARK: - Move Result
enum MoveResult: Equatable {
    case idle
    case normal
    case snake(from: Int, to: Int)
    case ladder(from: Int, to: Int)
    case win
    case overshoot
}

// MARK: - GameModel — iOS 26 @Observable
@Observable
@MainActor
final class GameModel {

    // MARK: Snakes: head → tail
    static let snakes: [Int: Int] = [
        99: 21, 91: 68, 87: 24, 74: 53,
        64: 18, 62: 19, 56: 9,  49: 11,
        47: 26, 35: 8,  28: 5
    ]

    // MARK: Ladders: bottom → top
    static let ladders: [Int: Int] = [
        4: 14, 9: 31, 20: 38, 28: 84,
        40: 59, 51: 67, 63: 81, 71: 91, 80: 99
    ]

    // MARK: State
    var players: [Player] = []
    var currentPlayerIndex: Int = 0
    var diceValue: Int = 1
    var phase: GamePhase = .menu
    var isRolling: Bool = false
    var moveResult: MoveResult = .idle
    var message: String = ""
    var isAnimating: Bool = false
    var selectedPlayerCount: Int = 2
    var showConfetti: Bool = false

    // MARK: Computed
    var currentPlayer: Player? {
        guard !players.isEmpty, currentPlayerIndex < players.count else { return nil }
        return players[currentPlayerIndex]
    }

    // MARK: Color / Emoji palette
    let playerColors: [Color] = [
        Color(red: 1.0, green: 0.30, blue: 0.35),   // Vibrant Red
        Color(red: 0.10, green: 0.85, blue: 0.75),  // Electric Teal
        Color(red: 1.0,  green: 0.80, blue: 0.10),  // Gold Yellow
        Color(red: 0.70, green: 0.35, blue: 1.0)    // Electric Purple
    ]
    let playerEmojis  = ["🔴","🟢","🟡","🔵"]
    let playerNames   = ["Player 1","Player 2","Player 3","Player 4"]

    // MARK: - Setup
    func setupGame(playerCount: Int) {
        selectedPlayerCount = playerCount
        players = (0..<playerCount).map { i in
            Player(id: i, name: playerNames[i],
                   color: playerColors[i], emoji: playerEmojis[i])
        }
        currentPlayerIndex = 0
        diceValue           = 1
        phase               = .playing
        isRolling           = false
        isAnimating         = false
        moveResult          = .idle
        showConfetti        = false
        message             = "\(playerNames[0]) ki baari hai! 🎲"
    }

    /// Active animation task — cancel on restart/menu
    private var activeTask: Task<Void, Never>?

    // MARK: - Roll Dice  (no Timer — pure async/await, zero data races)
    func rollDice() {
        guard !isRolling, !isAnimating, phase == .playing else { return }
        guard let current = currentPlayer, !current.hasWon else { return }

        isRolling  = true
        moveResult = .idle
        message    = "Dice roll ho raha hai... 🎲"

        activeTask = Task { [weak self] in
            guard let self else { return }

            // ── 12 frames × 70 ms dice shuffle ──────────────────────
            for _ in 0..<12 {
                guard !Task.isCancelled else { return }
                self.diceValue = Int.random(in: 1...6)
                try? await Task.sleep(for: .milliseconds(70))
            }
            guard !Task.isCancelled else { return }

            let finalRoll  = Int.random(in: 1...6)
            self.diceValue = finalRoll
            self.isRolling = false
            await self.processMove(roll: finalRoll)
        }
    }

    // MARK: - Process Move
    private func processMove(roll: Int) async {
        guard !Task.isCancelled, currentPlayerIndex < players.count else { return }

        players[currentPlayerIndex].lastRoll   = roll
        players[currentPlayerIndex].totalMoves += 1
        let currentPos = players[currentPlayerIndex].position
        let newPos     = currentPos + roll

        if newPos > 100 {
            moveResult  = .overshoot
            message     = "\(players[currentPlayerIndex].name): \(roll) aaya — overshoot! 🔄"
            isAnimating = true
            try? await Task.sleep(for: .milliseconds(1_400))
            guard !Task.isCancelled else { return }
            isAnimating = false
            nextTurn()
            return
        }

        isAnimating = true
        await animateSteps(playerIndex: currentPlayerIndex, from: currentPos, to: newPos)
    }

    // MARK: - Step Animation  (loop replaces repeating Timer)
    private func animateSteps(playerIndex: Int, from: Int, to: Int) async {
        for step in (from + 1)...to {
            guard !Task.isCancelled else { return }
            players[playerIndex].position = step
            try? await Task.sleep(for: .milliseconds(160))
        }
        guard !Task.isCancelled else { return }
        try? await Task.sleep(for: .milliseconds(250))
        await resolvePosition(playerIndex: playerIndex, position: to)
    }

    // MARK: - Resolve Snake / Ladder / Win
    private func resolvePosition(playerIndex: Int, position: Int) async {
        guard !Task.isCancelled else { return }
        let name = players[playerIndex].name

        if position == 100 {
            players[playerIndex].position = 100
            players[playerIndex].hasWon   = true
            moveResult   = .win
            message      = "🎉 \(name) Jeet Gaya! Square 100 pe pahuncha! 🏆"
            isAnimating  = false
            showConfetti = true
            phase        = .gameOver
            return
        }

        if let tail = Self.snakes[position] {
            players[playerIndex].snakeBites += 1
            moveResult = .snake(from: position, to: tail)
            message    = "🐍 Saap ne kaata! \(name): \(position) → \(tail)"
            try? await Task.sleep(for: .milliseconds(600))
            guard !Task.isCancelled else { return }
            players[playerIndex].position = tail
            try? await Task.sleep(for: .milliseconds(800))
            guard !Task.isCancelled else { return }
            isAnimating = false
            nextTurn()

        } else if let top = Self.ladders[position] {
            players[playerIndex].ladderClimbs += 1
            moveResult = .ladder(from: position, to: top)
            message    = "🪜 Seedhi mili! \(name): \(position) → \(top)"
            try? await Task.sleep(for: .milliseconds(600))
            guard !Task.isCancelled else { return }
            players[playerIndex].position = top
            try? await Task.sleep(for: .milliseconds(800))
            guard !Task.isCancelled else { return }
            isAnimating = false
            nextTurn()

        } else {
            moveResult  = .normal
            message     = "\(name) square \(position) pe pahuncha! ✅"
            isAnimating = false
            nextTurn()
        }
    }

    // MARK: - Next Turn
    private func nextTurn() {
        var next    = (currentPlayerIndex + 1) % players.count
        var checked = 0
        while players[next].hasWon && checked < players.count {
            next    = (next + 1) % players.count
            checked += 1
        }
        currentPlayerIndex = next
        let p   = players[next]
        let loc = p.position == 0 ? "start pe" : "square \(p.position) pe"
        message = "\(p.name) ki baari! (\(loc)) 🎲"
    }

    // MARK: - Restart / Menu  (cancel any live task first)
    func restartGame() {
        activeTask?.cancel()
        activeTask = nil
        setupGame(playerCount: selectedPlayerCount)
    }

    func goToMenu() {
        activeTask?.cancel()
        activeTask = nil
        phase   = .menu
        players = []
    }
}
