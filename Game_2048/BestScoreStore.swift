//
//  BestScoreStore.swift
//  Game_2048
//
//  最佳分持久化（UserDefaults）。

import Foundation

// ============ BestScoreStore 结构体 ============
// 负责最高分和棋盘大小设置的持久化存储
// UserDefaults 是 iOS/macOS 的轻量级键值存储，类似于 Android 的 SharedPreferences
struct BestScoreStore {
    // 存储的键名
    private let bestScoreKey = "game2048.bestScore"
    private let boardSizeKey = "game2048.boardSize"
    
    // UserDefaults.standard 是默认的 UserDefaults 实例
    // 类似于单例模式
    private let defaults = UserDefaults.standard

    // loadBestScore 从持久化存储中加载最高分
    // - Returns: 保存的最高分，如果没有保存过则返回 0
    func loadBestScore() -> Int {
        // defaults.integer(forKey:) 读取整数
        // 如果键不存在，返回 0
        return defaults.integer(forKey: bestScoreKey)
    }

    // saveBestScore 保存最高分到持久化存储
    // - Parameter score: 要保存的分数
    func saveBestScore(_ score: Int) {
        // defaults.set(_:forKey:) 保存键值对
        defaults.set(score, forKey: bestScoreKey)
    }

    // resetBestScore 重置最高分（删除保存的值）
    func resetBestScore() {
        // defaults.removeObject(forKey:) 删除指定键的值
        defaults.removeObject(forKey: bestScoreKey)
    }
    
    // loadBoardSize 从持久化存储中加载棋盘大小
    // - Returns: 保存的棋盘大小，如果没有保存过则返回 4
    func loadBoardSize() -> Int {
        // defaults.integer(forKey:) 读取整数
        // 如果键不存在，返回 4
        return defaults.integer(forKey: boardSizeKey) != 0 ? defaults.integer(forKey: boardSizeKey) : 4
    }
    
    // saveBoardSize 保存棋盘大小到持久化存储
    // - Parameter size: 要保存的棋盘大小
    func saveBoardSize(_ size: Int) {
        // defaults.set(_:forKey:) 保存键值对
        defaults.set(size, forKey: boardSizeKey)
    }
}