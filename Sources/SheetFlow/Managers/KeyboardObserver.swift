import Combine
import SwiftUI
import UIKit

/// Observes keyboard frame changes and publishes height for sheet avoidance.
@MainActor
public final class KeyboardObserver: ObservableObject {
    @Published public private(set) var keyboardHeight: CGFloat = 0
    @Published public private(set) var isVisible: Bool = false
    @Published public private(set) var animationDuration: Double = 0.25

    private var cancellables = Set<AnyCancellable>()

    public init() {
        let willChange = NotificationCenter.default.publisher(for: UIResponder.keyboardWillChangeFrameNotification)
        let willHide = NotificationCenter.default.publisher(for: UIResponder.keyboardWillHideNotification)

        willChange
            .merge(with: willHide)
            .receive(on: RunLoop.main)
            .sink { [weak self] notification in
                self?.handle(notification)
            }
            .store(in: &cancellables)
    }

    private func handle(_ notification: Notification) {
        guard let userInfo = notification.userInfo else { return }

        let duration = (userInfo[UIResponder.keyboardAnimationDurationUserInfoKey] as? NSNumber)?.doubleValue ?? 0.25
        animationDuration = duration

        if notification.name == UIResponder.keyboardWillHideNotification {
            keyboardHeight = 0
            isVisible = false
            return
        }

        guard
            let frame = userInfo[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect
        else { return }

        let height = max(0, UIScreen.main.bounds.height - frame.origin.y)
        keyboardHeight = height
        isVisible = height > 0
    }
}
