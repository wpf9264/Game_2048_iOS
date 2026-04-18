//
//  Game_2048UITestsLaunchTests.swift
//  Game_2048UITests
//
//  UI 测试：测试应用启动和截图。

import XCTest

// ============ Game_2048UITestsLaunchTests 类 ============
// 专门测试应用启动的测试类
final class Game_2048UITestsLaunchTests: XCTestCase {

    // runsForEachTargetApplicationUIConfiguration 类属性
    // 返回 true 表示这个测试类为每个目标应用的 UI 配置运行一次
    // 用于跨平台测试时确保测试覆盖所有配置
    override class var runsForEachTargetApplicationUIConfiguration: Bool {
        true
    }

    // setUpWithError 测试前设置
    override func setUpWithError() throws {
        // 遇到失败停止继续测试
        continueAfterFailure = false
    }

    // 测试应用启动
    @MainActor
    func testLaunch() throws {
        // XCUIApplication 代表被测试应用
        let app = XCUIApplication()
        
        // 启动应用
        app.launch()

        // Insert steps here to perform after app launch but before taking a screenshot,
        // such as logging into a test account or navigating somewhere in the app

        // XCTAttachment 附件，用于保存测试数据（截图、日志等）
        // screenshot() 截取应用当前界面
        let attachment = XCTAttachment(screenshot: app.screenshot())
        
        // 设置附件名称
        attachment.name = "Launch Screen"
        
        // lifetime: .keepAlways 表示永久保存，不随测试结束删除
        attachment.lifetime = .keepAlways
        
        // 将附件添加到测试结果中
        add(attachment)
    }
}