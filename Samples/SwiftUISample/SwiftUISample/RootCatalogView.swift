import SheetFlow
import SwiftUI

struct RootCatalogView: View {
    var body: some View {
        NavigationView {
            List {
                Section("Basics") {
                    NavigationLink("Basic Sheet") { BasicSampleView() }
                    NavigationLink("Multiple Detents") { DetentsSampleView() }
                    NavigationLink("Floating Sheet") { FloatingSampleView() }
                    NavigationLink("Full Screen") { FullScreenSampleView() }
                }

                Section("Advanced") {
                    NavigationLink("Nested Sheets") { NestedSampleView() }
                    NavigationLink("Morph & Proxy") { MorphSampleView() }
                    NavigationLink("Scroll Integration") { ScrollSampleView() }
                    NavigationLink("Keyboard Avoidance") { KeyboardSampleView() }
                    NavigationLink("Queued Sheets") { QueueSampleView() }
                    NavigationLink("Sheet Memory") { MemorySampleView() }
                }

                Section("About") {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("SheetFlow \(SheetFlow.version)")
                            .font(.headline)
                        Text("SwiftUI sample app demonstrating production APIs.")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.vertical, 4)
                }
            }
            .navigationTitle("SheetFlow")
        }
        .navigationViewStyle(.stack)
    }
}

#Preview {
    RootCatalogView()
}
