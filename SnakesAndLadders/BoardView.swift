import SwiftUI

// MARK: - Board View
struct BoardView: View {
    var game: GameModel

    var body: some View {
        GeometryReader { geo in
            let size     = min(geo.size.width, geo.size.height)
            let cellSize = size / 10

            ZStack {
                // ── Grid ──────────────────────────────────────────────
                ForEach(0..<10, id: \.self) { row in
                    ForEach(0..<10, id: \.self) { col in
                        CellView(
                            square:   BoardHelper.square(row: row, col: col),
                            row: row, col: col,
                            cellSize: cellSize
                        )
                        .position(
                            x: CGFloat(col) * cellSize + cellSize / 2,
                            y: CGFloat(row) * cellSize + cellSize / 2
                        )
                    }
                }

                // ── Ladders (draw first, snakes on top) ───────────────
                ForEach(0..<BoardHelper.ladderPaths.count, id: \.self) { i in
                    let lp = BoardHelper.ladderPaths[i]
                    LadderShape(
                        fromSquare: lp.bottom,
                        toSquare:   lp.top,
                        cellSize:   cellSize
                    )
                    .stroke(ladderColors[i % ladderColors.count], style: StrokeStyle(lineWidth: cellSize * 0.055, lineCap: .round, lineJoin: .round))
                }

                // ── Snakes ────────────────────────────────────────────
                ForEach(0..<BoardHelper.snakePaths.count, id: \.self) { i in
                    let sp = BoardHelper.snakePaths[i]
                    SnakeShape(
                        headSquare: sp.head,
                        tailSquare: sp.tail,
                        cellSize:   cellSize,
                        colorIndex: i
                    )
                }

                // ── Player Tokens ─────────────────────────────────────
                ForEach(game.players) { player in
                    if player.position > 0 {
                        let center = BoardHelper.center(for: player.position, cellSize: cellSize)
                        let off    = tokenOffset(id: player.id, total: game.players.count)

                        TokenView(
                            player: player,
                            isCurrent: game.currentPlayerIndex == player.id && game.phase == .playing
                        )
                        .position(x: center.x + off.x, y: center.y + off.y)
                        .animation(.interpolatingSpring(stiffness: 260, damping: 24),
                                   value: player.position)
                        .zIndex(game.currentPlayerIndex == player.id ? 20 : 10)
                    }
                }
            }
            .frame(width: size, height: size)
        }
        .aspectRatio(1, contentMode: .fit)
    }

    func tokenOffset(id: Int, total: Int) -> CGPoint {
        let sets: [[CGPoint]] = [
            [.zero],
            [CGPoint(x:-5,y:-5), CGPoint(x:5,y:5)],
            [CGPoint(x:-6,y:-6), CGPoint(x:6,y:-6), CGPoint(x:0,y:6)],
            [CGPoint(x:-6,y:-6), CGPoint(x:6,y:-6), CGPoint(x:-6,y:6), CGPoint(x:6,y:6)]
        ]
        let s = sets[min(total-1, 3)]
        return s[min(id, s.count-1)]
    }

    let ladderColors: [Color] = [
        Color(red:0.4,green:0.9,blue:0.75), Color(red:0.5,green:0.8,blue:1.0),
        Color(red:0.9,green:0.85,blue:0.4), Color(red:0.75,green:0.55,blue:1.0),
        Color(red:0.45,green:0.85,blue:0.5), Color(red:1.0,green:0.7,blue:0.4),
        Color(red:0.5,green:0.9,blue:0.9),  Color(red:0.95,green:0.65,blue:0.9),
        Color(red:0.65,green:0.95,blue:0.5)
    ]
}

// MARK: - Cell View
struct CellView: View {
    let square: Int
    let row: Int
    let col: Int
    let cellSize: CGFloat

