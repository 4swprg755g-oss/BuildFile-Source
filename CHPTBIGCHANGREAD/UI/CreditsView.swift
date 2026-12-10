import SwiftUI

struct CreditsView: View {
    @State private var statusText: String = "Menu BIGCHANG Ready"

    var body: some View {
        NavigationView {
            VStack(spacing: 16) {
                Text("Menu BIGCHANG")
                    .font(.title2.bold())
                Text(statusText)
                    .font(.footnote)
                    .foregroundColor(.secondary)
                Button("Execute") {
                    Logger.shared.log("[CreditsView] triggered")
                }
                .buttonStyle(.borderedProminent)
            }
            .padding()
            .navigationTitle("Credits")
        }
    }
}