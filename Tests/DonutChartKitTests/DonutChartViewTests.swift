//
//  DonutChartViewTests.swift
//  DonutChartKitTests
//
//  Created by 정성희
//

import XCTest
@testable import DonutChartKit

final class DonutChartViewTests: XCTestCase {

    var chartView: DonutChartView!

    override func setUp() {
        super.setUp()
        chartView = DonutChartView(frame: CGRect(x: 0, y: 0, width: 300, height: 300))
    }

    override func tearDown() {
        chartView = nil
        super.tearDown()
    }

    // MARK: - Initialization Tests

    func testChartViewInitialization() {
        // Then
        XCTAssertNotNil(chartView, "Chart view should be initialized")
        XCTAssertEqual(chartView.frame.width, 300, "Chart view width should be 300")
        XCTAssertEqual(chartView.frame.height, 300, "Chart view height should be 300")
    }

    func testDefaultProperties() {
        // Then
        XCTAssertNotNil(chartView.segmentColors, "Segment colors should have default values")
        XCTAssertEqual(chartView.segmentColors.count, 5, "Default segment colors count should be 5")
        XCTAssertEqual(chartView.animationDuration, 0.5, "Default animation duration should be 0.5 seconds")
        XCTAssertTrue(chartView.isSwipeEnabled, "Swipe should be enabled by default")
        XCTAssertEqual(chartView.selectedShadowColor, .systemBlue, "Default shadow color should be system blue")
    }

    // MARK: - Configuration Tests

    func testConfigureWithEmptyData() {
        // Given
        let emptyData: [DonutChartSegment] = []

        // When
        chartView.configure(with: emptyData)

        // Then
        // Should not crash, view should handle empty data gracefully
        XCTAssertNotNil(chartView, "Chart view should handle empty data without crashing")
    }

    func testConfigureWithSingleSegment() {
        // Given
        let singleSegment = [
            DonutChartSegment(label: "Korean", percentage: 1.0, rawValue: "korean")
        ]

        // When
        chartView.configure(with: singleSegment)

        // Then
        XCTAssertNotNil(chartView, "Chart view should handle single segment")
    }

    func testConfigureWithMultipleSegments() {
        // Given
        let segments = createTestSegments()

        // When
        chartView.configure(with: segments)

        // Then
        XCTAssertNotNil(chartView, "Chart view should handle multiple segments")
    }

    func testConfigureTriggersCallback() {
        // Given
        let expectation = XCTestExpectation(description: "Segment selected callback should be called")
        let segments = createTestSegments()
        var callbackRawValue: String?

        chartView.onSegmentSelected = { rawValue in
            callbackRawValue = rawValue
            expectation.fulfill()
        }

        // When
        chartView.configure(with: segments)

        // Then
        wait(for: [expectation], timeout: 1.0)
        XCTAssertEqual(callbackRawValue, "korean", "First segment should be selected on configuration")
    }

    // MARK: - Property Tests

    func testSwipeEnabledToggle() {
        // When
        chartView.isSwipeEnabled = false

        // Then
        XCTAssertFalse(chartView.isSwipeEnabled, "Swipe should be disabled")

        // When
        chartView.isSwipeEnabled = true

        // Then
        XCTAssertTrue(chartView.isSwipeEnabled, "Swipe should be enabled")
    }

    func testCustomSegmentColors() {
        // Given
        let customColors = [UIColor.red, UIColor.blue, UIColor.green]

        // When
        chartView.segmentColors = customColors

        // Then
        XCTAssertEqual(chartView.segmentColors.count, 3, "Custom colors should be set")
        XCTAssertEqual(chartView.segmentColors[0], .red, "First color should be red")
    }

    func testCustomAnimationDuration() {
        // Given
        let customDuration: TimeInterval = 1.5

        // When
        chartView.animationDuration = customDuration

        // Then
        XCTAssertEqual(chartView.animationDuration, customDuration, "Animation duration should be customizable")
    }

    func testCustomShadowColor() {
        // Given
        let customShadowColor = UIColor.red

        // When
        chartView.selectedShadowColor = customShadowColor

        // Then
        XCTAssertEqual(chartView.selectedShadowColor, customShadowColor, "Shadow color should be customizable")
    }

    // MARK: - Callback Tests

