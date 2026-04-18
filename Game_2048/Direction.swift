//
//  Direction.swift
//  Game_2048
//
//  滑动方向枚举；逻辑层使用，与 Board 坐标约定一致（行向下、列向右）。

import Foundation

// ============ Direction 枚举 ============
// enum 声明枚举类型
// CaseIterable 协议：让 Direction 可以通过 allCases 属性遍历所有值
// Sendable 协议：表示该类型可以安全地在并发环境中传递
// Equatable 协议：让方向可以进行比较
enum Direction: CaseIterable, Sendable, Equatable {
    // case 定义枚举的成员
    // 上下左右四个方向
    case up    // 上：行索引减小
    case down  // 下：行索引增大
    case left  // 左：列索引减小
    case right // 右：列索引增大
    
    // 备注：Board 的坐标约定是
    // - 行(row)向下增长：row=0 在顶部，row=3 在底部
    // - 列(col)向右增长：col=0 在左边，col=3 在右边
}