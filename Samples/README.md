# SheetFlow Samples

Runnable demo apps for **SheetFlow**.

## Contents

| App | Path | Description |
|-----|------|-------------|
| **SwiftUISample** | `SwiftUISample/` | SwiftUI catalog covering basics + advanced APIs |
| **UIKitSample** | `UIKitSample/` | UIKit host using `presentSheetFlow` and `SheetFlowViewController` |

Both apps depend on the local `SheetFlow` package at the repository root (`../..`).

## Open in Xcode

### Option A — Workspace (recommended)

```bash
open Samples/SheetFlowSamples.xcworkspace
```

Then select **SwiftUISample** or **UIKitSample** as the run destination.

### Option B — Individual projects

```bash
open Samples/SwiftUISample/SwiftUISample.xcodeproj
open Samples/UIKitSample/UIKitSample.xcodeproj
```

## Requirements

- Xcode 16+ (Swift 6)
- iOS 15+ Simulator or device

## SwiftUI sample screens

- Basic / multi-detent / floating / full screen
- Nested sheets
- Morph via `sheetFlowProxy`
- Scroll handoff
- Keyboard avoidance
- Queued presentation
- Sheet memory

## UIKit sample screens

- `presentSheetFlow { }`
- Detents + floating configuration
- Nested SwiftUI sheet inside UIKit presentation
- Critical priority sheet
- Direct `SheetFlowViewController` hosting with morph controls
