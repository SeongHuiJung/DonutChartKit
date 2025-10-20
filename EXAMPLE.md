# DonutChartKit Example

## Complete Example with UIViewController

```swift
import UIKit
import DonutChartKit

class ChartExampleViewController: UIViewController {

    // MARK: - UI Components

    private let donutChart = DonutChartView()

    private let selectedLabel: UILabel = {
        let label = UILabel()
        label.textAlignment = .center
        label.font = .systemFont(ofSize: 18, weight: .semibold)
        label.textColor = .label
        return label
    }()

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()

        setupUI()
        configureChart()
    }

    // MARK: - Setup

    private func setupUI() {
        view.backgroundColor = .systemBackground

        view.addSubview(donutChart)
        view.addSubview(selectedLabel)

        donutChart.translatesAutoresizingMaskIntoConstraints = false
        selectedLabel.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            // Chart constraints
            donutChart.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            donutChart.centerYAnchor.constraint(equalTo: view.centerYAnchor, constant: -50),
            donutChart.widthAnchor.constraint(equalToConstant: 350),
            donutChart.heightAnchor.constraint(equalToConstant: 350),

            // Label constraints
            selectedLabel.topAnchor.constraint(equalTo: donutChart.bottomAnchor, constant: 20),
            selectedLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            selectedLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20)
        ])
    }

    private func configureChart() {
        // Sample data: Food preferences
        let segments = [
            DonutChartSegment(label: "Korean", percentage: 0.35, rawValue: "korean"),
            DonutChartSegment(label: "Chinese", percentage: 0.25, rawValue: "chinese"),
            DonutChartSegment(label: "Japanese", percentage: 0.20, rawValue: "japanese"),
            DonutChartSegment(label: "Western", percentage: 0.15, rawValue: "western"),
            DonutChartSegment(label: "Other", percentage: 0.05, rawValue: "other")
        ]

        // Customize appearance
        donutChart.segmentColors = [
            UIColor(red: 0.2, green: 0.4, blue: 0.8, alpha: 1.0),  // Blue
            UIColor(red: 0.8, green: 0.2, blue: 0.4, alpha: 1.0),  // Red
            UIColor(red: 0.4, green: 0.8, blue: 0.2, alpha: 1.0),  // Green
            UIColor(red: 0.8, green: 0.6, blue: 0.2, alpha: 1.0),  // Orange
            UIColor(red: 0.6, green: 0.2, blue: 0.8, alpha: 1.0)   // Purple
        ]

        donutChart.selectedShadowColor = .systemBlue
        donutChart.animationDuration = 0.5

        // Configure with data
        donutChart.configure(with: segments)

        // Handle selection
        donutChart.onSegmentSelected = { [weak self] rawValue in
            self?.handleSegmentSelection(rawValue)
        }
    }

    private func handleSegmentSelection(_ rawValue: String) {
        let displayText: String

        switch rawValue {
        case "korean":
            displayText = "🇰🇷 Korean Food Selected"
        case "chinese":
            displayText = "🇨🇳 Chinese Food Selected"
        case "japanese":
            displayText = "🇯🇵 Japanese Food Selected"
        case "western":
            displayText = "🍔 Western Food Selected"
        case "other":
            displayText = "🌍 Other Cuisine Selected"
        default:
            displayText = "Unknown Selection"
        }

        selectedLabel.text = displayText

        print("Selected: \(rawValue)")
    }
}
```

## Dynamic Data Example

```swift
class DynamicChartViewController: UIViewController {

    private let donutChart = DonutChartView()
    private var currentData: [DonutChartSegment] = []

    override func viewDidLoad() {
        super.viewDidLoad()

        setupChart()
        loadRandomData()

        // Add refresh button
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            barButtonSystemItem: .refresh,
            target: self,
            action: #selector(loadRandomData)
        )
    }

    private func setupChart() {
        view.addSubview(donutChart)
        donutChart.frame = view.bounds
        donutChart.autoresizingMask = [.flexibleWidth, .flexibleHeight]

        donutChart.onSegmentSelected = { rawValue in
            print("Selected: \(rawValue)")
        }
    }

    @objc private func loadRandomData() {
        let categories = ["A", "B", "C", "D", "E"]
        var segments: [DonutChartSegment] = []

        var remaining: Double = 1.0
        for (index, category) in categories.enumerated() {
            let percentage: Double
            if index == categories.count - 1 {
                percentage = remaining
            } else {
                percentage = Double.random(in: 0.1...remaining)
                remaining -= percentage
            }

            segments.append(DonutChartSegment(
                label: "Category \(category)",
                percentage: percentage,
                rawValue: category.lowercased()
            ))
        }

        donutChart.configure(with: segments)
        currentData = segments
    }
}
```

