//
//  Board.swift
//  Game_2048
//
//  4×4 棋盘状态；纯数据，合并/移动规则在 GameEngine。
//

import Foundation

/// 行主序一维数组 16 格；`(row,col)` 与 `cells[row*4+col]` 对应，(0,0) 为左上。
struct Board: Equatable, Sendable {
    static let size: Int = 4
    static let cellCount: Int = size * size

    /// `nil` 为空格；非空为盘面数字（2 的幂）。
    var cells: [Int?]

    init(cells: [Int?]) {
        precondition(cells.count == Self.cellCount, "Board must have exactly \(Self.cellCount) cells")
        self.cells = cells
    }

    init() {
        self.cells = Array(repeating: nil, count: Self.cellCount)
    }

    // MARK: - 线性下标 ↔ 行列

    static func index(row: Int, col: Int) -> Int {
        precondition((0..<size).contains(row), "row out of range")
        precondition((0..<size).contains(col), "col out of range")
        return row * size + col
    }

    func row(of linearIndex: Int) -> Int {
        precondition((0..<Self.cellCount).contains(linearIndex), "linear index out of range")
        return linearIndex / Self.size
    }

    func column(of linearIndex: Int) -> Int {
        precondition((0..<Self.cellCount).contains(linearIndex), "linear index out of range")
        return linearIndex % Self.size
    }

    // MARK: - 二维下标

    subscript(row: Int, col: Int) -> Int? {
        get { cells[Self.index(row: row, col: col)] }
        set { cells[Self.index(row: row, col: col)] = newValue }
    }
}