    var body: some View {
        ZStack {
            Rectangle()
                .fill(BoardHelper.cellColor(row: row, col: col))
                .frame(width: cellSize, height: cellSize)
                .overlay(Rectangle().stroke(.black.opacity(0.25), lineWidth: 0.5))

            // Number label
            VStack {
                HStack {
                    Spacer()
                    Text("\(square)")
                        .font(.system(size: max(7, cellSize * 0.20), weight: .heavy, design: .rounded))
                        .foregroundStyle(.white.opacity(0.85))
                        .shadow(color: .black.opacity(0.6), radius: 1)
                        .padding(2)
                }
                Spacer()
            }
            .frame(width: cellSize, height: cellSize)

            // Win square
            if square == 100 {
                Text("🏆")
                    .font(.system(size: cellSize * 0.38))
                    .shadow(color: .yellow.opacity(0.8), radius: 4)
            }

            // Start square
            if square == 1 {
                Text("▶")
                    .font(.system(size: cellSize * 0.28))
                    .foregroundStyle(.white.opacity(0.6))
            }
        }
        .frame(width: cellSize, height: cellSize)
    }
}

// MARK: - Snake Shape (Canvas for performance)
struct SnakeShape: View {
    let headSquare: Int
    let tailSquare: Int
    let cellSize: CGFloat
    let colorIndex: Int

    let colors: [Color] = [
        Color(red:1,green:0.38,blue:0.38), Color(red:0.72,green:0.38,blue:1),
        Color(red:1,green:0.65,blue:0.25), Color(red:0.35,green:0.88,blue:0.4),
        Color(red:1,green:0.42,blue:0.72), Color(red:0.35,green:0.9,blue:0.95),
        Color(red:0.95,green:0.48,blue:0.28), Color(red:0.75,green:0.95,blue:0.38),
        Color(red:0.95,green:0.38,blue:0.62), Color(red:0.48,green:0.72,blue:1.0),
        Color(red:1,green:0.88,blue:0.28)
    ]

    var body: some View {
        let head = BoardHelper.center(for: headSquare, cellSize: cellSize)
        let tail = BoardHelper.center(for: tailSquare, cellSize: cellSize)
        let col  = colors[colorIndex % colors.count]

        Canvas { ctx, _ in
            let dx  = tail.x - head.x
            let dy  = tail.y - head.y
            let cp1 = CGPoint(x: head.x + dx * 0.25 + dy * 0.28,
                              y: head.y + dy * 0.25 - dx * 0.28)
            let cp2 = CGPoint(x: tail.x - dx * 0.25 + dy * 0.28,
                              y: tail.y - dy * 0.25 - dx * 0.28)

            // Body shadow
            var shadow = Path()
            shadow.move(to: CGPoint(x: head.x+2, y: head.y+2))
            shadow.addCurve(to: CGPoint(x: tail.x+2, y: tail.y+2),
                            control1: CGPoint(x: cp1.x+2, y: cp1.y+2),
                            control2: CGPoint(x: cp2.x+2, y: cp2.y+2))
            ctx.stroke(shadow, with: .color(.black.opacity(0.30)),
                       style: StrokeStyle(lineWidth: cellSize * 0.26, lineCap: .round))

            // Body
            var body = Path()
            body.move(to: head)
            body.addCurve(to: tail, control1: cp1, control2: cp2)
            ctx.stroke(body, with: .color(col.opacity(0.88)),
                       style: StrokeStyle(lineWidth: cellSize * 0.24, lineCap: .round))

            // Scale dashes
            ctx.stroke(body, with: .color(col.opacity(0.38)),
                       style: StrokeStyle(lineWidth: cellSize * 0.09, lineCap: .round,
                                          dash: [cellSize * 0.18, cellSize * 0.14]))

            // Highlight stripe
            ctx.stroke(body, with: .color(.white.opacity(0.12)),
                       style: StrokeStyle(lineWidth: cellSize * 0.07, lineCap: .round))

            // Head circle
            let hr = cellSize * 0.16
            let headRect = CGRect(x: head.x - hr, y: head.y - hr, width: hr*2, height: hr*2)
            ctx.fill(Path(ellipseIn: headRect), with: .color(col))
            ctx.stroke(Path(ellipseIn: headRect), with: .color(.white.opacity(0.5)), lineWidth: 1.5)

            // Eyes
            let ang = atan2(tail.y - head.y, tail.x - head.x) + .pi / 2
            let eo: CGFloat = cellSize * 0.065
            let es: CGFloat = cellSize * 0.065
            for sign: CGFloat in [-1, 1] {
                let ex = head.x + cos(ang) * eo * sign
                let ey = head.y + sin(ang) * eo * sign
                let er = CGRect(x: ex - es/2, y: ey - es/2, width: es, height: es)
                ctx.fill(Path(ellipseIn: er), with: .color(.white))
                let pr = CGRect(x: ex - es*0.3, y: ey - es*0.3, width: es*0.6, height: es*0.6)
                ctx.fill(Path(ellipseIn: pr), with: .color(.black))
            }
        }
    }
}

