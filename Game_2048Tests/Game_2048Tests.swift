//
//  Game_2048Tests.swift
//  Game_2048Tests
//
//  Created by   三木 on 2026/4/18.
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
