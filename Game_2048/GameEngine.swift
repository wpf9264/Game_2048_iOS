//
//  GameEngine.swift
//  Game_2048
//
//  2048 规则：移动、随机落子、胜负判定；无 UI、无持久化。

import Foundation

// ============ GameEngine 枚举（命名空间） ============
// enum 声明枚举类型
// static 方法可以直接通过 GameEngine.move() 调用，无需创建实例
// 这是一种命名空间模式，类似于其他语言中的工具类或静态类
enum GameEngine {
    /// move 按方向移动一整盘；不自动落子（落子见 `spawnRandomTile`）。
    /// - Parameters:
    ///   - board: 当前棋盘状态
    ///   - direction: 滑动方向
    /// - Returns: 元组 (board: 移动后的新棋盘, scoreDelta: 本次得分, moved: 是否有效移动)
    /// static func 声明静态方法，类似 Java/C# 的 static 方法
    static func move(_ board: Board, direction: Direction) -> (board: Board, scoreDelta: Int, moved: Bool) {
        // var 声明可变变量，let 声明不可变常量
        var next = board
        var scoreDelta = 0
        var moved = false

        // switch 多分支匹配，处理四个方向
        switch direction {
        case .left:
            // 向左移动：遍历每一行
            for r in 0..<board.size {
                // 取出第 r 行的所有值
                let line = (0..<board.size).map { next[r, $0] }
                
                // 调用 LineMerge.mergeTowardStart 将这行向左侧合并
                let (newLine, s) = LineMerge.mergeTowardStart(line)
                
                // 累加本次合并获得的分数
                scoreDelta += s
                
                // 比较合并前后的行，判断是否发生了有效移动
                if newLine != line { moved = true }
                
                // 将合并后的行写回棋盘
                for c in 0..<board.size { next[r, c] = newLine[c] }
            }

        case .right:
            // 向右移动：逻辑与向左类似，但需要先将行反转
            for r in 0..<board.size {
                let line = (0..<board.size).map { next[r, $0] }
                // Array(line.reversed()) 将数组反转
                let reversed = Array(line.reversed())
                // 反转后向"开始"（原来的是向右，现在反向后"开始"在右边）合并
                let (mergedRev, s) = LineMerge.mergeTowardStart(reversed)
                // 合并后再反转回来
                let newLine = Array(mergedRev.reversed())
                scoreDelta += s
                if newLine != line { moved = true }
                for c in 0..<board.size { next[r, c] = newLine[c] }
            }

        case .up:
            // 向上移动：遍历每一列
            for c in 0..<board.size {
                // 取出第 c 列的所有值（行索引在前，列索引在后）
                let line = (0..<board.size).map { next[$0, c] }
                let (newLine, s) = LineMerge.mergeTowardStart(line)
                scoreDelta += s
                if newLine != line { moved = true }
                // 将合并后的列写回棋盘
                for r in 0..<board.size { next[r, c] = newLine[r] }
            }

        case .down:
            // 向下移动：反转列后处理
            for c in 0..<board.size {
                let line = (0..<board.size).map { next[$0, c] }
                let reversed = Array(line.reversed())
                let (mergedRev, s) = LineMerge.mergeTowardStart(reversed)
                let newLine = Array(mergedRev.reversed())
                scoreDelta += s
                if newLine != line { moved = true }
                for r in 0..<board.size { next[r, c] = newLine[r] }
            }
        }

        // 返回元组
        return (next, scoreDelta, moved)
    }

    /// spawnRandomTile 在空格中随机落一子：约 90% 为 2，10% 为 4
    /// - Parameters:
    ///   - board: 当前棋盘
    ///   - rng: inout 随机数生成器，inout 表示参数可以被修改并持久化
    /// - Returns: 元组 (board: 落子后的新棋盘, spawned: 是否成功落子)
    /// inout 类似于 C# 的 ref 参数，但更安全
    static func spawnRandomTile(_ board: Board, rng: inout some RandomNumberGenerator) -> (board: Board, spawned: Bool) {
        // 收集所有空位
        var empties: [Int] = []
        // reserveCapacity 预分配数组容量，提高性能
        empties.reserveCapacity(board.cellCount)
        
        // for i in 0..<board.cellCount where board.cells[i] == nil
        // where 是条件筛选，只处理空格子
        for i in 0..<board.cellCount where board.cells[i] == nil {
            empties.append(i)
        }
        
        // guard-else 是提前退出的模式
        // 如果没有空位，直接返回
        guard !empties.isEmpty else { return (board, false) }

        // 复制棋盘（因为 struct 是值类型，需要显式复制）
        var next = board
        
        // Int.random 从范围内随机选择一个整数
        // using: &rng 传入随机数生成器的引用
        let slot = empties[Int.random(in: 0..<empties.count, using: &rng)]
        
        // Double.random 生成 [0, 1) 范围内的随机浮点数
        // < 0.9 表示 90% 概率生成 2，10% 概率生成 4
        let value = Double.random(in: 0..<1, using: &rng) < 0.9 ? 2 : 4
        
        // 设置该位置的值
        next.cells[slot] = value
        
        return (next, true)
    }

    /// hasReached2048 盘面是否仍可出现 2048（用于首次通关提示）
    /// 出现任意 ≥2048 即视为达成
    /// - Parameter board: 当前棋盘
    /// - Returns: 是否已达成 2048
    static func hasReached2048(_ board: Board) -> Bool {
        // contains 是高阶函数，检查数组是否有满足条件的元素
        // $0 ?? 0 表示如果 $0 是 nil 则使用 0
        // >= 2048 判断是否有大于等于 2048 的方块
        board.cells.contains { ($0 ?? 0) >= 2048 }
    }

    /// isGameOver 无空位且四个方向均不能移动
    /// - Parameter board: 当前棋盘
    /// - Returns: 游戏是否结束
    static func isGameOver(_ board: Board) -> Bool {
        // 首先检查是否还有空位
        // contains(where:) 检查是否有任何元素满足条件
        guard !board.cells.contains(where: { $0 == nil }) else { return false }

        // 遍历四个方向，检查是否还有任何方向可以移动
        // Direction.allCases 是 CaseIterable 协议提供的属性，返回所有枚举值
        for d in Direction.allCases {
            // 如果任意方向可以移动，游戏就没有结束
            let (_, _, moved) = move(board, direction: d)
            if moved { return false }
        }
        
        // 所有方向都不能移动，游戏结束
        return true
    }
}