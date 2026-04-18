//
//  GameViewModel.swift
//  Game_2048
//
//  游戏状态管理；暴露可观察状态，调用 GameEngine，处理持久化。

import Foundation

// ============ @Observable 宏 ============
// @Observable 是 Swift 5.9+ 新增的宏，类似于 @State
// 自动为类的属性生成绑定的 setter，当属性变化时 SwiftUI 会自动更新视图
// 区别于 @State 用于值类型，@Observable 主要用于引用类型（class）
@Observable
// final 关键字表示该类不能被继承
// 类似于 Java 的 final class 或 Kotlin 的 final class
final class GameViewModel {
    // SystemRandomNumberGenerator 是 Swift 标准库提供的随机数生成器
    // 用于生成游戏中的随机方块
    private let rng = SystemRandomNumberGenerator()
    
    // rngState 保存随机数生成器的状态，用于在游戏过程中保持随机性
    private var rngState = SystemRandomNumberGenerator()

    // BestScoreStore 是用于持久化存储最高分的结构体
    private let bestScoreStore = BestScoreStore()

    // ============ 可观察状态 ============
    // 这些属性会被 SwiftUI 视图观察，当它们变化时视图会自动刷新

    // board: Board 当前的棋盘状态
    // Board 是自定义的结构体，表示游戏板的数据
    var board: Board
    
    // boardSize: Int 棋盘大小，默认为 4
    var boardSize: Int = 4
    
    // score: Int 当前游戏分数
    var score: Int
    
    // bestScore: Int 历史最高分
    var bestScore: Int
    
    // gameOver: Bool 游戏是否结束（无法继续移动）
    var gameOver: Bool
    
    // won: Bool 是否已经达到 2048
    var won: Bool

    // ============ 移动相关状态 ============
    // previousBoard 用于在 UI 中显示滑动动画
    var previousBoard: Board?
    
    // lastDirection 最后一次滑动的方向
    var lastDirection: Direction?

    // ============ 撤销相关状态 ============
    // lastBoard 和 lastScore 用于实现撤销功能
    // 只保存最近一次的状态，所以栈深为 1
    private var lastBoard: Board?
    private var lastScore: Int?

    // ============ init 初始化方法 ============
    init() {
        // 从持久化存储中加载棋盘大小设置
        let loadedBoardSize = bestScoreStore.loadBoardSize()
        // 初始化棋盘为空，大小为 loadedBoardSize
        self.board = Board(size: loadedBoardSize)
        // 初始化棋盘大小
        self.boardSize = loadedBoardSize
        // 初始化分数为 0
        self.score = 0
        // 从持久化存储中加载历史最高分
        self.bestScore = bestScoreStore.loadBestScore()
        // 初始时游戏未结束
        self.gameOver = false
        // 初始时未获胜
        self.won = false

        // 调用 startNewGame 开始新游戏
        startNewGame()
    }
    
    // 设置棋盘大小
    func setBoardSize(_ size: Int) {
        boardSize = size
        bestScoreStore.saveBoardSize(size)
        startNewGame()
    }

    // startNewGame 开始新游戏
    func startNewGame() {
        // 创建一个新的空棋盘，大小为 boardSize
        var newBoard = Board(size: boardSize)

        // 生成两个初始方块
        // var tempRng = rngState 是为了保持随机数生成器的状态一致性
        var tempRng = rngState
        
        // spawnRandomTile 在空位中随机生成一个方块（90% 是 2，10% 是 4）
        // 返回元组：(newBoard, spawned)
        // _ 表示忽略第二个返回值（spawned）
        (newBoard, _) = GameEngine.spawnRandomTile(newBoard, rng: &tempRng)
        (newBoard, _) = GameEngine.spawnRandomTile(newBoard, rng: &tempRng)
        
        // 更新随机数生成器状态
        rngState = tempRng

        // 更新游戏状态
        board = newBoard
        score = 0
        gameOver = false
        won = false
        lastBoard = nil
        lastScore = nil
        previousBoard = nil
        lastDirection = nil
    }

    // move 处理滑动方向
    // direction: Direction 参数是滑动的方向
    func move(direction: Direction) {
        // guard 是 guard-else 语句，类似于 if !condition { return }
        // guard !gameOver 表示如果游戏已结束，则直接返回，不处理滑动
        guard !gameOver else { return }

        // 保存当前状态，用于撤销功能
        // 撤销时可以将 board 和 score 恢复到这些值
        lastBoard = board
        lastScore = score

        // 调用 GameEngine.move 处理游戏逻辑
        // 返回元组：(newBoard, scoreDelta, moved)
        // - newBoard: 移动后的新棋盘
        // - scoreDelta: 本次移动获得的分数
        // - moved: 是否发生了有效移动（如果所有方块都不能移动，moved 为 false）
        let (newBoard, scoreDelta, moved) = GameEngine.move(board, direction: direction)

        // 只有发生了有效移动才继续处理
        if moved {
            // 在新棋盘上生成一个随机方块
            var tempRng = rngState
            let (finalBoard, _) = GameEngine.spawnRandomTile(newBoard, rng: &tempRng)
            rngState = tempRng

            // 保存移动前的状态和方向，用于 UI 动画
            previousBoard = board
            lastDirection = direction

            // 更新棋盘和分数
            board = finalBoard
            score += scoreDelta

            // 如果当前分数超过历史最高分，更新最高分并持久化保存
            if score > bestScore {
                bestScore = score
                bestScoreStore.saveBestScore(score)
            }

            // 检查游戏状态（是否结束、是否获胜）
            checkGameState()
        }
    }

    // undo 撤销最近一次移动
    func undo() {
        // if let 是可选绑定，检查 lastBoard 和 lastScore 是否有值
        if let lastBoard = lastBoard, let lastScore = lastScore {
            // 恢复到之前的状态
            board = lastBoard
            score = lastScore
            // 重置游戏结束和获胜状态
            gameOver = false
            won = false
            // 清除撤销记录
            self.lastBoard = nil
            self.lastScore = nil
        }
    }

    // checkGameState 检查游戏状态
    // 私有方法，只在类内部调用
    private func checkGameState() {
        // GameEngine.isGameOver 检查是否无法继续移动
        gameOver = GameEngine.isGameOver(board)
        // GameEngine.hasReached2048 检查是否达到 2048
        won = GameEngine.hasReached2048(board)
    }
}