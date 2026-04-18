//
//  Direction.swift
//  Game_2048
//
//  滑动方向枚举；逻辑层使用，与 Board 坐标约定一致（行向下、列向右）。
//

import Foundation

/// 与 UI 手势对应的四个方向。
enum Direction: CaseIterable, Sendable, Equatable {
    case up
    case down
    case left
    case right
}
