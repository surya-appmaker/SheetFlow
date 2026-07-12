# SheetFlow Documentation

## API Overview

### View modifiers

- `sheetFlow(isPresented:configuration:content:)`
- `sheetFlow(isPresented:detents:style:content:)`
- `sheetFlow(item:configuration:content:)`
- `sheetFlowQueued(isPresented:sheetID:priority:configuration:content:)`
- `sheetFlowScrollBridge(isAtTop:)`
- `sheetFlowAccessibility(label:hint:)`

### Environment

- `sheetFlowProxy: SheetFlowProxy?` — dismiss / morph from inside content

### UIKit

- `UIViewController.presentSheetFlow(configuration:content:)`
- `UIViewController.presentSheetFlow(detents:style:content:)`
- `SheetFlowViewController`

### Managers

- `SheetCoordinator` — lifecycle + drag/snap
- `SheetMemoryStore` — last detent persistence
- `SheetQueueManager` — ordered / priority presentation
- `KeyboardObserver` — keyboard height stream
- `SheetHapticEngine` — optional haptics

## Configuration Guide

1. Start with `SheetConfiguration.default` or a preset.
2. Set a stable `sheetID` when using memory or queues.
3. Provide `detents` from smallest to largest (order is normalized).
4. Tune `gesture` for dismiss velocity and rubber-banding.
5. Tune `animation` or rely on Reduce Motion fallbacks.
6. Choose `style`: `.bottom`, `.floating`, or `.fullScreen`.

## Edge Cases

- Empty detents → falls back to `[.medium, .large]`
- Non-dismissible sheets ignore backdrop tap and fast-swipe dismiss
- Intrinsic detents remeasure when content height changes
- Compact landscape adjusts small/medium/large fractions automatically
- Nested sheets increment `sheetFlowNestingLevel` for stacking

## Performance Notes

- Drag updates mutate a single `@Published` `SheetState` value
- Snap points recomputed on container / keyboard / content changes only
- Host unmounts after dismiss animation to avoid lingering overlays
