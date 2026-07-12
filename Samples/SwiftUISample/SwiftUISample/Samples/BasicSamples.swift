import SheetFlow
import SwiftUI

struct BasicSampleView: View {
    @State private var showSheet = false

    var body: some View {
        SampleScreen(
            title: "Basic Sheet",
            subtitle: "Minimal presentation with default configuration."
        ) {
            Button("Present Sheet") { showSheet = true }
                .buttonStyle(.borderedProminent)
        }
        .sheetFlow(isPresented: $showSheet) {
            VStack(spacing: 16) {
                Text("Hello SheetFlow")
                    .font(.title2.bold())
                Text("Presented with the default medium/large detents.")
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.secondary)
                Button("Dismiss") { showSheet = false }
                    .buttonStyle(.borderedProminent)
            }
            .padding()
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        }
    }
}

struct DetentsSampleView: View {
    @State private var showSheet = false

    var body: some View {
        SampleScreen(
            title: "Multiple Detents",
            subtitle: "Drag between small, medium, and large snap points."
        ) {
            Button("Present") { showSheet = true }
                .buttonStyle(.borderedProminent)
        }
        .sheetFlow(
            isPresented: $showSheet,
            detents: [.small, .medium, .large]
        ) {
            VStack(alignment: .leading, spacing: 12) {
                Text("Snap Points")
                    .font(.title3.bold())
                Text("Drag the sheet or swipe quickly to move between sizes.")
                    .foregroundStyle(.secondary)
                Spacer()
            }
            .padding()
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        }
    }
}

struct FloatingSampleView: View {
    @State private var showSheet = false

    var body: some View {
        SampleScreen(
            title: "Floating Sheet",
            subtitle: "Inset card style with elevated shadow."
        ) {
            Button("Present Floating") { showSheet = true }
                .buttonStyle(.borderedProminent)
        }
        .sheetFlow(
            isPresented: $showSheet,
            configuration: .floating(detents: [.medium, .large])
        ) {
            VStack(spacing: 12) {
                Text("Floating")
                    .font(.title2.bold())
                Text("Uses SheetConfiguration.floating().")
                    .foregroundStyle(.secondary)
                Button("Close") { showSheet = false }
            }
            .padding()
        }
    }
}

struct FullScreenSampleView: View {
    @State private var showSheet = false

    var body: some View {
        SampleScreen(
            title: "Full Screen",
            subtitle: "Edge-to-edge sheet covering the entire screen."
        ) {
            Button("Present Full Screen") { showSheet = true }
                .buttonStyle(.borderedProminent)
        }
        .sheetFlow(
            isPresented: $showSheet,
            configuration: .fullScreen()
        ) {
            ZStack(alignment: .topTrailing) {
                LinearGradient(
                    colors: [.blue.opacity(0.35), .cyan.opacity(0.25)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()

                VStack(spacing: 16) {
                    Text("Full Screen Sheet")
                        .font(.largeTitle.bold())
                    Text("Great for immersive flows.")
                        .foregroundStyle(.secondary)
                    Button("Close") { showSheet = false }
                        .buttonStyle(.borderedProminent)
                }
                .padding(.top, 80)
            }
        }
    }
}
