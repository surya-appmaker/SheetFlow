import SwiftUI

/// Example gallery demonstrating SheetFlow APIs (for Xcode previews / sample apps).
@available(iOS 15.0, *)
public struct SheetFlowExamples: View {
    public init() {}

    public var body: some View {
        NavigationView {
            List {
                NavigationLink("Basic Sheet") { BasicSheetExample() }
                NavigationLink("Multi Detent") { MultiDetentExample() }
                NavigationLink("Floating Sheet") { FloatingSheetExample() }
                NavigationLink("Nested Sheets") { NestedSheetExample() }
                NavigationLink("Scroll Integration") { ScrollSheetExample() }
                NavigationLink("Queued Sheets") { QueuedSheetExample() }
            }
            .navigationTitle("SheetFlow")
        }
    }
}

private struct BasicSheetExample: View {
    @State private var show = false

    var body: some View {
        Button("Present") { show = true }
            .sheetFlow(isPresented: $show) {
                VStack(spacing: 16) {
                    Text("Welcome to SheetFlow")
                        .font(.title2.bold())
                    Text("A modern bottom sheet for SwiftUI & UIKit.")
                        .multilineTextAlignment(.center)
                        .foregroundStyle(.secondary)
                    Button("Dismiss") { show = false }
                        .buttonStyle(.borderedProminent)
                }
                .padding()
            }
    }
}

private struct MultiDetentExample: View {
    @State private var show = false

    var body: some View {
        Button("Multi Detent") { show = true }
            .sheetFlow(
                isPresented: $show,
                configuration: SheetConfiguration(
                    sheetID: "multi-detent-demo",
                    detents: [.small, .medium, .large],
                    remembersPosition: true
                )
            ) {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Drag between sizes")
                        .font(.headline)
                    Text("Sheet memory restores your last position next time.")
                        .foregroundStyle(.secondary)
                    Spacer()
                }
                .padding()
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            }
    }
}

private struct FloatingSheetExample: View {
    @State private var show = false

    var body: some View {
        Button("Floating") { show = true }
            .sheetFlow(
                isPresented: $show,
                configuration: .floating(detents: [.medium])
            ) {
                VStack(spacing: 12) {
                    Text("Floating Sheet")
                        .font(.title3.bold())
                    Text("Inset from the edges with elevated shadow.")
                        .foregroundStyle(.secondary)
                }
                .padding()
            }
    }
}

private struct NestedSheetExample: View {
    @State private var showProfile = false
    @State private var showSettings = false

    var body: some View {
        Button("Profile") { showProfile = true }
            .sheetFlow(isPresented: $showProfile, detents: [.medium, .large]) {
                VStack(spacing: 16) {
                    Text("Profile")
                        .font(.title2.bold())
                    Button("Open Settings") { showSettings = true }
                    Button("Close") { showProfile = false }
                }
                .padding()
                .sheetFlow(isPresented: $showSettings, detents: [.medium]) {
                    VStack(spacing: 12) {
                        Text("Settings")
                            .font(.headline)
                        Button("Close") { showSettings = false }
                    }
                    .padding()
                }
            }
    }
}

private struct ScrollSheetExample: View {
    @State private var show = false
    @State private var isAtTop = true

    var body: some View {
        Button("Scroll Sheet") { show = true }
            .sheetFlow(isPresented: $show, detents: [.medium, .large]) {
                ScrollView {
                    LazyVStack(alignment: .leading, spacing: 12) {
                        ForEach(0..<40, id: \.self) { index in
                            Text("Row \(index)")
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding()
                                .background(Color(.secondarySystemBackground))
                                .clipShape(RoundedRectangle(cornerRadius: 10))
                        }
                    }
                    .padding()
                }
                .sheetFlowScrollBridge(isAtTop: $isAtTop)
            }
    }
}

private struct QueuedSheetExample: View {
    @State private var showLogin = false
    @State private var showPayment = false

    var body: some View {
        VStack(spacing: 12) {
            Button("Enqueue Login → Payment") {
                showLogin = true
                showPayment = true
            }
        }
        .sheetFlowQueued(
            isPresented: $showLogin,
            sheetID: "login",
            priority: .normal,
            configuration: SheetConfiguration(sheetID: "login", detents: [.medium])
        ) {
            VStack(spacing: 12) {
                Text("Login")
                Button("Continue") { showLogin = false }
            }
            .padding()
        }
        .sheetFlowQueued(
            isPresented: $showPayment,
            sheetID: "payment",
            priority: .normal,
            configuration: SheetConfiguration(sheetID: "payment", detents: [.medium])
        ) {
            VStack(spacing: 12) {
                Text("Payment")
                Button("Done") { showPayment = false }
            }
            .padding()
        }
    }
}

#Preview("SheetFlow Examples") {
    SheetFlowExamples()
}
