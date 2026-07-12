import UIKit

/// Lightweight accessibility helper for Reduce Motion.
public enum ReduceMotion {
    public static var isEnabled: Bool {
        UIAccessibility.isReduceMotionEnabled
    }
}
