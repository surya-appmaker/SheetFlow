import SwiftUI

/// Drag gesture that drives interactive sheet translation with velocity tracking.
struct SheetDragGestureModifier: ViewModifier {
    @ObservedObject var coordinator: SheetCoordinator
    let isScrollAtTop: Bool
    let onDismiss: () -> Void

    @GestureState private var isDragging = false

    func body(content: Content) -> some View {
        content
            .gesture(dragGesture, including: gestureMask)
    }

    private var gestureMask: GestureMask {
        if !coordinator.configuration.gesture.isDragEnabled {
            return .subviews
        }
        // When nested scroll is not at top, let the scroll view win.
        return isScrollAtTop ? .all : .subviews
    }

    private var dragGesture: some Gesture {
        DragGesture(minimumDistance: 8, coordinateSpace: .global)
            .updating($isDragging) { _, state, _ in
                state = true
            }
            .onChanged { value in
                guard isScrollAtTop || value.translation.height > 0 else { return }
                coordinator.applyDrag(translation: value.translation.height)
            }
            .onEnded { value in
                let velocity = value.predictedEndTranslation.height - value.translation.height
                // Convert prediction delta into approximate pt/s (heuristic).
                let velocityPerSecond = velocity * 4.5
                withAnimation(coordinator.animator.snapAnimation()) {
                    coordinator.endDrag(velocity: velocityPerSecond, onDismiss: onDismiss)
                }
            }
    }
}
