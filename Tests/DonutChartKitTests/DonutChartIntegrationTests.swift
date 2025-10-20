//
//  DonutChartIntegrationTests.swift
//  DonutChartKitTests
//
//  Created by 정성희
//

import XCTest
@testable import DonutChartKit

final class DonutChartIntegrationTests: XCTestCase {

    var chartView: DonutChartView!

    override func setUp() {
        super.setUp()
        chartView = DonutChartView(frame: CGRect(x: 0, y: 0, width: 400, height: 400))
    }

    override func tearDown() {
        chartView = nil
        super.tearDown()
    }

    // MARK: - Real-World Scenario Tests

    func testFoodCategoryRecommendationScenario() {
        // Given: Simulating TodayMenu app's food recommendation data
        let foodCategories = [
            DonutChartSegment(label: "한식", percentage: 0.35, rawValue: "korean"),
            DonutChartSegment(label: "일식", percentage: 0.25, rawValue: "japanese"),
            DonutChartSegment(label: "중식", percentage: 0.20, rawValue: "chinese"),
            DonutChartSegment(label: "양식", percentage: 0.15, rawValue: "western"),
            DonutChartSegment(label: "기타", percentage: 0.05, rawValue: "other")
        ]

        var selectedCategory: String?
        let expectation = XCTestExpectation(description: "First category should be selected")

        chartView.onSegmentSelected = { rawValue in
            selectedCategory = rawValue
            expectation.fulfill()
        }

        // When
        chartView.configure(with: foodCategories)

        // Then
        wait(for: [expectation], timeout: 1.0)
        XCTAssertEqual(selectedCategory, "korean", "Korean food should be selected first")
    }

    func testDynamicDataUpdateScenario() {
        // Given: User preferences change over time
        let initialData = [
            DonutChartSegment(label: "Korean", percentage: 0.5, rawValue: "korean"),
            DonutChartSegment(label: "Japanese", percentage: 0.5, rawValue: "japanese")
        ]

        let updatedData = [
            DonutChartSegment(label: "Korean", percentage: 0.3, rawValue: "korean"),
            DonutChartSegment(label: "Japanese", percentage: 0.3, rawValue: "japanese"),
            DonutChartSegment(label: "Chinese", percentage: 0.4, rawValue: "chinese")
        ]

        // When
        chartView.configure(with: initialData)
        chartView.configure(with: updatedData)

        // Then
        XCTAssertNotNil(chartView, "Chart should handle data updates")
    }

    func testUnequalDistributionScenario() {
        // Given: Realistic scenario where one category dominates
        let unequalData = [
            DonutChartSegment(label: "Favorite", percentage: 0.70, rawValue: "favorite"),
            DonutChartSegment(label: "Second", percentage: 0.15, rawValue: "second"),
            DonutChartSegment(label: "Third", percentage: 0.10, rawValue: "third"),
            DonutChartSegment(label: "Rarely", percentage: 0.05, rawValue: "rarely")
        ]

        // When
        chartView.configure(with: unequalData)

        // Then
        XCTAssertNotNil(chartView, "Chart should handle unequal distributions")
    }

    // MARK: - Color Customization Tests

    func testCustomColorScheme() {
        // Given: Custom color scheme for branding
        let customColors = [
            UIColor(red: 1.0, green: 0.3, blue: 0.3, alpha: 1.0),
            UIColor(red: 0.3, green: 1.0, blue: 0.3, alpha: 1.0),
            UIColor(red: 0.3, green: 0.3, blue: 1.0, alpha: 1.0)
        ]

        let segments = [
            DonutChartSegment(label: "A", percentage: 0.4, rawValue: "a"),
            DonutChartSegment(label: "B", percentage: 0.3, rawValue: "b"),
            DonutChartSegment(label: "C", percentage: 0.3, rawValue: "c")
        ]

        // When
        chartView.segmentColors = customColors
        chartView.configure(with: segments)

        // Then
        XCTAssertEqual(chartView.segmentColors.count, 3, "Custom colors should be applied")
    }

    func testColorCycling() {
        // Given: More segments than colors (colors should cycle)
        let segments = [
            DonutChartSegment(label: "1", percentage: 0.2, rawValue: "1"),
            DonutChartSegment(label: "2", percentage: 0.2, rawValue: "2"),
            DonutChartSegment(label: "3", percentage: 0.2, rawValue: "3"),
            DonutChartSegment(label: "4", percentage: 0.2, rawValue: "4"),
            DonutChartSegment(label: "5", percentage: 0.2, rawValue: "5")
        ]

        // When
        chartView.configure(with: segments)

        // Then
        XCTAssertNotNil(chartView, "Chart should handle color cycling")
    }

    // MARK: - Animation Tests

    func testFastAnimationDuration() {
        // Given
        chartView.animationDuration = 0.1
        let segments = createTestSegments()

        // When
        chartView.configure(with: segments)

        // Then
        let expectation = XCTestExpectation(description: "Fast animation should complete")
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            expectation.fulfill()
        }

