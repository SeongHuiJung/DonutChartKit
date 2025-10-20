# DonutChartKit

[English](README.md) | **한국어**

스프링 애니메이션을 이용해 부드럽게 회전하는 iOS 도넛형 차트 라이브러리입니다.

## 주요 기능

<img width="25%" src="https://github.com/user-attachments/assets/a37ccff8-5692-4fcc-8b85-6e6885f86072"/>

- **애니메이션 전환**: 세그먼트 회전 시 부드러운 스프링 기반 애니메이션
- **인터랙티브 제스처**: 스와이프로 세그먼트 간 이동
- **커스터마이징 가능**: 색상, 애니메이션, 외형 제어

## 설치 방법

### Swift Package Manager

Swift Package Manager를 사용하여 DonutChartKit을 프로젝트에 추가하세요.

1. Xcode에서 **File > Add Packages...** 선택
2. 패키지 저장소 URL 입력:
   ```
   https://github.com/SeongHuiJung/DonutChartKit.git
   ```
3. 사용할 버전 선택
4. **Add Package** 클릭

또는 `Package.swift` 파일에 직접 추가할 수 있습니다.

```swift
dependencies: [
    .package(url: "https://github.com/SeongHuiJung/DonutChartKit.git", from: "1.0.0")
]
```

## 사용 방법

### 기본 사용법

```swift
import DonutChartKit
import UIKit

class ViewController: UIViewController {

    let donutChart = DonutChartView()

    override func viewDidLoad() {
        super.viewDidLoad()

        // 뷰 계층에 추가
        view.addSubview(donutChart)
        donutChart.frame = CGRect(x: 20, y: 100, width: 350, height: 350)

        // 차트 데이터 설정
        let segments = [
            DonutChartSegment(label: "한식", percentage: 0.3, rawValue: "korean"),
            DonutChartSegment(label: "중식", percentage: 0.25, rawValue: "chinese"),
            DonutChartSegment(label: "일식", percentage: 0.2, rawValue: "japanese"),
            DonutChartSegment(label: "양식", percentage: 0.15, rawValue: "western"),
            DonutChartSegment(label: "기타", percentage: 0.1, rawValue: "other")
        ]

        donutChart.configure(with: segments)

        // 세그먼트 선택 처리
        donutChart.onSegmentSelected = { rawValue in
            print("선택된 세그먼트: \(rawValue)")
        }
    }
}
```

### 커스터마이징

```swift
// 색상 커스터마이징
donutChart.segmentColors = [
    .systemBlue,
    .systemRed,
    .systemGreen,
    .systemOrange,
    .systemPurple
]

// 선택된 세그먼트의 그림자 색상 변경
donutChart.selectedShadowColor = .systemPink

// 애니메이션 지속 시간 조정 (초 단위)
donutChart.animationDuration = 0.8

// 필요시 스와이프 제스처 비활성화
donutChart.isSwipeEnabled = false
```

### Auto Layout 사용

```swift
import SnapKit // 또는 NSLayoutConstraint 사용

donutChart.translatesAutoresizingMaskIntoConstraints = false
view.addSubview(donutChart)

donutChart.snp.makeConstraints { make in
    make.center.equalToSuperview()
    make.width.height.equalTo(350)
}
```

## API 레퍼런스

### DonutChartView

#### 속성

| 속성 | 타입 | 설명 |
|------|------|------|
| `onSegmentSelected` | `((String) -> Void)?` | 세그먼트가 선택될 때 호출되는 콜백, rawValue 반환 |
| `segmentColors` | `[UIColor]` | 차트 세그먼트의 색상 배열 (필요시 순환) |
| `selectedShadowColor` | `UIColor` | 선택된 세그먼트의 그림자 색상 |
| `animationDuration` | `TimeInterval` | 회전 애니메이션 지속 시간 (초) |
| `isSwipeEnabled` | `Bool` | 스와이프 제스처 활성화/비활성화 |

#### 메서드

| 메서드 | 설명 |
|--------|------|
| `configure(with: [DonutChartSegment])` | 세그먼트 데이터로 차트 설정 |

### DonutChartSegment

도넛 차트의 세그먼트를 나타내는 구조체입니다.

```swift
public struct DonutChartSegment {
    public let label: String        // 표시 레이블
    public let percentage: Double   // 0.0 ~ 1.0 (0.25 = 25%)
    public let rawValue: String     // 식별자 값
}
```

## 요구 사항

- iOS 16.0+
- Swift 5.9+
- Xcode 15.0+

## 라이선스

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

## 기여하기

기여는 언제나 환영합니다! Pull Request를 자유롭게 제출해주세요.

## 만든이

❤️ SeongHuiJung

## 변경 로그

### 1.0.0 (2025-10-20)
- 최초 릴리스
- 스와이프 제스처가 있는 애니메이션 도넛 차트
- 커스터마이징 가능한 색상 및 애니메이션
