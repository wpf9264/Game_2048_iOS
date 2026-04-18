//
//  Game_2048Tests.swift
//  Game_2048Tests
//
//  Swift Testing：`@Test` + `#expect`；`@testable` 以测试 internal 符号。
//

import Testing
@testable import Game_2048

struct Game_2048Tests {

    @Test func boardLinearIndexRoundTrip() {
        let board = Board()
        for row in 0..<Board.size {
            for col in 0..<Board.size {
                let linear = Board.index(row: row, col: col)
                #expect(board.row(of: linear) == row)
                #expect(board.column(of: linear) == col)
            }
        }
    }

    /// 行主序：第 1 行第 2 列 → 下标 6。
    @Test func boardSubscriptMatchesRowMajorCells() {
        var board = Board()
        board[1, 2] = 8
        #expect(board.cells[6] == 8)
        #expect(board[1, 2] == 8)
    }

    @Test func directionIsIterable() {
        #expect(Direction.allCases.count == 4)
    }

    // MARK: - LineMerge

    @Test func mergeTowardStart_basicPairs() {
        let (a, s1) = LineMerge.mergeTowardStart([2, 2, nil, nil])
        #expect(a == [4, nil, nil, nil])
        #expect(s1 == 4)

        let (b, s2) = LineMerge.mergeTowardStart([2, 2, 2, 2])
        #expect(b == [4, 4, nil, nil])
        #expect(s2 == 8)
    }

    @Test func mergeTowardStart_eachTileMergesAtMostOnce() {
        let (line, score) = LineMerge.mergeTowardStart([2, 2, 2, nil])
        #expect(line == [4, 2, nil, nil])
        #expect(score == 4)
    }

    // MARK: - GameEngine.move

    @Test func moveLeft_mergesFirstRow() {
        var b = Board()
        b[0, 0] = 2
        b[0, 1] = 2
        let (out, score, moved) = GameEngine.move(b, direction: .left)
        #expect(moved)
        #expect(score == 4)
        #expect(out[0, 0] == 4)
        #expect(out[0, 1] == nil)
    }

    @Test func moveNoChange_whenImpossible() {
        let b = Board(cells: [
            2, 4, 8, 16,
            4, 8, 16, 2,
            8, 16, 2, 4,
            16, 2, 4, 8,
        ].map { Optional($0) })
        for d in Direction.allCases {
            let (_, _, moved) = GameEngine.move(b, direction: d)
            #expect(!moved)
        }
    }

    // MARK: - GameEngine game state

    @Test func isGameOver_fullAndStuck() {
        let b = Board(cells: [
            2, 4, 8, 16,
            4, 8, 16, 2,
            8, 16, 2, 4,
            16, 2, 4, 8,
        ].map { Optional($0) })
        #expect(GameEngine.isGameOver(b))
    }

    @Test func isGameOver_falseWhenEmptyExists() {
        #expect(!GameEngine.isGameOver(Board()))
    }

    @Test func hasReached2048() {
        var b = Board()
        b[0, 0] = 2048
        #expect(GameEngine.hasReached2048(b))
        b[0, 0] = 1024
        #expect(!GameEngine.hasReached2048(b))
    }

    @Test func spawnRandomTile_fillsAnEmptyCell() {
        var b = Board()
        for i in 0..<15 {
            b.cells[i] = 2
        }
        var rng = SplitMix64(seed: 42)
        let (after, spawned) = GameEngine.spawnRandomTile(b, rng: &rng)
        #expect(spawned)
        #expect(after.cells.filter { $0 == nil }.isEmpty)
        #expect(after.cells.compactMap { $0 }.count == 16)
    }
}

/// 可复现随机序列（用于测试 `spawnRandomTile`）；非密码学用途。
private struct SplitMix64: RandomNumberGenerator {
    private var state: UInt64
    init(seed: UInt64) { self.state = seed }

    mutating func next() -> UInt64 {
        state &+= 0x9E3779B97F4A7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58476D1CE4E5B9
        z = (z ^ (z >> 27)) &* 0x94D049BB133111EB
        return z ^ (z >> 31)
    }
}

