import SwiftUI
import UIKit

/// Dimmed / material / blur backdrop behind the sheet.
struct SheetBackgroundView: View {
    let interaction: SheetBackgroundInteraction
    let progress: CGFloat
    let onTap: () -> Void

    var body: some View {
        ZStack {
            switch interaction.style {
            case .dimmed(let opacity):
                Color.black.opacity(opacity * Double(progress))
            case .material(let materialStyle):
                Rectangle()
                    .fill(materialStyle.material)
                    .opacity(Double(progress))
            case .blur(let style, let intensity):
                BlurView(style: style.uiBlurStyle)
                    .opacity(Double(min(max(intensity, 0), 1)) * Double(progress))
                Color.black.opacity(0.12 * Double(progress))
            case .clear:
                Color.clear
            case .custom:
                Color.black.opacity(interaction.dimmingOpacity * Double(progress))
            }
        }
        .ignoresSafeArea()
        .allowsHitTesting(!interaction.allowsBackgroundInteraction)
        .onTapGesture {
            if interaction.dismissOnTap {
                onTap()
            }
        }
        .accessibilityLabel("Dismiss sheet")
        .accessibilityAddTraits(.isButton)
    }
}

/// UIKit blur wrapper for custom blur intensity styles.
struct BlurView: UIViewRepresentable {
    let style: UIBlurEffect.Style

    func makeUIView(context: Context) -> UIVisualEffectView {
        UIVisualEffectView(effect: UIBlurEffect(style: style))
    }

    func updateUIView(_ uiView: UIVisualEffectView, context: Context) {
        uiView.effect = UIBlurEffect(style: style)
    }
}
