import SwiftUI

struct CreditsView: View {
    @State private var statusText: String = "Tun AimHead Ready"

    var body: some View {
        NavigationView {
            VStack(spacing: 16) {
                Text("Tun AimHead")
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