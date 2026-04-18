//
//  GameEngine.swift
//  Game_2048
//
//  2048 规则：移动、随机落子、胜负判定；无 UI、无持久化。
//

import Foundation

enum GameEngine {
    /// 按方向移动一整盘；不自动落子（落子见 `spawnRandomTile`）。
    static func move(_ board: Board, direction: Direction) -> (board: Board, scoreDelta: Int, moved: Bool) {
        var next = board
        var scoreDelta = 0
        var moved = false

        switch direction {
        case .left:
            for r in 0..<Board.size {
                let line = (0..<Board.size).map { next[r, $0] }
                let (newLine, s) = LineMerge.mergeTowardStart(line)
                scoreDelta += s
                if newLine != line { moved = true }
                for c in 0..<Board.size { next[r, c] = newLine[c] }
            }
        case .right:
            for r in 0..<Board.size {
                let line = (0..<Board.size).map { next[r, $0] }
                let reversed = Array(line.reversed())
                let (mergedRev, s) = LineMerge.mergeTowardStart(reversed)
                let newLine = Array(mergedRev.reversed())
                scoreDelta += s
                if newLine != line { moved = true }
                for c in 0..<Board.size { next[r, c] = newLine[c] }
            }
        case .up:
            for c in 0..<Board.size {
                let line = (0..<Board.size).map { next[$0, c] }
                let (newLine, s) = LineMerge.mergeTowardStart(line)
                scoreDelta += s
                if newLine != line { moved = true }
                for r in 0..<Board.size { next[r, c] = newLine[r] }
            }
        case .down:
            for c in 0..<Board.size {
                let line = (0..<Board.size).map { next[$0, c] }
                let reversed = Array(line.reversed())
                let (mergedRev, s) = LineMerge.mergeTowardStart(reversed)
                let newLine = Array(mergedRev.reversed())
                scoreDelta += s
                if newLine != line { moved = true }
                for r in 0..<Board.size { next[r, c] = newLine[r] }
            }
        }

        return (next, scoreDelta, moved)
    }

    /// 在空格中随机落一子：约 90% 为 2，10% 为 4。若无空格则返回原盘、`spawned == false`。
    static func spawnRandomTile(_ board: Board, rng: inout some RandomNumberGenerator) -> (board: Board, spawned: Bool) {
        var empties: [Int] = []
        empties.reserveCapacity(Board.cellCount)
        for i in 0..<Board.cellCount where board.cells[i] == nil {
            empties.append(i)
        }
        guard !empties.isEmpty else { return (board, false) }

        var next = board
        let slot = empties[Int.random(in: 0..<empties.count, using: &rng)]
        let value = Double.random(in: 0..<1, using: &rng) < 0.9 ? 2 : 4
        next.cells[slot] = value
        return (next, true)
    }

    /// 盘面是否仍可出现 2048（用于首次通关提示）；出现任意 ≥2048 即视为达成。
    static func hasReached2048(_ board: Board) -> Bool {
        board.cells.contains { ($0 ?? 0) >= 2048 }
    }

    /// 无空位且四个方向均不能移动。
    static func isGameOver(_ board: Board) -> Bool {
        guard !board.cells.contains(where: { $0 == nil }) else { return false }
        for d in Direction.allCases {
            let (_, _, moved) = move(board, direction: d)
            if moved { return false }
        }
        return true
    }
}