## Programmatic Layout with SnapKit

```swift
import SnapKit

class SnapKitChartViewController: UIViewController {

    private let donutChart = DonutChartView()
    private let titleLabel = UILabel()

    override func viewDidLoad() {
        super.viewDidLoad()

        setupViews()
        setupConstraints()
        configureChart()
    }

    private func setupViews() {
        view.backgroundColor = .systemBackground

        titleLabel.text = "My Food Preferences"
        titleLabel.font = .systemFont(ofSize: 24, weight: .bold)
        titleLabel.textAlignment = .center

        view.addSubview(titleLabel)
        view.addSubview(donutChart)
    }

    private func setupConstraints() {
        titleLabel.snp.makeConstraints { make in
            make.top.equalTo(view.safeAreaLayoutGuide).offset(20)
            make.leading.trailing.equalToSuperview().inset(20)
        }

        donutChart.snp.makeConstraints { make in
            make.top.equalTo(titleLabel.snp.bottom).offset(40)
            make.leading.trailing.equalToSuperview().inset(20)
            make.height.equalTo(donutChart.snp.width)
        }
    }

    private func configureChart() {
        let segments = [
            DonutChartSegment(label: "Vegetables", percentage: 0.3, rawValue: "veg"),
            DonutChartSegment(label: "Meat", percentage: 0.25, rawValue: "meat"),
            DonutChartSegment(label: "Seafood", percentage: 0.2, rawValue: "seafood"),
            DonutChartSegment(label: "Grains", percentage: 0.15, rawValue: "grains"),
            DonutChartSegment(label: "Dairy", percentage: 0.1, rawValue: "dairy")
        ]

        donutChart.configure(with: segments)

        donutChart.onSegmentSelected = { [weak self] rawValue in
            self?.titleLabel.text = "Selected: \(rawValue.capitalized)"
        }
    }
}
```

## SwiftUI Integration

```swift
import SwiftUI

struct DonutChartViewRepresentable: UIViewRepresentable {

    let segments: [DonutChartSegment]
    let onSegmentSelected: ((String) -> Void)?

    func makeUIView(context: Context) -> DonutChartView {
        let chart = DonutChartView()
        chart.configure(with: segments)
        chart.onSegmentSelected = onSegmentSelected
        return chart
    }

    func updateUIView(_ uiView: DonutChartView, context: Context) {
        uiView.configure(with: segments)
        uiView.onSegmentSelected = onSegmentSelected
    }
}

// Usage in SwiftUI
struct ContentView: View {
    @State private var selectedSegment: String = ""

    var body: some View {
        VStack {
            Text("Selected: \(selectedSegment)")
                .font(.headline)
                .padding()

            DonutChartViewRepresentable(
                segments: [
                    DonutChartSegment(label: "Red", percentage: 0.3, rawValue: "red"),
                    DonutChartSegment(label: "Blue", percentage: 0.4, rawValue: "blue"),
                    DonutChartSegment(label: "Green", percentage: 0.3, rawValue: "green")
                ],
                onSegmentSelected: { rawValue in
                    selectedSegment = rawValue
                }
            )
            .frame(height: 350)
            .padding()
        }
    }
}
```

## Tips & Best Practices

### 1. Ensure Percentages Sum to 1.0

```swift
// Good
let segments = [
    DonutChartSegment(label: "A", percentage: 0.5, rawValue: "a"),
    DonutChartSegment(label: "B", percentage: 0.3, rawValue: "b"),
    DonutChartSegment(label: "C", percentage: 0.2, rawValue: "c")
]
// Total: 1.0 

// Bad
let segments = [
    DonutChartSegment(label: "A", percentage: 0.5, rawValue: "a"),
    DonutChartSegment(label: "B", percentage: 0.3, rawValue: "b")
]
// Total: 0.8 ... (Chart will have a gap)
```

### 2. Configure Chart After View Layout

```swift
override func viewDidLayoutSubviews() {
    super.viewDidLayoutSubviews()

    // Configure chart after layout is complete
    if !isChartConfigured {
        donutChart.configure(with: segments)
        isChartConfigured = true
    }
}
```

### 3. Handle Memory with Weak Self

```swift
donutChart.onSegmentSelected = { [weak self] rawValue in
    guard let self = self else { return }
    self.updateUI(with: rawValue)
}
```

### 4. Customize for Light/Dark Mode

```swift
override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
    super.traitCollectionDidChange(previousTraitCollection)

    if traitCollection.userInterfaceStyle == .dark {
        donutChart.selectedShadowColor = .systemYellow
    } else {
        donutChart.selectedShadowColor = .systemBlue
    }
}
```
