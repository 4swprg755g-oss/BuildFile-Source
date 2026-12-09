import SwiftUI

struct TrollHelperOTAView: View {
    @State private var statusText: String = "ProxyIPA OB55 - Crack by tele: @nquangios Ready"

    var body: some View {
        NavigationView {
            VStack(spacing: 16) {
                Text("ProxyIPA OB55 - Crack by tele: @nquangios")
                    .font(.title2.bold())
                Text(statusText)
                    .font(.footnote)
                    .foregroundColor(.secondary)
                Button("Execute") {
                    Logger.shared.log("[TrollHelperOTAView] triggered")
                }
                .buttonStyle(.borderedProminent)
            }
            .padding()
            .navigationTitle("TrollHelperOTA")
        }
    }
}