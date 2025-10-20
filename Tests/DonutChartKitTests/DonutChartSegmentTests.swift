//
//  DonutChartSegmentTests.swift
//  DonutChartKitTests
//
//  Created by 정성희
//

import XCTest
@testable import DonutChartKit

final class DonutChartSegmentTests: XCTestCase {

    // MARK: - Initialization Tests

    func testSegmentInitialization() {
        // Given
        let label = "Korean Food"
        let percentage = 0.25
        let rawValue = "korean"

        // When
        let segment = DonutChartSegment(
            label: label,
            percentage: percentage,
            rawValue: rawValue
        )

        // Then
        XCTAssertEqual(segment.label, label, "Label should match initialization value")
        XCTAssertEqual(segment.percentage, percentage, accuracy: 0.001, "Percentage should match initialization value")
        XCTAssertEqual(segment.rawValue, rawValue, "Raw value should match initialization value")
    }

    // MARK: - Percentage Validation Tests

    func testPercentageClampingToZero() {
        // Given
        let negativePercentage = -0.5

        // When
        let segment = DonutChartSegment(
            label: "Test",
            percentage: negativePercentage,
            rawValue: "test"
        )

        // Then
        XCTAssertEqual(segment.percentage, 0.0, "Negative percentage should be clamped to 0.0")
    }

    func testPercentageClampingToOne() {
        // Given
        let overPercentage = 1.5

        // When
        let segment = DonutChartSegment(
            label: "Test",
            percentage: overPercentage,
            rawValue: "test"
        )

        // Then
        XCTAssertEqual(segment.percentage, 1.0, "Percentage over 1.0 should be clamped to 1.0")
    }

    func testValidPercentageRange() {
        // Given
        let validPercentages = [0.0, 0.25, 0.5, 0.75, 1.0]

        for percentage in validPercentages {
            // When
            let segment = DonutChartSegment(
                label: "Test",
                percentage: percentage,
                rawValue: "test"
            )

            // Then
            XCTAssertEqual(
                segment.percentage,
                percentage,
                accuracy: 0.001,
                "Valid percentage \(percentage) should remain unchanged"
            )
        }
    }

    // MARK: - Edge Cases

    func testEmptyLabel() {
        // Given
        let emptyLabel = ""

        // When
        let segment = DonutChartSegment(
            label: emptyLabel,
            percentage: 0.5,
            rawValue: "test"
        )

        // Then
        XCTAssertEqual(segment.label, emptyLabel, "Empty label should be allowed")
    }

    func testEmptyRawValue() {
        // Given
        let emptyRawValue = ""

        // When
        let segment = DonutChartSegment(
            label: "Test",
            percentage: 0.5,
            rawValue: emptyRawValue
        )

        // Then
        XCTAssertEqual(segment.rawValue, emptyRawValue, "Empty raw value should be allowed")
    }

    func testVerySmallPercentage() {
        // Given
        let tinyPercentage = 0.001

        // When
        let segment = DonutChartSegment(
            label: "Test",
            percentage: tinyPercentage,
            rawValue: "test"
        )

        // Then
        XCTAssertEqual(
            segment.percentage,
            tinyPercentage,
            accuracy: 0.0001,
            "Very small percentage should be preserved"
        )
    }

    // MARK: - Unicode and Special Characters

    func testUnicodeCharactersInLabel() {
        // Given
        let unicodeLabel = "한식 🍚"

        // When
        let segment = DonutChartSegment(
            label: unicodeLabel,
            percentage: 0.3,
            rawValue: "korean"
        )

        // Then
        XCTAssertEqual(segment.label, unicodeLabel, "Unicode characters should be supported in label")
    }

    func testSpecialCharactersInRawValue() {
        // Given
        let specialRawValue = "korean-food_2023"

        // When
        let segment = DonutChartSegment(
            label: "Korean",
            percentage: 0.3,
            rawValue: specialRawValue
        )

        // Then
        XCTAssertEqual(segment.rawValue, specialRawValue, "Special characters should be supported in raw value")
    }

    // MARK: - Multiple Segments Scenario

    func testMultipleSegmentsCreation() {
        // Given
        let segmentData = [
            ("Korean", 0.3, "korean"),
            ("Japanese", 0.25, "japanese"),
            ("Chinese", 0.2, "chinese"),
            ("Western", 0.15, "western"),
            ("Other", 0.1, "other")
        ]

        // When
        let segments = segmentData.map { data in
            DonutChartSegment(label: data.0, percentage: data.1, rawValue: data.2)
        }

        // Then
        XCTAssertEqual(segments.count, 5, "Should create 5 segments")

        let totalPercentage = segments.reduce(0.0) { $0 + $1.percentage }
        XCTAssertEqual(totalPercentage, 1.0, accuracy: 0.001, "Total percentage should equal 1.0")
    }

    // MARK: - Performance Tests

    func testSegmentCreationPerformance() {
        measure {
            for i in 0..<1000 {
                _ = DonutChartSegment(
                    label: "Segment \(i)",
                    percentage: Double(i % 100) / 100.0,
                    rawValue: "segment_\(i)"
                )
            }
        }
    }
}
