//
//  DonutChartSegment.swift
//  DonutChartKit
//
//  Created by 정성희
//

import Foundation

/// Represents a segment in the donut chart
public struct DonutChartSegment {
    /// Display label for the segment (e.g., "Korean Food")
    public let label: String

    /// Percentage value from 0.0 to 1.0 (e.g., 0.25 = 25%)
    public let percentage: Double

    /// Raw value associated with this segment (for callbacks)
    public let rawValue: String

    /// Initialize a chart segment
    /// - Parameters:
    ///   - label: Display label
    ///   - percentage: Percentage value (0.0 to 1.0)
    ///   - rawValue: Raw identifier value
    public init(label: String, percentage: Double, rawValue: String) {
        self.label = label
        self.percentage = max(0.0, min(1.0, percentage))
        self.rawValue = rawValue
    }
}
