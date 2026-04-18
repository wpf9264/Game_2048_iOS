//
//  Board.swift
//  Game_2048
//
//  棋盘状态；纯数据，支持动态大小，合并/移动规则在 GameEngine。

import Foundation

// ============ Board 结构体 ============
// Board 是一个可变大小的棋盘数据结构，使用行主序一维数组存储
// Equatable 协议：让 Board 可以使用 == 和 != 进行相等比较
// Sendable 协议：表示该类型可以安全地在并发环境中传递（Swift 并发支持）
struct Board: Equatable, Sendable {
    // 实例属性：棋盘尺寸（默认 4x4）
    let size: Int
    // 实例属性：总格子数（size * size）
    let cellCount: Int

    // cells 数组：一维数组存储格子的值
    // [Int?] 表示数组元素是可选的 Int
    // nil 表示空格，非 nil 表示该位置有数字（2 的幂）
    var cells: [Int?]

    // ============ 初始化方法 ============
    // 带 size 参数的构造器：创建指定大小的空棋盘
    // size: Int 棋盘尺寸，默认为 4
    init(size: Int = 4) {
        self.size = size
        self.cellCount = size * size
        // Array(repeating: nil, count: cellCount) 创建指定数量的 nil 元素
        self.cells = Array(repeating: nil, count: cellCount)
    }

    // 带 size 和 cells 参数的构造器：创建指定大小和初始值的棋盘
    // size: Int 棋盘尺寸
    // cells: [Int?] 初始格子值数组
    init(size: Int, cells: [Int?]) {
        self.size = size
        self.cellCount = size * size
        // 断言检查 cells 数组长度是否正确
        precondition(cells.count == cellCount, "Board must have exactly \(cellCount) cells")
        self.cells = cells
    }

    // MARK: - 线性下标 ↔ 行列转换
    // MARK: 是代码组织注释，类似于 // ========

    // 实例方法：通过行列计算一维数组下标
    // 公式：index = row * size + col
    // 例如：(1, 2, size=4) → 1 * 4 + 2 = 6
    func index(row: Int, col: Int) -> Int {
        // 断言检查边界
        precondition((0..<size).contains(row), "row out of range")
        precondition((0..<size).contains(col), "col out of range")
        return row * size + col
    }

    // 实例方法：通过一维下标计算行号
    // 公式：row = index / size
    func row(of linearIndex: Int) -> Int {
        precondition((0..<cellCount).contains(linearIndex), "linear index out of range")
        return linearIndex / size
    }

    // 实例方法：通过一维下标计算列号
    // 公式：col = index % size
    func column(of linearIndex: Int) -> Int {
        precondition((0..<cellCount).contains(linearIndex), "linear index out of range")
        return linearIndex % size
    }

    // MARK: - 二维下标访问
    // subscripts 允许使用 board[row, col] 的语法访问数据
    // 类似于 C# 的索引器或 Python 的 __getitem__/__setitem__

    // subscript 的 get 访问器：读取 board[row, col]
    subscript(row: Int, col: Int) -> Int? {
        get {
            // 调用实例方法计算下标，返回对应位置的值
            cells[index(row: row, col: col)]
        }
        set {
            // 赋值 board[row, col] = value 时调用
            // newValue 是 subscript 自动提供的隐式参数
            cells[index(row: row, col: col)] = newValue
        }
    }
}