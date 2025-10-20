//
//  DonutChartView.swift
//  DonutChartKit
//
//  Created by 정성희
//

import UIKit

/// DonutChartView: Animated, interactive donut chart with swipe gestures
public final class DonutChartView: UIView {

    // MARK: - Public Properties

    /// Callback when a segment is selected
    public var onSegmentSelected: ((String) -> Void)?

    /// Default colors for chart segments
    public var segmentColors: [UIColor] = [
        UIColor(red: 0.2, green: 0.4, blue: 0.8, alpha: 1.0),
        UIColor(red: 0.8, green: 0.2, blue: 0.4, alpha: 1.0),
        UIColor(red: 0.4, green: 0.8, blue: 0.2, alpha: 1.0),
        UIColor(red: 0.8, green: 0.6, blue: 0.2, alpha: 1.0),
        UIColor(red: 0.6, green: 0.2, blue: 0.8, alpha: 1.0)
    ]

    /// Shadow color for selected segment
    public var selectedShadowColor: UIColor = .systemBlue

    /// Animation duration in seconds
    public var animationDuration: TimeInterval = 0.5

    /// Enable/disable swipe gestures
    public var isSwipeEnabled: Bool = true {
        didSet {
            panGesture?.isEnabled = isSwipeEnabled
        }
    }

    // MARK: - Private Properties

    private var segmentLayers: [CAShapeLayer] = []
    private var centerCircleLayer: CAShapeLayer?
    private var chartData: [DonutChartSegment] = []
    private var currentRotation: CGFloat = 0
    private var selectedIndex: Int = 0
    private var currentCellIndex: Int = 0
    private var labelViews: [UILabel] = []
    private var isAnimating: Bool = false
    private var hasDrawnInitialChart: Bool = false

    private let selectionAngle: CGFloat = CGFloat.pi / 2 // Bottom center position
    private var initialSwipeLocation: CGPoint = .zero
    private var panGesture: UIPanGestureRecognizer?

    // MARK: - Initialization

    public override init(frame: CGRect) {
        super.init(frame: frame)
        setupGestureRecognizer()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupGestureRecognizer()
    }

    // MARK: - Public Methods

    /// Configure the chart with data
    /// - Parameter data: Array of DonutChartSegment
    public func configure(with data: [DonutChartSegment]) {
        self.chartData = data

        guard !data.isEmpty else {
            return
        }

        // Initial state: first cell at bottom center
        currentCellIndex = 0
        selectedIndex = 0

        // Calculate rotation for first segment to be at bottom center
        let firstSegmentAngle = 2 * CGFloat.pi * CGFloat(data[0].percentage)
        let firstCenterAngle = firstSegmentAngle / 2
        currentRotation = CGFloat.pi - firstCenterAngle

        // Draw chart if layout is ready
        if bounds.width > 0 && bounds.height > 0 {
            DispatchQueue.main.async { [weak self] in
                guard let self = self else { return }
                self.cleanupLayers()
                self.drawChart()
                self.showLabels()

                // Notify first selection
                self.onSegmentSelected?(self.chartData[0].rawValue)
            }
        } else {
            hasDrawnInitialChart = false
            setNeedsLayout()
        }
    }

    // MARK: - Layout

