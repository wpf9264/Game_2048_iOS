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

}
