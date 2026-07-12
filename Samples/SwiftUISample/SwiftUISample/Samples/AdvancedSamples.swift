import SheetFlow
import SwiftUI

struct NestedSampleView: View {
    @State private var showProfile = false
    @State private var showSettings = false
    @State private var showDetail = false

    var body: some View {
        SampleScreen(
            title: "Nested Sheets",
            subtitle: "Profile → Settings → Detail stacking."
        ) {
            Button("Open Profile") { showProfile = true }
                .buttonStyle(.borderedProminent)
        }
        .sheetFlow(isPresented: $showProfile, detents: [.medium, .large]) {
            VStack(spacing: 16) {
                Text("Profile")
                    .font(.title2.bold())
                Button("Open Settings") { showSettings = true }
                Button("Close") { showProfile = false }
            }
            .padding()
            .sheetFlow(isPresented: $showSettings, detents: [.medium, .large]) {
                VStack(spacing: 16) {
                    Text("Settings")
                        .font(.title3.bold())
                    Button("Open Detail") { showDetail = true }
                    Button("Close") { showSettings = false }
                }
                .padding()
                .sheetFlow(isPresented: $showDetail, detents: [.medium]) {
                    VStack(spacing: 12) {
                        Text("Detail")
                            .font(.headline)
                        Text("Third level nested sheet.")
                            .foregroundStyle(.secondary)
                        Button("Close") { showDetail = false }
                    }
                    .padding()
                }
            }
        }
    }
}

struct MorphSampleView: View {
    @State private var showSheet = false

    var body: some View {
        SampleScreen(
            title: "Morph & Proxy",
            subtitle: "Programmatically morph between detents."
        ) {
            Button("Present") { showSheet = true }
                .buttonStyle(.borderedProminent)
        }
        .sheetFlow(
            isPresented: $showSheet,
            configuration: SheetConfiguration(
                sheetID: "morph-sample",
                detents: [.small, .medium, .large],
                initialDetent: .small
            )
        ) {
            MorphSheetContent(isPresented: $showSheet)
        }
    }
}

private struct MorphSheetContent: View {
    @Binding var isPresented: Bool
    @Environment(\.sheetFlowProxy) private var proxy

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Current: \(proxy?.currentDetent?.id ?? "none")")
                .font(.headline)
            HStack {
                Button("Small") { proxy?.morph(to: .small) }
                Button("Medium") { proxy?.morph(to: .medium) }
                Button("Large") { proxy?.morph(to: .large) }
            }
            .buttonStyle(.bordered)
            Button("Dismiss via proxy") { proxy?.dismiss() }
                .buttonStyle(.borderedProminent)
            Spacer()
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }
}

struct ScrollSampleView: View {
    @State private var showSheet = false
    @State private var isAtTop = true

    var body: some View {
        SampleScreen(
            title: "Scroll Integration",
            subtitle: "Drag the sheet when the scroll view is at the top."
        ) {
            Button("Present Scroll Sheet") { showSheet = true }
                .buttonStyle(.borderedProminent)
        }
        .sheetFlow(isPresented: $showSheet, detents: [.medium, .large]) {
            VStack(spacing: 0) {
                Text(isAtTop ? "At top — sheet drag enabled" : "Scrolling content")
                    .font(.footnote.weight(.semibold))
                    .padding(8)
                    .frame(maxWidth: .infinity)
                    .background(Color(.secondarySystemBackground))

                ScrollView {
                    LazyVStack(spacing: 10) {
                        ForEach(0..<50, id: \.self) { index in
                            Text("Row \(index)")
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding()
                                .background(Color(.tertiarySystemBackground))
                                .clipShape(RoundedRectangle(cornerRadius: 10))
                        }
                    }
                    .padding()
                }
                .sheetFlowScrollBridge(isAtTop: $isAtTop)
            }
        }
    }
}

struct KeyboardSampleView: View {
    @State private var showSheet = false
    @State private var text = ""

    var body: some View {
        SampleScreen(
            title: "Keyboard Avoidance",
            subtitle: "Sheet resizes above the keyboard automatically."
        ) {
            Button("Present Form") { showSheet = true }
                .buttonStyle(.borderedProminent)
        }
        .sheetFlow(
            isPresented: $showSheet,
            configuration: SheetConfiguration(
                detents: [.medium, .large],
                handlesKeyboard: true
            )
        ) {
            VStack(alignment: .leading, spacing: 16) {
                Text("Sign In")
                    .font(.title2.bold())
                TextField("Email", text: $text)
                    .textFieldStyle(.roundedBorder)
                    .keyboardType(.emailAddress)
                    .textInputAutocapitalization(.never)
                SecureField("Password", text: .constant(""))
                    .textFieldStyle(.roundedBorder)
                Button("Continue") { showSheet = false }
                    .buttonStyle(.borderedProminent)
                Spacer()
            }
            .padding()
        }
    }
}

struct QueueSampleView: View {
    @State private var showLogin = false
    @State private var showPayment = false
    @State private var showConfirm = false

    var body: some View {
        SampleScreen(
            title: "Queued Sheets",
            subtitle: "Login → Payment → Confirmation in order."
        ) {
            Button("Start Flow") {
                showLogin = true
                showPayment = true
                showConfirm = true
            }
            .buttonStyle(.borderedProminent)
        }
        .sheetFlowQueued(
            isPresented: $showLogin,
            sheetID: "sample-login",
            priority: .normal,
            configuration: SheetConfiguration(sheetID: "sample-login", detents: [.medium])
        ) {
            QueueCard(title: "Login", actionTitle: "Continue") { showLogin = false }
        }
        .sheetFlowQueued(
            isPresented: $showPayment,
            sheetID: "sample-payment",
            priority: .normal,
            configuration: SheetConfiguration(sheetID: "sample-payment", detents: [.medium])
        ) {
            QueueCard(title: "Payment", actionTitle: "Pay") { showPayment = false }
        }
        .sheetFlowQueued(
            isPresented: $showConfirm,
            sheetID: "sample-confirm",
            priority: .normal,
            configuration: SheetConfiguration(sheetID: "sample-confirm", detents: [.medium])
        ) {
            QueueCard(title: "Confirmation", actionTitle: "Done") { showConfirm = false }
        }
    }
}

private struct QueueCard: View {
    let title: String
    let actionTitle: String
    let action: () -> Void

    var body: some View {
        VStack(spacing: 16) {
            Text(title).font(.title2.bold())
            Button(actionTitle, action: action)
                .buttonStyle(.borderedProminent)
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

struct MemorySampleView: View {
    @State private var showSheet = false

    var body: some View {
        SampleScreen(
            title: "Sheet Memory",
            subtitle: "Expand, dismiss, then reopen — last detent is restored."
        ) {
            Button("Present") { showSheet = true }
                .buttonStyle(.borderedProminent)
        }
        .sheetFlow(
            isPresented: $showSheet,
            configuration: SheetConfiguration(
                sheetID: "memory-demo",
                detents: [.small, .medium, .large],
                remembersPosition: true
            )
        ) {
            VStack(alignment: .leading, spacing: 12) {
                Text("Try it")
                    .font(.title3.bold())
                Text("1. Drag to large\n2. Dismiss\n3. Open again")
                    .foregroundStyle(.secondary)
                Button("Close") { showSheet = false }
                Spacer()
            }
            .padding()
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        }
    }
}
