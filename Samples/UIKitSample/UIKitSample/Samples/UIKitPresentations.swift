import SheetFlow
import SwiftUI
import UIKit

extension CatalogViewController {
    func presentBasic() {
        presentSheetFlow {
            SampleSheetScaffold(
                title: "Hello from UIKit",
                message: "Presented with presentSheetFlow { }"
            )
        }
    }

    func presentDetents() {
        presentSheetFlow(detents: [.medium, .large]) {
            SampleSheetScaffold(
                title: "Multiple Detents",
                message: "Drag between medium and large."
            )
        }
    }

    func presentFloating() {
        presentSheetFlow(configuration: .floating(detents: [.medium])) {
            SampleSheetScaffold(
                title: "Floating",
                message: "UIKit → SheetConfiguration.floating()"
            )
        }
    }

    func presentNested() {
        presentSheetFlow(detents: [.medium, .large]) {
            NestedUIKitSheet()
        }
    }

    func presentPriorityAlert() {
        // Show a normal sheet, then immediately a critical one.
        presentSheetFlow(
            configuration: SheetConfiguration(
                sheetID: "uikit-normal",
                detents: [.medium],
                priority: .normal
            )
        ) {
            SampleSheetScaffold(
                title: "Normal Priority",
                message: "This may be visually covered by a critical sheet."
            )
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) { [weak self] in
            self?.presentSheetFlow(
                configuration: SheetConfiguration(
                    sheetID: "uikit-critical",
                    detents: [.medium],
                    style: .floating,
                    priority: .critical,
                    accessibilityLabel: "Important alert"
                )
            ) {
                SampleSheetScaffold(
                    title: "Critical Sheet",
                    message: "Higher priority presentation from UIKit."
                )
            }
        }
    }

    func presentCustomHost() {
        let controller = SheetFlowViewController(
            configuration: SheetConfiguration(
                sheetID: "uikit-host",
                detents: [.small, .medium, .large],
                remembersPosition: true
            )
        ) {
            HostedMorphSheet()
        }
        present(controller, animated: true)
    }
}

// MARK: - SwiftUI content hosted from UIKit

struct SampleSheetScaffold: View {
    let title: String
    let message: String
    @Environment(\.sheetFlowProxy) private var proxy

    var body: some View {
        VStack(spacing: 16) {
            Text(title)
                .font(.title2.bold())
            Text(message)
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
            Button("Dismiss") {
                proxy?.dismiss()
            }
            .buttonStyle(.borderedProminent)
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

struct NestedUIKitSheet: View {
    @State private var showChild = false
    @Environment(\.sheetFlowProxy) private var proxy

    var body: some View {
        VStack(spacing: 16) {
            Text("Parent Sheet")
                .font(.title2.bold())
            Button("Present Nested Sheet") { showChild = true }
                .buttonStyle(.borderedProminent)
            Button("Close Parent") { proxy?.dismiss() }
        }
        .padding()
        .sheetFlow(isPresented: $showChild, detents: [.medium]) {
            SampleSheetScaffold(
                title: "Nested Child",
                message: "SwiftUI sheet nested inside UIKit-presented content."
            )
        }
    }
}

struct HostedMorphSheet: View {
    @Environment(\.sheetFlowProxy) private var proxy

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("SheetFlowViewController")
                .font(.title3.bold())
            Text("Current detent: \(proxy?.currentDetent?.id ?? "—")")
                .foregroundStyle(.secondary)
            HStack {
                Button("Small") { proxy?.morph(to: .small) }
                Button("Medium") { proxy?.morph(to: .medium) }
                Button("Large") { proxy?.morph(to: .large) }
            }
            .buttonStyle(.bordered)
            Button("Dismiss") { proxy?.dismiss() }
                .buttonStyle(.borderedProminent)
            Spacer()
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }
}
