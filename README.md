# SheetFlow

**SheetFlow** is a modern, production-ready bottom sheet framework for **SwiftUI** and **UIKit**. It goes beyond system `sheet` APIs with intelligent snapping, sheet memory, nested presentation, keyboard avoidance, scroll handoff, queue management, and deep customization — with zero third-party dependencies.

![Platform](https://img.shields.io/badge/iOS-15%2B-blue)
![Swift](https://img.shields.io/badge/Swift-6-orange)
![SPM](https://img.shields.io/badge/SPM-compatible-success)
![License](https://img.shields.io/badge/license-MIT-lightgrey)

---

## Features

- Custom bottom / floating / full-screen sheets
- Detents: small, medium, large, full screen, fixed, fraction, intrinsic
- Interactive drag with spring physics, rubber-banding, and velocity dismissal
- Intelligent snap (fast swipe vs nearest detent)
- Sheet memory (restore last position)
- Nested sheets
- Morphing between detents
- Background interaction + blur / material / dimming
- Adaptive layout for iPhone, iPad, landscape, and split view
- Keyboard avoidance with interactive dismissal support
- ScrollView ↔ sheet gesture handoff
- Sheet queue manager + priority overrides
- Haptics, accessibility (VoiceOver, Dynamic Type, Reduce Motion)
- Native-feeling SwiftUI modifiers **and** UIKit presentation helpers

---

## Installation

### Swift Package Manager

In Xcode: **File → Add Package Dependencies…** and use your repository URL.

Or add to `Package.swift`:

```swift
dependencies: [
    .package(url: "https://github.com/your-org/SheetFlow.git", from: "1.0.0")
]
```

Then link the `SheetFlow` product to your target.

```swift
import SheetFlow
```

---

## Quick Start (SwiftUI)

```swift
import SwiftUI
import SheetFlow

struct ContentView: View {
    @State private var showSheet = false

    var body: some View {
        Button("Show Sheet") { showSheet = true }
            .sheetFlow(isPresented: $showSheet) {
                VStack(spacing: 16) {
                    Text("Hello SheetFlow")
                        .font(.title2.bold())
                    Button("Close") { showSheet = false }
                }
                .padding()
            }
    }
}
```

### With detents

```swift
.sheetFlow(isPresented: $showSheet, detents: [.medium, .large]) {
    DetailView()
}
```

### Full configuration

```swift
let config = SheetConfiguration(
    sheetID: "profile",
    detents: [.small, .medium, .large],
    style: .floating,
    appearance: SheetAppearance(cornerRadius: 20),
    background: SheetBackgroundInteraction(
        dismissOnTap: true,
        style: .material(.regular)
    ),
    remembersPosition: true,
    handlesKeyboard: true,
    enablesHaptics: true
)

.sheetFlow(isPresented: $showSheet, configuration: config) {
    ProfileView()
}
```

### Item-based presentation

```swift
.sheetFlow(item: $selectedItem) { item in
    ItemDetail(item: item)
}
```

---

## Quick Start (UIKit)

```swift
import SheetFlow

presentSheetFlow(detents: [.medium, .large]) {
    VStack {
        Text("Presented from UIKit")
        Button("OK") { /* dismiss via proxy or VC */ }
    }
    .padding()
}
```

Or present `SheetFlowViewController` directly for full control.

---

## Detents

| Detent | Description |
|--------|-------------|
| `.small` | ~25% height |
| `.medium` | ~50% height |
| `.large` | ~90% height |
| `.fullScreen` | Full available height |
| `.fixed(CGFloat)` | Absolute points |
| `.fraction(CGFloat)` | `0...1` of container |
| `.intrinsic(maxFraction:)` | Content-sized, optionally capped |
| `.custom(id:height:)` | Named fixed height |

---

## Advanced Usage

### Intelligent snap & gestures

Configured via `SheetGestureConfig`:

- Fast swipe down → dismiss
- Slow drag → nearest snap point
- Rubber-banding past bounds
- Velocity-influenced targets

### Sheet memory

Set `remembersPosition: true` and a stable `sheetID`. SheetFlow stores the last detent in `UserDefaults` via `SheetMemoryStore`.

### Nested sheets

Present another `.sheetFlow` from inside sheet content. Nesting level is tracked in the environment so z-index and stacking remain correct.

### Morphing

```swift
@Environment(\.sheetFlowProxy) var proxy

Button("Expand") {
    proxy?.morph(to: .large)
}
```

### Scroll integration

```swift
ScrollView { ... }
    .sheetFlowScrollBridge(isAtTop: $isAtTop)
```

When the scroll view is at the top, downward drags move the sheet; otherwise scrolling wins.

### Queue + priority

```swift
.sheetFlowQueued(isPresented: $showLogin, sheetID: "login", priority: .normal) { ... }
.sheetFlowQueued(isPresented: $showPay, sheetID: "payment", priority: .high) { ... }
```

Critical / preempting sheets can jump the queue via `SheetQueueManager`.

### Keyboard intelligence

With `handlesKeyboard: true` (default), the sheet shrinks above the keyboard and restores when the keyboard hides.

---

## Customization

```swift
SheetAppearance(
    cornerRadius: 16,
    backgroundColor: Color(.systemBackground),
    shadowRadius: 16,
    showsDragIndicator: true,
    dragIndicatorColor: .secondary.opacity(0.45)
)

SheetAnimationConfig(response: 0.38, dampingFraction: 0.86)
SheetBackgroundInteraction(style: .blur(style: .systemMaterial, intensity: 0.9))
```

Presets: `SheetFlow.Presets.card`, `.floating`, `.fullScreen`, `.compact`, `.intrinsic`.

---

## Accessibility

- Modal accessibility traits and labels
- Respects **Reduce Motion** (shorter ease transitions)
- Dynamic Type friendly content layout
- VoiceOver-compatible dismiss backdrop control

---

## Architecture

```
Sources/SheetFlow/
  Core/            Detents, state, priority, presentation style
  Models/          Snap points, memory, queue items
  Configuration/   Appearance, animation, gesture, background
  Managers/        Coordinator, memory, queue, keyboard, haptics
  Gestures/        Drag + scroll bridge
  Animations/      Snap calculator + animator
  Views/           Host, container, background, indicator
  Modifiers/       SwiftUI `sheetFlow` API
  UIKit/           UIViewController presentation bridge
  Extensions/      Animation + accessibility helpers
  Utilities/       Platform adaptive + Reduce Motion
```

---

## Migration from SwiftUI `sheet`

See the full guide: [Documentation/MIGRATION.md](Documentation/MIGRATION.md).

| SwiftUI | SheetFlow |
|---------|-----------|
| `.sheet(isPresented:)` | `.sheetFlow(isPresented:)` |
| `.sheet(item:)` | `.sheetFlow(item:)` |
| `.presentationDetents` (iOS 16+) | `detents:` / `SheetConfiguration.detents` |
| `.presentationDragIndicator` | `SheetAppearance.showsDragIndicator` |
| Limited customization | Full appearance / gesture / animation config |
| No queue / memory / nest helpers | Built-in managers |

You can adopt SheetFlow incrementally alongside system sheets.

---

## Requirements

- iOS 15+ / Mac Catalyst 15+
- Swift 6
- SwiftUI + UIKit (for blur bridge & UIKit presenter)
- No third-party dependencies

---

## Samples

Runnable demos live in [`Samples/`](Samples/):

```bash
open Samples/SheetFlowSamples.xcworkspace
```

- **SwiftUISample** — SwiftUI catalog (detents, nesting, queue, memory, keyboard, scroll)
- **UIKitSample** — UIKit presentation via `presentSheetFlow` and `SheetFlowViewController`

See [Samples/README.md](Samples/README.md) for details.

---

## Testing

```bash
xcodebuild -scheme SheetFlow -destination 'platform=iOS Simulator,name=iPhone 17' test
```

Unit tests cover detents, snap intelligence, memory, queue priority, coordinator lifecycle, and adaptive layout.

Browse in-package previews via `SheetFlowExamples`.

---

## License

MIT License. See [LICENSE](LICENSE).
