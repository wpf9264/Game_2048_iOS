//
//  Direction.swift
//  Game_2048
//

import Foundation

/// 玩家滑动方向；与 `Board` 的行列约定一致（行 0 在上方，列 0 在左侧）。
enum Direction: CaseIterable, Sendable, Equatable {
    case up
    case down
    case left
    case right
}
