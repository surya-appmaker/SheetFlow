# Migrating from SwiftUI Sheets to SheetFlow

SheetFlow is designed to feel familiar if you already use SwiftUI’s presentation APIs. Most call sites are a near drop-in rename with richer configuration available when you need it.

## Side-by-side

### Boolean presentation

```swift
// Before
.sheet(isPresented: $show) {
    ContentView()
}

// After
.sheetFlow(isPresented: $show) {
    ContentView()
}
```

### Item presentation

```swift
// Before
.sheet(item: $item) { value in
    DetailView(value: value)
}

// After
.sheetFlow(item: $item) { value in
    DetailView(value: value)
}
```

### Detents (iOS 16+)

```swift
// Before
.sheet(isPresented: $show) {
    ContentView()
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
}

// After
.sheetFlow(
    isPresented: $show,
    detents: [.medium, .large]
) {
    ContentView()
}
```

## What you gain

| Capability | System `sheet` | SheetFlow |
|------------|----------------|-----------|
| iOS 15 support with multi-detent | Limited | Yes |
| Floating style | No | Yes |
| Position memory | No | Yes |
| Nested sheet helpers | Manual | Built-in |
| Queue / priority | No | Yes |
| Intelligent velocity snap | Limited | Yes |
| Scroll ↔ sheet handoff API | Manual | Yes |
| UIKit presenter | UISheetPresentationController | `presentSheetFlow` |

## Incremental adoption

1. Replace one screen’s `.sheet` with `.sheetFlow`.
2. Keep system sheets elsewhere — they coexist.
3. Add a stable `sheetID` when enabling memory or queues.
4. Move appearance/gesture tweaks into `SheetConfiguration` only where needed.

## UIKit apps

Replace ad-hoc modal VCs or `UISheetPresentationController` flows with:

```swift
presentSheetFlow(detents: [.medium, .large]) {
    MySwiftUIView()
}
```

## Breaking differences to expect

- SheetFlow presents in an overlay host, not the system sheet transition.
- Safe-area and keyboard handling are owned by SheetFlow when enabled.
- Custom UIKit sheet detents APIs are not used; configure via `SheetDetent` instead.