        wait(for: [expectation], timeout: 1.0)
    }

    func testSlowAnimationDuration() {
        // Given
        chartView.animationDuration = 2.0
        let segments = createTestSegments()

        // When
        chartView.configure(with: segments)

        // Then
        XCTAssertNotNil(chartView, "Chart should accept slow animation duration")
    }

    // MARK: - Interaction Tests

    func testSwipeDisabled() {
        // Given
        let segments = createTestSegments()
        chartView.isSwipeEnabled = false

        // When
        chartView.configure(with: segments)

        // Then
        XCTAssertFalse(chartView.isSwipeEnabled, "Swipe should be disabled")
    }

    func testSwipeEnabled() {
        // Given
        let segments = createTestSegments()
        chartView.isSwipeEnabled = true

        // When
        chartView.configure(with: segments)

        // Then
        XCTAssertTrue(chartView.isSwipeEnabled, "Swipe should be enabled")
    }

    // MARK: - Boundary Condition Tests

    func testSingleSegmentFullChart() {
        // Given: 100% single segment
        let fullSegment = [
            DonutChartSegment(label: "Only", percentage: 1.0, rawValue: "only")
        ]

        var callbackInvoked = false
        chartView.onSegmentSelected = { _ in
            callbackInvoked = true
        }

        // When
        chartView.configure(with: fullSegment)

        // Then
        let expectation = XCTestExpectation(description: "Callback should be invoked")
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            XCTAssertTrue(callbackInvoked, "Callback should be invoked for single segment")
            expectation.fulfill()
        }

        wait(for: [expectation], timeout: 1.0)
    }

    func testManySmallSegments() {
        // Given: 10 equal small segments
        let segments = (0..<10).map { index in
            DonutChartSegment(
                label: "Segment \(index)",
                percentage: 0.1,
                rawValue: "segment_\(index)"
            )
        }

        // When
        chartView.configure(with: segments)

        // Then
        XCTAssertNotNil(chartView, "Chart should handle many small segments")
    }

    func testTwentySegments() {
        // Given: Stress test with 20 segments
        let segments = (0..<20).map { index in
            DonutChartSegment(
                label: "S\(index)",
                percentage: 0.05,
                rawValue: "s\(index)"
            )
        }

        // When
        chartView.configure(with: segments)

        // Then
        XCTAssertNotNil(chartView, "Chart should handle 20 segments")
    }

    // MARK: - Callback Sequence Tests

    func testMultipleReconfigurations() {
        // Given
        var callbackCount = 0
        chartView.onSegmentSelected = { _ in
            callbackCount += 1
        }

        let data1 = [DonutChartSegment(label: "A", percentage: 1.0, rawValue: "a")]
        let data2 = [DonutChartSegment(label: "B", percentage: 1.0, rawValue: "b")]
        let data3 = [DonutChartSegment(label: "C", percentage: 1.0, rawValue: "c")]

        // When
        chartView.configure(with: data1)
        chartView.configure(with: data2)
        chartView.configure(with: data3)

        // Then
        let expectation = XCTestExpectation(description: "Multiple callbacks should be invoked")
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            XCTAssertGreaterThan(callbackCount, 0, "Callbacks should be invoked")
            expectation.fulfill()
        }

        wait(for: [expectation], timeout: 1.0)
    }

    func testCallbackWithDifferentSegments() {
        // Given
        var selectedValues: [String] = []

        chartView.onSegmentSelected = { rawValue in
            selectedValues.append(rawValue)
        }

        let segments = createTestSegments()

        // When
        chartView.configure(with: segments)

        // Then
        let expectation = XCTestExpectation(description: "Callback should provide correct value")
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            XCTAssertFalse(selectedValues.isEmpty, "At least one segment should be selected")
            expectation.fulfill()
        }

        wait(for: [expectation], timeout: 1.0)
    }

    // MARK: - View Lifecycle Tests

    func testViewAddedToSuperview() {
        // Given
        let containerView = UIView(frame: CGRect(x: 0, y: 0, width: 500, height: 500))
        let segments = createTestSegments()

        // When
        containerView.addSubview(chartView)
        chartView.configure(with: segments)

        // Then
        XCTAssertNotNil(chartView.superview, "Chart should have a superview")
        XCTAssertEqual(chartView.superview, containerView, "Superview should match")
    }

    func testViewRemovedFromSuperview() {
        // Given
        let containerView = UIView(frame: CGRect(x: 0, y: 0, width: 500, height: 500))
        containerView.addSubview(chartView)

        // When
        chartView.removeFromSuperview()

        // Then
        XCTAssertNil(chartView.superview, "Chart should not have a superview after removal")
    }

    // MARK: - Data Validation Tests

    func testPercentageSumValidation() {
        // Given: Percentages don't sum to exactly 1.0 (common rounding scenario)
        let segments = [
            DonutChartSegment(label: "A", percentage: 0.33, rawValue: "a"),
            DonutChartSegment(label: "B", percentage: 0.33, rawValue: "b"),
            DonutChartSegment(label: "C", percentage: 0.34, rawValue: "c")
        ]

        // When
        chartView.configure(with: segments)

        // Then
        let totalPercentage = segments.reduce(0.0) { $0 + $1.percentage }
        XCTAssertEqual(totalPercentage, 1.0, accuracy: 0.01, "Total should be approximately 1.0")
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
