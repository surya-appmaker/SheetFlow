import SwiftUI

/// Primary presentation modifier used by ``View/sheetFlow`` APIs.
struct SheetFlowModifier<SheetContent: View>: ViewModifier {
    @Binding var isPresented: Bool
    let configuration: SheetConfiguration
    @ViewBuilder let sheetContent: () -> SheetContent

    @Environment(\.sheetFlowNestingLevel) private var nestingLevel
    @State private var isHostMounted = false

    func body(content: Content) -> some View {
        content
            .overlay {
                if isPresented || isHostMounted {
                    SheetHostView(
                        isPresented: $isPresented,
                        configuration: configuration,
                        nestingLevel: nestingLevel,
                        content: sheetContent
                    )
                    .zIndex(Double(1000 + nestingLevel))
                    .onAppear { isHostMounted = true }
                    .onChange(of: isPresented, perform: handlePresentationChange)
                }
            }
    }

    private func handlePresentationChange(_ presented: Bool) {
        if presented {
            isHostMounted = true
        } else {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                if !isPresented {
                    isHostMounted = false
                }
            }
        }
    }
}

/// Item-based presentation mirroring SwiftUI's `sheet(item:)`.
struct SheetFlowItemModifier<Item: Identifiable, SheetContent: View>: ViewModifier {
    @Binding var item: Item?
    let configurationBuilder: (Item) -> SheetConfiguration
    @ViewBuilder let sheetContent: (Item) -> SheetContent

    @State private var isHostMounted = false
    @State private var cachedItem: Item?
    @State private var cachedConfiguration: SheetConfiguration = .default

    func body(content: Content) -> some View {
        content
            .overlay {
                if cachedItem != nil || isHostMounted {
                    SheetHostView(
                        isPresented: Binding(
                            get: { item != nil },
                            set: { if !$0 { item = nil } }
                        ),
                        configuration: cachedConfiguration,
                        content: {
                            if let cachedItem {
                                sheetContent(cachedItem)
                            }
                        }
                    )
                    .id(cachedItem.map { "\($0.id)" } ?? "sheetflow-dismissing")
                }
            }
            .onChange(of: item?.id.hashValue ?? Int.min, perform: handleItemChange)
            .onAppear(perform: syncItem)
    }

    private func syncItem() {
        if let item {
            cachedItem = item
            cachedConfiguration = configurationBuilder(item)
            isHostMounted = true
        }
    }

    private func handleItemChange(_: Int) {
        if let item {
            cachedItem = item
            cachedConfiguration = configurationBuilder(item)
            isHostMounted = true
        } else {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                if self.item == nil {
                    isHostMounted = false
                    cachedItem = nil
                }
            }
        }
    }
}
