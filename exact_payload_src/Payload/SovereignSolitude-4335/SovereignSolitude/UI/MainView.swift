import SwiftUI

/// Demo home screen for the supplied source project.
/// This screen does not contact a licensing server or claim to unlock paid features.
struct MainView: View {
    @State private var statusText = "Demo mode • Ready"

    private let columns = [GridItem(.flexible()), GridItem(.flexible())]

    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient(
                    colors: [Color(hex: "080D18"), Color(hex: "111D31"), Color(hex: "080D18")],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 22) {
                        VStack(spacing: 8) {
                            Image(systemName: "shield.lefthalf.filled")
                                .font(.system(size: 42, weight: .semibold))
                                .foregroundStyle(Color(hex: "45AEFF"))
                                .padding(18)
                                .background(Circle().fill(Color.white.opacity(0.08)))
                            Text("SOVEREIGN SOLITUDE")
                                .font(.title2.weight(.heavy))
                                .tracking(1.2)
                                .foregroundStyle(.white)
                            Text("HOME • DEVELOPMENT DEMO")
                                .font(.caption.weight(.semibold))
                                .tracking(2)
                                .foregroundStyle(Color(hex: "70BFFF"))
                        }
                        .padding(.top, 28)

                        HStack(spacing: 10) {
                            Circle().fill(Color.green).frame(width: 8, height: 8)
                            Text(statusText)
                                .font(.subheadline.monospaced())
                                .foregroundStyle(.white.opacity(0.85))
                            Spacer()
                            Text("LOCAL")
                                .font(.caption2.bold())
                                .foregroundStyle(Color(hex: "70BFFF"))
                        }
                        .padding(14)
                        .background(.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 14))
                        .overlay(RoundedRectangle(cornerRadius: 14).stroke(.white.opacity(0.12)))

                        LazyVGrid(columns: columns, spacing: 12) {
                            homeTile("Main", detail: "Main screen", icon: "house.fill") {
                                MainFeatureView(title: "Main")
                            }
                            homeTile("Menu", detail: "App menu", icon: "square.grid.2x2.fill") {
                                MenuView()
                            }
                            homeTile("Settings", detail: "Preferences", icon: "gearshape.fill") {
                                SettingsView()
                            }
                            homeTile("Logs", detail: "Activity log", icon: "text.alignleft") {
                                LogView()
                            }
                            homeTile("Credits", detail: "About project", icon: "info.circle.fill") {
                                CreditsView()
                            }
                            homeTile("Unsandbox", detail: "Development tool", icon: "shippingbox.fill") {
                                UnsandboxView()
                            }
                        }

                        Button {
                            Logger.shared.log("[Demo] Home action tapped")
                            statusText = "Demo action recorded locally"
                        } label: {
                            Label("TEST LOCAL ACTION", systemImage: "play.fill")
                                .font(.headline.weight(.bold))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 17)
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(Color(hex: "168BE0"))

                        Text("Demo build: no key entry or remote activation is implemented in this sample.")
                            .font(.footnote)
                            .multilineTextAlignment(.center)
                            .foregroundStyle(.white.opacity(0.55))
                            .padding(.horizontal, 12)
                    }
                    .padding(.horizontal, 18)
                    .padding(.bottom, 28)
                }
            }
            .toolbar(.hidden, for: .navigationBar)
        }
        .preferredColorScheme(.dark)
    }

    private func homeTile<Destination: View>(
        _ title: String,
        detail: String,
        icon: String,
        @ViewBuilder destination: @escaping () -> Destination
    ) -> some View {
        NavigationLink {
            destination()
        } label: {
            VStack(alignment: .leading, spacing: 12) {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundStyle(Color(hex: "65BDFF"))
                Text(title)
                    .font(.headline.weight(.bold))
                    .foregroundStyle(.white)
                Text(detail)
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.55))
            }
            .frame(maxWidth: .infinity, minHeight: 104, alignment: .leading)
            .padding(15)
            .background(.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 16))
            .overlay(RoundedRectangle(cornerRadius: 16).stroke(.white.opacity(0.12)))
        }
        .buttonStyle(.plain)
    }
}

private struct MainFeatureView: View {
    let title: String
    var body: some View {
        NavigationStack {
            VStack(spacing: 12) {
                Image(systemName: "house.fill")
                    .font(.system(size: 38))
                    .foregroundStyle(.blue)
                Text("SOVEREIGN SOLITUDE")
                    .font(.title2.bold())
                Text("Development demo screen")
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color(.systemBackground))
            .navigationTitle(title)
        }
    }
}
