//
//  LineMerge.swift
//  Game_2048
//
//  单行（或单列抽成一行）的滑动合并；与方向无关，统一为「向线段起点合并」。
//

import Foundation

enum LineMerge {
    /// 将一行向 **下标 0** 侧滑动并合并。
    /// - Returns: 新一行与本次合并产生的得分（合并出的新数字之和）。
    static func mergeTowardStart(_ line: [Int?]) -> (line: [Int?], scoreGained: Int) {
        let lineLength = line.count
        let values = line.compactMap { $0 }
        var merged: [Int] = []
        merged.reserveCapacity(lineLength)
        var scoreGained = 0
        var i = 0
        while i < values.count {
            if i + 1 < values.count, values[i] == values[i + 1] {
                let v = values[i] * 2
                merged.append(v)
                scoreGained += v
                i += 2
            } else {
                merged.append(values[i])
                i += 1
            }
        }
        var out: [Int?] = merged.map { Optional($0) }
        while out.count < lineLength {
            out.append(nil)
        }
        return (out, scoreGained)
    }
}