    func testOnSegmentSelectedCallback() {
        // Given
        var selectedRawValue: String?
        chartView.onSegmentSelected = { rawValue in
            selectedRawValue = rawValue
        }

        let segments = createTestSegments()

        // When
        chartView.configure(with: segments)

        // Then
        let expectation = XCTestExpectation(description: "Callback should be triggered")
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            XCTAssertNotNil(selectedRawValue, "Callback should set a value")
            expectation.fulfill()
        }

        wait(for: [expectation], timeout: 1.0)
    }

    func testMultipleCallbackInvocations() {
        // Given
        var callbackCount = 0
        chartView.onSegmentSelected = { _ in
            callbackCount += 1
        }

        let segments = createTestSegments()

        // When
        chartView.configure(with: segments)

        // Then
        let expectation = XCTestExpectation(description: "Initial callback should be triggered")
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            XCTAssertGreaterThan(callbackCount, 0, "Callback should be invoked at least once")
            expectation.fulfill()
        }

        wait(for: [expectation], timeout: 1.0)
    }

    // MARK: - Layout Tests

    func testLayoutSubviewsWithValidBounds() {
        // Given
        let segments = createTestSegments()
        chartView.configure(with: segments)

        // When
        chartView.layoutSubviews()

        // Then
        XCTAssertNotNil(chartView, "Layout should complete without errors")
    }

    func testLayoutWithZeroBounds() {
        // Given
        let zeroFrameView = DonutChartView(frame: .zero)
        let segments = createTestSegments()

        // When
        zeroFrameView.configure(with: segments)

        // Then
        XCTAssertNotNil(zeroFrameView, "Should handle zero bounds gracefully")
    }

    // MARK: - Edge Cases

    func testConfigureCalledMultipleTimes() {
        // Given
        let segments1 = createTestSegments()
        let segments2 = [
            DonutChartSegment(label: "A", percentage: 0.5, rawValue: "a"),
            DonutChartSegment(label: "B", percentage: 0.5, rawValue: "b")
        ]

        // When
        chartView.configure(with: segments1)
        chartView.configure(with: segments2)

        // Then
        XCTAssertNotNil(chartView, "Should handle multiple configure calls")
    }

    func testVerySmallSegments() {
        // Given
        let smallSegments = [
            DonutChartSegment(label: "A", percentage: 0.01, rawValue: "a"),
            DonutChartSegment(label: "B", percentage: 0.01, rawValue: "b"),
            DonutChartSegment(label: "C", percentage: 0.98, rawValue: "c")
        ]

        // When
        chartView.configure(with: smallSegments)

        // Then
        XCTAssertNotNil(chartView, "Should handle very small segments")
    }

    func testEqualSegments() {
        // Given
        let equalSegments = [
            DonutChartSegment(label: "A", percentage: 0.25, rawValue: "a"),
            DonutChartSegment(label: "B", percentage: 0.25, rawValue: "b"),
            DonutChartSegment(label: "C", percentage: 0.25, rawValue: "c"),
            DonutChartSegment(label: "D", percentage: 0.25, rawValue: "d")
        ]

        // When
        chartView.configure(with: equalSegments)

        // Then
        XCTAssertNotNil(chartView, "Should handle equal segments")
    }

    // MARK: - Memory Tests

    func testMemoryLeakOnReconfigure() {
        // Given
        weak var weakChartView: DonutChartView?

        autoreleasepool {
            let tempChartView = DonutChartView(frame: CGRect(x: 0, y: 0, width: 300, height: 300))
            weakChartView = tempChartView

            let segments = createTestSegments()
            tempChartView.configure(with: segments)
            tempChartView.configure(with: segments)
        }

        // Then
        XCTAssertNil(weakChartView, "Chart view should be deallocated")
    }

    // MARK: - Performance Tests

    func testConfigurationPerformance() {
        let segments = createTestSegments()

        measure {
            chartView.configure(with: segments)
        }
    }

    func testLayoutPerformance() {
        let segments = createTestSegments()
        chartView.configure(with: segments)

        measure {
            chartView.layoutSubviews()
        }
    }

    // MARK: - Helper Methods

    private func createTestSegments() -> [DonutChartSegment] {
        return [
            DonutChartSegment(label: "Korean", percentage: 0.3, rawValue: "korean"),
            DonutChartSegment(label: "Japanese", percentage: 0.25, rawValue: "japanese"),
            DonutChartSegment(label: "Chinese", percentage: 0.2, rawValue: "chinese"),
            DonutChartSegment(label: "Western", percentage: 0.15, rawValue: "western"),
            DonutChartSegment(label: "Other", percentage: 0.1, rawValue: "other")
        ]
    }
}
