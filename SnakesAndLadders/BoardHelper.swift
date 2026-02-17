import SwiftUI

// MARK: - Board Layout Helper
struct BoardHelper {

    /// Square (1-100) → (row 0=top … 9=bottom, col 0-9)
    static func rowCol(for square: Int) -> (row: Int, col: Int) {
        guard (1...100).contains(square) else { return (0,0) }
        let idx          = square - 1
        let rowFromBottom = idx / 10
        let colInRow      = idx % 10
        let row           = 9 - rowFromBottom
        let col           = rowFromBottom % 2 == 0 ? colInRow : 9 - colInRow
        return (row, col)
    }

    static func square(row: Int, col: Int) -> Int {
        let rfb = 9 - row
        return rfb % 2 == 0 ? rfb * 10 + col + 1 : rfb * 10 + (9 - col) + 1
    }

    static func center(for square: Int, cellSize: CGFloat) -> CGPoint {
        let (r, c) = rowCol(for: square)
        return CGPoint(x: CGFloat(c) * cellSize + cellSize/2,
                       y: CGFloat(r) * cellSize + cellSize/2)
    }

    // MARK: - iOS 26 Tile Colors (richer, saturated)
    static func cellColor(row: Int, col: Int) -> Color {
        let palette: [[Color]] = [
            [.tile5,.tile1,.tile3,.tile5,.tile2,.tile4,.tile1,.tile3,.tile5,.tile2],
            [.tile2,.tile4,.tile1,.tile3,.tile5,.tile2,.tile4,.tile1,.tile3,.tile4],
            [.tile4,.tile2,.tile5,.tile1,.tile3,.tile5,.tile2,.tile4,.tile1,.tile3],
            [.tile3,.tile5,.tile2,.tile4,.tile1,.tile3,.tile5,.tile2,.tile4,.tile1],
            [.tile1,.tile3,.tile4,.tile2,.tile5,.tile1,.tile3,.tile5,.tile2,.tile4],
            [.tile5,.tile1,.tile3,.tile4,.tile2,.tile4,.tile1,.tile3,.tile5,.tile2],
            [.tile2,.tile4,.tile5,.tile1,.tile4,.tile2,.tile5,.tile1,.tile3,.tile5],
            [.tile4,.tile2,.tile1,.tile5,.tile3,.tile5,.tile2,.tile4,.tile1,.tile3],
            [.tile3,.tile5,.tile4,.tile2,.tile1,.tile3,.tile4,.tile2,.tile5,.tile1],
            [.tile1,.tile3,.tile2,.tile4,.tile5,.tile1,.tile3,.tile4,.tile2,.tile5],
        ]
        return palette[row][col]
    }

    // MARK: - Snake / Ladder data
    static let snakePaths: [(head: Int, tail: Int)] = [
        (99,21),(91,68),(87,24),(74,53),(64,18),(62,19),(56,9),(49,11),(47,26),(35,8),(28,5)
    ]
    static let ladderPaths: [(bottom: Int, top: Int)] = [
        (4,14),(9,31),(20,38),(28,84),(40,59),(51,67),(63,81),(71,91),(80,99)
    ]
}

// MARK: - iOS 26 Tile Color Tokens
extension Color {
    // Board tiles
    static let tile1 = Color(red: 0.10, green: 0.20, blue: 0.32)  // Deep Navy
    static let tile2 = Color(red: 0.04, green: 0.35, blue: 0.32)  // Dark Teal
    static let tile3 = Color(red: 0.08, green: 0.28, blue: 0.12)  // Forest Green
    static let tile4 = Color(red: 0.22, green: 0.12, blue: 0.40)  // Deep Indigo
    static let tile5 = Color(red: 0.16, green: 0.16, blue: 0.20)  // Charcoal

    // UI surface
    static let appBG        = Color(red: 0.04, green: 0.04, blue: 0.08)
    static let cardSurface  = Color(white: 1, opacity: 0.06)
    static let glassBorder  = Color(white: 1, opacity: 0.14)
}
