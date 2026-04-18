//
//  Game_2048Tests.swift
//  Game_2048Tests
//
//  Swift Testing：`@Test` + `#expect`；`@testable` 以测试 internal 符号。

import Testing
// @testable 修饰符允许访问被测试模块的 internal 成员
// 类似于 Python 的 __all__ 或 Java 的 default (package-private) 访问
@testable import Game_2048

// ============ Game_2048Tests 结构体 ============
// Swift Testing 框架的测试结构体
// 类似于 XCTest 的 XCTestCase，但使用更现代的 Swift Testing 语法
struct Game_2048Tests {

    // @Test 修饰符标记测试方法，类似于 JUnit 的 @Test 或 pytest 的 def test_xxx
    @Test func boardLinearIndexRoundTrip() {
        let board = Board()
        // 遍历棋盘的每个位置
        for row in 0..<Board.size {
            for col in 0..<Board.size {
                // 行列索引转线性索引
                let linear = Board.index(row: row, col: col)
                // #expect 是 Swift Testing 的断言宏，类似于 XCTAssert
                // 验证线性索引转回行列后与原值相等
                #expect(board.row(of: linear) == row)
                #expect(board.column(of: linear) == col)
            }
        }
    }

    /// 行主序：第 1 行第 2 列 → 下标 6。
    /// 文档注释 /// 用于为测试方法添加说明
    @Test func boardSubscriptMatchesRowMajorCells() {
        var board = Board()
        // 设置 board[1, 2] = 8
        // 行主序：1 * 4 + 2 = 6
        board[1, 2] = 8
        // 验证 cells[6] 是同一个位置
        #expect(board.cells[6] == 8)
        // 验证下标访问器正确
        #expect(board[1, 2] == 8)
    }

    // 验证 Direction 遵循 CaseIterable 协议
    @Test func directionIsIterable() {
        // Direction.allCases 返回所有枚举值
        #expect(Direction.allCases.count == 4)
    }

    // MARK: - LineMerge 测试组

    // 测试基本的配对合并
    @Test func mergeTowardStart_basicPairs() {
        // [2, 2, nil, nil] 向起点合并：两个 2 合并成 4
        let (a, s1) = LineMerge.mergeTowardStart([2, 2, nil, nil])
        #expect(a == [4, nil, nil, nil])
        #expect(s1 == 4)

        // [2, 2, 2, 2] 向起点合并：两对 2 分别合并成 4
        let (b, s2) = LineMerge.mergeTowardStart([2, 2, 2, 2])
        #expect(b == [4, 4, nil, nil])
        #expect(s2 == 8)
    }

    // 测试每个方块最多合并一次（2048 核心规则）
    @Test func mergeTowardStart_eachTileMergesAtMostOnce() {
        // [2, 2, 2, nil] 向左合并
        // 第一步：前两个 2 合并成 4（位置 0）
        // 第二步：剩下的 2 移到位置 1（不是和 4 合并）
        // 结果：[4, 2, nil, nil]，不是 [nil, 4, nil, nil]
        let (line, score) = LineMerge.mergeTowardStart([2, 2, 2, nil])
        #expect(line == [4, 2, nil, nil])
        #expect(score == 4)
    }

    // MARK: - GameEngine.move 测试组

    // 测试向左移动合并第一行
    @Test func moveLeft_mergesFirstRow() {
        var b = Board()
        // 设置 b[0, 0] = 2, b[0, 1] = 2
        b[0, 0] = 2
        b[0, 1] = 2
        // 向左移动
        let (out, score, moved) = GameEngine.move(b, direction: .left)
        // 验证发生了移动
        #expect(moved)
        // 验证得分是 4
        #expect(score == 4)
        // 验证合并后 b[0, 0] = 4
        #expect(out[0, 0] == 4)
        // 验证 b[0, 1] 变为空
        #expect(out[0, 1] == nil)
    }

    // 测试无法移动的情况
    @Test func moveNoChange_whenImpossible() {
        // 创建一个无法移动的棋盘（对角线递增）
        let b = Board(cells: [
            2, 4, 8, 16,
            4, 8, 16, 2,
            8, 16, 2, 4,
            16, 2, 4, 8,
        ].map { Optional($0) })  // map { Optional($0) } 将 Int 转成 Int?
        // 四个方向都不能移动
        for d in Direction.allCases {
            let (_, _, moved) = GameEngine.move(b, direction: d)
            #expect(!moved)  // !moved 表示 moved == false
        }
    }

    // MARK: - GameEngine 游戏状态测试组

    // 测试游戏结束判断：棋盘满且无法移动
    @Test func isGameOver_fullAndStuck() {
        // 使用上面无法移动的棋盘
        let b = Board(cells: [
            2, 4, 8, 16,
            4, 8, 16, 2,
            8, 16, 2, 4,
            16, 2, 4, 8,
        ].map { Optional($0) })
        // 应该判定为游戏结束
        #expect(GameEngine.isGameOver(b))
    }

    // 测试游戏未结束：还有空位
    @Test func isGameOver_falseWhenEmptyExists() {
        // 空棋盘应该不是游戏结束
        #expect(!GameEngine.isGameOver(Board()))
    }

    // 测试是否达到 2048
    @Test func hasReached2048() {
        var b = Board()
        b[0, 0] = 2048
        #expect(GameEngine.hasReached2048(b))
        b[0, 0] = 1024  // 1024 不是 2048
        #expect(!GameEngine.hasReached2048(b))
    }

    // 测试随机落子
    @Test func spawnRandomTile_fillsAnEmptyCell() {
        var b = Board()
        // 设置前 15 个格子为 2，只留最后一个空位
        for i in 0..<15 {
            b.cells[i] = 2
        }
        // SplitMix64 是确定性随机数生成器，用于测试
        var rng = SplitMix64(seed: 42)
        let (after, spawned) = GameEngine.spawnRandomTile(b, rng: &rng)
        // 应该成功生成
        #expect(spawned)
        // 所有格子都应该有值了
        #expect(after.cells.filter { $0 == nil }.isEmpty)
        // 应该有 16 个非空值
        #expect(after.cells.compactMap { $0 }.count == 16)
    }
}

// ============ SplitMix64 随机数生成器 ============
// SplitMix64 是一种确定性随机数生成器，常用于测试
// 相同种子产生相同序列，便于复现测试
/// 可复现随机序列（用于测试 `spawnRandomTile`）；非密码学用途。
private struct SplitMix64: RandomNumberGenerator {
    // UInt64 是 64 位无符号整数
    private var state: UInt64
    
    init(seed: UInt64) { self.state = seed }

    // mutating 修饰符表示该方法会修改结构体的属性
    // 类似于 Python 的 RandomState
    mutating func next() -> UInt64 {
        // SplitMix64 算法
        state &+= 0x9E3779B97F4A7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58476D1CE4E5B9
        z = (z ^ (z >> 27)) &* 0x94D049BB133111EB
        return z ^ (z >> 31)
    }
}