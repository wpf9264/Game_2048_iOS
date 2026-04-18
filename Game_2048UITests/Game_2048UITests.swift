//
//  Game_2048UITests.swift
//  Game_2048UITests
//
//  UI 测试：使用 XCTest 框架测试应用界面。

import XCTest

// ============ Game_2048UITests 类 ============
// XCTest 测试用例类
// UI 测试用于验证应用的界面交互和用户体验
final class Game_2048UITests: XCTestCase {

    // setUpWithError 在每个测试方法运行前调用
    // 类似于 JUnit 的 @Before 或 pytest 的 setup
    override func setUpWithError() throws {
        // Put setup code here. This method is called before the invocation of each test method in the class.

        // 在 UI 测试中，遇到失败通常应该立即停止
        // continueAfterFailure = false 表示遇到失败就停止运行后续测试
        continueAfterFailure = false

        // In UI tests it's important to set the initial state - such as interface orientation - required for your tests before they run. The setUp method is a good place to do this.
    }

    // tearDownWithError 在每个测试方法运行后调用
    // 类似于 JUnit 的 @After 或 pytest 的 teardown
    override func tearDownWithError() throws {
        // Put teardown code here. This method is called after the invocation of each test method in the class.
    }

    // @MainActor 表示此测试在主线程运行
    // UI 测试必须在主线程执行
    @MainActor
    func testExample() throws {
        // UI 测试必须启动要测试的应用程序
        // XCUIApplication 代表被测试的应用
        let app = XCUIApplication()
        
        // launch() 启动应用
        app.launch()

        // Use XCTAssert and related functions to verify your tests produce the correct results.
        // XCTAssert 是 XCTest 的断言函数
    }

    // 测试应用启动性能
    @MainActor
    func testLaunchPerformance() throws {
        // This measures how long it takes to launch your application.
        // measure 测量代码执行时间
        // metrics: [XCTApplicationLaunchMetric()] 指定度量指标为应用启动时间
        measure(metrics: [XCTApplicationLaunchMetric()]) {
            // 测量应用启动时间
            XCUIApplication().launch()
        }
    }
}