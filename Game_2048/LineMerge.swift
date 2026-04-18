//
//  LineMerge.swift
//  Game_2048
//
//  单行（或单列抽成一行）的滑动合并；与方向无关，统一为「向线段起点合并」。

import Foundation

// ============ LineMerge 枚举（命名空间） ============
// 负责处理一行数字的合并逻辑
// 核心思想：将任意方向的滑动转换为"向起点合并"的统一问题
// 例如：向左滑 = 向左起点合并，向右滑 = 向右起点合并（反转后处理）
enum LineMerge {
    /// mergeTowardStart 将一行向**下标 0**侧滑动并合并
    /// - Parameter line: 输入的一行 [Int?]
    /// - Returns: 元组 (line: 合并后的新行, scoreGained: 本次合并获得的分数)
    /// 长度与输入相同，不足的用 nil 填充
    static func mergeTowardStart(_ line: [Int?]) -> (line: [Int?], scoreGained: Int) {
        // 断言检查输入长度
        precondition(!line.isEmpty)

        // compactMap 过滤掉 nil 值，只保留有数字的位置
        // 例如 [2, nil, 2, nil] -> [2, 2]
        let values = line.compactMap { $0 }

        // merged 存储合并后的数字序列
        var merged: [Int] = []
        // reserveCapacity 预分配容量，提高性能
        merged.reserveCapacity(line.count)
        
        // scoreGained 累加本次合并获得的分数
        var scoreGained = 0
        
        // i 是遍历 values 的索引
        var i = 0
        // while 循环，类似于其他语言的 while 语句
        while i < values.count {
            // 检查相邻两个数字是否相等，可以合并
            if i + 1 < values.count, values[i] == values[i + 1] {
                // 合并：两个相同的数字相加
                let v = values[i] * 2
                merged.append(v)  // 添加到结果序列
                scoreGained += v  // 累加分数（合并产生的新数字就是获得的分数）
                i += 2            // 跳过已合并的两个数字
            } else {
                // 不能合并，直接移到结果序列
                merged.append(values[i])
                i += 1
            }
        }

        // 将合并后的结果转换回 [Int?] 格式
        // map 高阶函数：对每个元素执行转换
        // Optional($0) 将 Int 包装成 Optional
        var out: [Int?] = merged.map { Optional($0) }
        
        // 如果不足输入长度，用 nil 填充到输入长度
        while out.count < line.count {
            out.append(nil)
        }
        
        return (out, scoreGained)
    }
}

// ============ 算法说明 ============
// 2048 合并规则：
// 1. 滑动时，相同数字会合并成翻倍的数字
// 2. 每次合并只能发生一次（合并后的数字不能再与相同数字合并）
// 3. 向起点合并时，优先处理靠进起点的数字

// 示例演示：
// 输入: [2, 2, 4, nil] 向左合并
// 1. compactMap 得到 [2, 2, 4]
// 2. i=0: values[0]==values[1]，都是 2，合并为 4，merged=[4], score=4, i=2
// 3. i=2: values[2]=4，没有相邻数字，添加 4，merged=[4,4], i=3
// 4. 循环结束，out=[4, 4, nil, nil]

// 再例如：[2, 2, 2, nil] 向左合并
// 1. compactMap 得到 [2, 2, 2]
// 2. i=0: values[0]==values[1]，合并为 4，merged=[4], score=4, i=2
// 3. i=2: values[2]=2，不等于 nil，添加 2，merged=[4, 2], i=3
// 4. 循环结束，out=[4, 2, nil, nil]
// 注意：这里 2 没有和前面的 4 合并，因为 4 是合并后的新数字