# DonutChartKit

**English** | [한국어](README_KR.md)

An animated, interactive donut chart library for iOS with smooth animations and swipe gestures.

## Features

<img width="25%" src="https://github.com/user-attachments/assets/a37ccff8-5692-4fcc-8b85-6e6885f86072"/>

- **Animated Transitions**: Smooth, spring-based animations when rotating segments
- **Interactive Gestures**: Swipe to navigate between segments
- **Customizable**: Full control over colors, animations, and appearance

## Installation

### Swift Package Manager

Add DonutChartKit to your project using Swift Package Manager:

1. In Xcode, select **File > Add Packages...**
2. Enter the package repository URL:
   ```
   https://github.com/SeongHuiJung/DonutChartKit.git
   ```
3. Select the version you want to use
4. Click **Add Package**

Or add it to your `Package.swift` file:

```swift
dependencies: [
    .package(url: "https://github.com/SeongHuiJung/DonutChartKit.git", from: "1.0.0")
]
```

## Usage

### Basic Usage

```swift
import DonutChartKit
import UIKit

class ViewController: UIViewController {

    let donutChart = DonutChartView()

    override func viewDidLoad() {
        super.viewDidLoad()

        // Add to view hierarchy
        view.addSubview(donutChart)
        donutChart.frame = CGRect(x: 20, y: 100, width: 350, height: 350)

        // Configure chart data
        let segments = [
            DonutChartSegment(label: "Korean", percentage: 0.3, rawValue: "korean"),
            DonutChartSegment(label: "Chinese", percentage: 0.25, rawValue: "chinese"),
            DonutChartSegment(label: "Japanese", percentage: 0.2, rawValue: "japanese"),
            DonutChartSegment(label: "Western", percentage: 0.15, rawValue: "western"),
            DonutChartSegment(label: "Other", percentage: 0.1, rawValue: "other")
        ]

        donutChart.configure(with: segments)

        // Handle segment selection
        donutChart.onSegmentSelected = { rawValue in
            print("Selected segment: \(rawValue)")
        }
    }
}
```

### Customization

```swift
// Customize colors
donutChart.segmentColors = [
    .systemBlue,
    .systemRed,
    .systemGreen,
    .systemOrange,
    .systemPurple
]

// Customize shadow color for selected segment
donutChart.selectedShadowColor = .systemPink

// Adjust animation duration (in seconds)
donutChart.animationDuration = 0.8

// Disable swipe gestures if needed
donutChart.isSwipeEnabled = false
```

### Using with Auto Layout

```swift
import SnapKit // or use NSLayoutConstraint

donutChart.translatesAutoresizingMaskIntoConstraints = false
view.addSubview(donutChart)

donutChart.snp.makeConstraints { make in
    make.center.equalToSuperview()
    make.width.height.equalTo(350)
}
```

## API Reference

### DonutChartView

#### Properties

| Property | Type | Description |
|----------|------|-------------|
| `onSegmentSelected` | `((String) -> Void)?` | Callback when a segment is selected, returns the rawValue |
| `segmentColors` | `[UIColor]` | Array of colors for chart segments (cycles if needed) |
| `selectedShadowColor` | `UIColor` | Shadow color for the selected segment |
| `animationDuration` | `TimeInterval` | Duration of rotation animation in seconds |
| `isSwipeEnabled` | `Bool` | Enable/disable swipe gestures |

#### Methods

| Method | Description |
|--------|-------------|
| `configure(with: [DonutChartSegment])` | Configure the chart with segment data |

### DonutChartSegment

A structure representing a segment in the donut chart.

```swift
public struct DonutChartSegment {
    public let label: String        // Display label
    public let percentage: Double   // 0.0 to 1.0 (0.25 = 25%)
    public let rawValue: String     // Identifier value
}
```

## Requirements

- iOS 16.0+
- Swift 5.9+
- Xcode 15.0+

## License

MIT License

Copyright (c) 2025 DonutChartKit

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## Author

Created with ❤️ by SeongHuiJung

## Changelog

### 1.0.0 (2025-10-20)
- Initial release
- Animated donut chart with swipe gestures
- Customizable colors and animations
- No external dependencies
