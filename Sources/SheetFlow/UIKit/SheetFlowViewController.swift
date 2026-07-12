import SwiftUI
import UIKit

/// UIKit presenter that embeds SwiftUI sheet content inside a hosting controller.
@MainActor
public final class SheetFlowViewController<Content: View>: UIViewController {
    public private(set) var configuration: SheetConfiguration
    private let content: () -> Content
    private var hostingController: UIHostingController<SheetFlowRoot<Content>>?
    private var isPresentedBinding = PresentationBox(false)

    public init(
        configuration: SheetConfiguration = .default,
        @ViewBuilder content: @escaping () -> Content
    ) {
        self.configuration = configuration
        self.content = content
        super.init(nibName: nil, bundle: nil)
        modalPresentationStyle = .overFullScreen
        modalTransitionStyle = .crossDissolve
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    public override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .clear
        installHostingController()
    }

    public override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        isPresentedBinding.value = true
        refreshRoot()
    }

    public func dismissSheet(animated: Bool = true, completion: (() -> Void)? = nil) {
        isPresentedBinding.value = false
        refreshRoot()
        DispatchQueue.main.asyncAfter(deadline: .now() + (animated ? 0.35 : 0)) { [weak self] in
            self?.dismiss(animated: false, completion: completion)
        }
    }

    public func updateConfiguration(_ configuration: SheetConfiguration) {
        self.configuration = configuration
        refreshRoot()
    }

    private func installHostingController() {
        let root = makeRoot()
        let host = UIHostingController(rootView: root)
        host.view.backgroundColor = .clear
        addChild(host)
        view.addSubview(host.view)
        host.view.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            host.view.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            host.view.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            host.view.topAnchor.constraint(equalTo: view.topAnchor),
            host.view.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
        host.didMove(toParent: self)
        hostingController = host
    }

    private func refreshRoot() {
        hostingController?.rootView = makeRoot()
    }

    private func makeRoot() -> SheetFlowRoot<Content> {
        SheetFlowRoot(
            isPresented: Binding(
                get: { self.isPresentedBinding.value },
                set: { self.isPresentedBinding.value = $0 }
            ),
            configuration: configuration,
            content: content,
            onDismissed: { [weak self] in
                self?.dismiss(animated: false)
            }
        )
    }
}

/// Observable box bridging UIKit presentation into SwiftUI bindings.
@MainActor
final class PresentationBox {
    var value: Bool
    init(_ value: Bool) { self.value = value }
}

struct SheetFlowRoot<Content: View>: View {
    @Binding var isPresented: Bool
    let configuration: SheetConfiguration
    let content: () -> Content
    let onDismissed: () -> Void

    var body: some View {
        Color.clear
            .sheetFlow(isPresented: $isPresented, configuration: configuration, content: content)
            .onChange(of: isPresented) { presented in
                if !presented {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                        onDismissed()
                    }
                }
            }
    }
}
