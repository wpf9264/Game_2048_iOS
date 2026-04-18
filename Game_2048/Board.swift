//
//  Board.swift
//  Game_2048
//

import Foundation

/// 4×4 棋盘，内部为 **16 个槽位的一维数组**（行主序）。
///
/// 下标约定：`index = row * 4 + col`，`row`、`col` 均为 0…3；`(0,0)` 为左上角，与常见 UI 坐标一致。
struct Board: Equatable, Sendable {
    static let size: Int = 4
    static let cellCount: Int = size * size

    /// 每个元素为 `nil` 表示空槽，否则为 2 的幂（游戏中为 2、4、8…）。
    var cells: [Int?]

    init(cells: [Int?]) {
        precondition(cells.count == Self.cellCount, "Board must have exactly \(Self.cellCount) cells")
        self.cells = cells
    }

    /// 全空棋盘。
    init() {
        self.cells = Array(repeating: nil, count: Self.cellCount)
    }

    // MARK: - 线性下标 ↔ 行列

    /// 行、列（0…3）转为行主序下标。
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