    public override func layoutSubviews() {
        super.layoutSubviews()

        guard !hasDrawnInitialChart, !chartData.isEmpty, bounds.width > 0, bounds.height > 0 else { return }
        hasDrawnInitialChart = true
        selectedIndex = 0
        drawChart()

        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            self.showLabels()

            if !self.chartData.isEmpty {
                self.onSegmentSelected?(self.chartData[0].rawValue)
            }
        }
    }

    // MARK: - Private Methods

    private func setupGestureRecognizer() {
        let pan = UIPanGestureRecognizer(target: self, action: #selector(handlePan))
        addGestureRecognizer(pan)
        panGesture = pan
    }

    private func cleanupLayers() {
        hideLabels()
        segmentLayers.forEach { $0.removeFromSuperlayer() }
        segmentLayers.removeAll()
        centerCircleLayer?.removeFromSuperlayer()
        centerCircleLayer = nil
    }

    private func rotateChart(by angle: CGFloat, animated: Bool = false) {
        if animated {
            isAnimating = true
            hideLabels()

            let steps = 30
            let duration = animationDuration
            let startRotation = currentRotation
            let endRotation = angle

            for i in 0...steps {
                let progress = CGFloat(i) / CGFloat(steps)
                let t = progress
                let easedProgress = 1 + 2.70158 * pow(t - 1, 3) + 1.70158 * pow(t - 1, 2)

                let delay = duration * Double(i) / Double(steps)

                DispatchQueue.main.asyncAfter(deadline: .now() + delay) { [weak self] in
                    guard let self = self else { return }
                    let interpolatedRotation = startRotation + (endRotation - startRotation) * easedProgress
                    self.currentRotation = interpolatedRotation
                    self.drawChart()

                    if i == steps {
                        self.isAnimating = false
                        self.showLabels()

                        if self.selectedIndex >= 0 && self.selectedIndex < self.chartData.count {
                            self.onSegmentSelected?(self.chartData[self.selectedIndex].rawValue)
                        }
                    }
                }
            }
        } else {
            currentRotation = angle
            drawChart()
            if !isAnimating {
                showLabels()
            }
        }
    }

    private func hideLabels() {
        labelViews.forEach { $0.removeFromSuperview() }
        labelViews.removeAll()
    }

    private func showLabels() {
        guard !chartData.isEmpty else { return }

        hideLabels()

        let center = CGPoint(x: bounds.midX, y: bounds.midY)
        let radius = min(bounds.width, bounds.height) / 2 - 20
        var accumulatedAngle: CGFloat = currentRotation - CGFloat.pi / 2

        for (index, data) in chartData.enumerated() {
            let segmentAngle = 2 * CGFloat.pi * CGFloat(data.percentage)
            let midAngle = accumulatedAngle + segmentAngle / 2

            let percentageText = String(format: "%.0f%%", data.percentage * 100)
            let labelText = "\(data.label) \(percentageText)"

            let baseColor = segmentColors[index % segmentColors.count]
            let textColor = determineLabelTextColor(for: baseColor)

            let categoryLabel = PaddingLabel(
                insets: UIEdgeInsets(top: 5, left: 9, bottom: 5, right: 9),
                text: labelText,
                alignment: .center,
                size: 12,
                backgroundColor: baseColor,
                textColor: textColor,
                weight: .bold,
                cornerRadius: 12
            )

            let labelRadius: CGFloat = radius + 30
            let labelX = center.x + labelRadius * cos(midAngle)
            let labelY = center.y + labelRadius * sin(midAngle)

            let labelSize = categoryLabel.intrinsicContentSize
            categoryLabel.frame = CGRect(
                x: labelX - labelSize.width / 2,
                y: labelY - labelSize.height / 2,
                width: labelSize.width,
                height: labelSize.height
            )

            addSubview(categoryLabel)
            labelViews.append(categoryLabel)

            accumulatedAngle += segmentAngle
        }
    }

    private func determineLabelTextColor(for backgroundColor: UIColor) -> UIColor {
        var red: CGFloat = 0
        var green: CGFloat = 0
        var blue: CGFloat = 0
        var alpha: CGFloat = 0

        backgroundColor.getRed(&red, green: &green, blue: &blue, alpha: &alpha)

        let luminance = 0.299 * red + 0.587 * green + 0.114 * blue
        return luminance > 0.5 ? .black : .white
    }

    @objc private func handlePan(_ gesture: UIPanGestureRecognizer) {
        guard !chartData.isEmpty, !isAnimating else { return }

        let center = CGPoint(x: bounds.midX, y: bounds.midY)
        let location = gesture.location(in: self)

        switch gesture.state {
        case .began:
            initialSwipeLocation = location

        case .ended, .cancelled:
            let startVector = CGPoint(
                x: initialSwipeLocation.x - center.x,
                y: initialSwipeLocation.y - center.y
            )
            let endVector = CGPoint(
                x: location.x - center.x,
                y: location.y - center.y
            )

            let crossProduct = startVector.x * endVector.y - startVector.y * endVector.x
            let swipeThreshold: CGFloat = 500.0

            if abs(crossProduct) > swipeThreshold {
                if crossProduct < 0 {
                    moveToNextCell()
                } else {
                    moveToPreviousCell()
                }
            } else {
                snapToCurrentCell()
            }

        default:
            break
        }
    }

    private func moveToNextCell() {
        let nextIndex = (currentCellIndex + 1) % chartData.count
        currentCellIndex = nextIndex
        snapToCurrentCell()
    }

    private func moveToPreviousCell() {
        let previousIndex = (currentCellIndex - 1 + chartData.count) % chartData.count
        currentCellIndex = previousIndex
        snapToCurrentCell()
    }

    private func snapToCurrentCell() {
        var accumulatedAngle: CGFloat = 0
        for (index, data) in chartData.enumerated() {
            let segmentAngle = 2 * CGFloat.pi * CGFloat(data.percentage)
            if index == currentCellIndex {
                let centerAngle = accumulatedAngle + segmentAngle / 2
                let targetRotation = CGFloat.pi - centerAngle
                let adjustedTarget = findShortestRotationPath(from: currentRotation, to: targetRotation)
                rotateChart(by: adjustedTarget, animated: true)
                return
            }
            accumulatedAngle += segmentAngle
        }
    }

    private func findShortestRotationPath(from currentAngle: CGFloat, to targetAngle: CGFloat) -> CGFloat {
        var delta = targetAngle - currentAngle

        while delta > CGFloat.pi {
            delta -= 2 * CGFloat.pi
        }
        while delta < -CGFloat.pi {
            delta += 2 * CGFloat.pi
        }

        return currentAngle + delta
    }

    private func drawChart() {
        guard !chartData.isEmpty else { return }

        segmentLayers.forEach { $0.removeFromSuperlayer() }
        segmentLayers.removeAll()

        let center = CGPoint(x: bounds.midX, y: bounds.midY)
        let radius = min(bounds.width, bounds.height) / 2 - 20
        let innerRadius = radius * 0.6

        var currentAngle: CGFloat = currentRotation - CGFloat.pi / 2

        // Find selected segment
        selectedIndex = -1
        var accumulatedAngle: CGFloat = currentRotation - CGFloat.pi / 2

        for (index, data) in chartData.enumerated() {
            let segmentAngle = 2 * CGFloat.pi * CGFloat(data.percentage)
            let endAngle = accumulatedAngle + segmentAngle

            let normalizedSelectionAngle = selectionAngle
            var normalizedStartAngle = accumulatedAngle
            var normalizedEndAngle = endAngle

            while normalizedStartAngle < 0 { normalizedStartAngle += 2 * CGFloat.pi }
            while normalizedStartAngle >= 2 * CGFloat.pi { normalizedStartAngle -= 2 * CGFloat.pi }
            while normalizedEndAngle < 0 { normalizedEndAngle += 2 * CGFloat.pi }
            while normalizedEndAngle >= 2 * CGFloat.pi { normalizedEndAngle -= 2 * CGFloat.pi }

            if normalizedStartAngle <= normalizedEndAngle {
                if normalizedSelectionAngle >= normalizedStartAngle && normalizedSelectionAngle <= normalizedEndAngle {
                    selectedIndex = index
                }
            } else {
                if normalizedSelectionAngle >= normalizedStartAngle || normalizedSelectionAngle <= normalizedEndAngle {
                    selectedIndex = index
                }
            }

            accumulatedAngle = endAngle
        }

        // Draw segments
        currentAngle = currentRotation - CGFloat.pi / 2

        for (index, data) in chartData.enumerated() {
            let segmentAngle = 2 * CGFloat.pi * CGFloat(data.percentage)
            let startAngle = currentAngle
            let endAngle = currentAngle + segmentAngle

            let outerPath = UIBezierPath(
                arcCenter: center,
                radius: radius,
                startAngle: startAngle,
                endAngle: endAngle,
                clockwise: true
            )

            outerPath.addArc(
                withCenter: center,
                radius: innerRadius,
                startAngle: endAngle,
                endAngle: startAngle,
                clockwise: false
            )

            outerPath.close()

            let shapeLayer = CAShapeLayer()
            shapeLayer.path = outerPath.cgPath

            let baseColor = segmentColors[index % segmentColors.count]
            if index == selectedIndex {
                shapeLayer.fillColor = baseColor.withAlphaComponent(1.0).cgColor
                shapeLayer.shadowColor = selectedShadowColor.cgColor
                shapeLayer.shadowOffset = CGSize(width: 0, height: 0)
                shapeLayer.shadowOpacity = 0.8
                shapeLayer.shadowRadius = 6
            } else {
                shapeLayer.fillColor = baseColor.withAlphaComponent(0.5).cgColor
            }

            shapeLayer.strokeColor = UIColor.white.cgColor
            shapeLayer.lineWidth = 2

            layer.addSublayer(shapeLayer)
            segmentLayers.append(shapeLayer)

            currentAngle = endAngle
        }

        // Center circle
        if centerCircleLayer == nil {
            centerCircleLayer = CAShapeLayer()
        }

        let centerPath = UIBezierPath(
            arcCenter: center,
            radius: innerRadius,
            startAngle: 0,
            endAngle: 2 * CGFloat.pi,
            clockwise: true
        )
        centerCircleLayer?.path = centerPath.cgPath
        centerCircleLayer?.fillColor = UIColor.systemBackground.cgColor

        if centerCircleLayer?.superlayer == nil {
            layer.addSublayer(centerCircleLayer!)
        }
    }
}