// MARK: - Ladder Shape (Path for stroke styling)
struct LadderShape: Shape {
    let fromSquare: Int   // bottom
    let toSquare: Int     // top
    let cellSize: CGFloat

    func path(in rect: CGRect) -> Path {
        let bot = BoardHelper.center(for: fromSquare, cellSize: cellSize)
        let top = BoardHelper.center(for: toSquare, cellSize: cellSize)

        let dx  = top.x - bot.x
        let dy  = top.y - bot.y
        let len = sqrt(dx*dx + dy*dy)
        let ang = atan2(dy, dx)
        let perp: CGFloat = cellSize * 0.095
        let px  = -sin(ang) * perp
        let py  =  cos(ang) * perp

        var p = Path()

        // Left rail
        p.move(to: CGPoint(x: bot.x + px, y: bot.y + py))
        p.addLine(to: CGPoint(x: top.x + px, y: top.y + py))
        // Right rail
        p.move(to: CGPoint(x: bot.x - px, y: bot.y - py))
        p.addLine(to: CGPoint(x: top.x - px, y: top.y - py))

        // Rungs
        let rungs = max(2, Int(len / (cellSize * 0.38)))
        for i in 0...rungs {
            let t  = CGFloat(i) / CGFloat(rungs)
            let cx = bot.x + dx * t
            let cy = bot.y + dy * t
            p.move(to: CGPoint(x: cx + px, y: cy + py))
            p.addLine(to: CGPoint(x: cx - px, y: cy - py))
        }
        return p
    }
}

// MARK: - Token View (iOS 26 style with glass ring)
struct TokenView: View {
    let player: Player
    let isCurrent: Bool

    var body: some View {
        ZStack {
            // Glow halo
            if isCurrent {
                Circle()
                    .fill(player.color.opacity(0.35))
                    .frame(width: 30, height: 30)
                    .blur(radius: 7)

                // iOS 26 glass ring around active token
                Circle()
                    .strokeBorder(player.color.opacity(0.7), lineWidth: 2.5)
                    .frame(width: 28, height: 28)
            }

            // Token body
            Circle()
                .fill(
                    RadialGradient(
                        colors: [player.color.opacity(0.9), player.color.opacity(0.6)],
                        center: .init(x: 0.35, y: 0.25),
                        startRadius: 0,
                        endRadius: 12
                    )
                )
                .frame(width: 18, height: 18)
                .overlay(Circle().stroke(.white.opacity(0.75), lineWidth: 1.5))
                .shadow(color: player.color.opacity(0.65), radius: 5)

            // Initial
            Text(String(player.name.prefix(1)))
                .font(.system(size: 8, weight: .black, design: .rounded))
                .foregroundStyle(.white)
        }
        .scaleEffect(isCurrent ? 1.22 : 1.0)
        .animation(.spring(response: 0.35, dampingFraction: 0.6), value: isCurrent)
    }
}

#Preview {
    let g = GameModel()
    g.setupGame(playerCount: 4)
    g.players[0].position = 15
    g.players[1].position = 30
    return BoardView(game: g)
        .padding(8)
        .background(Color.appBG)
}
