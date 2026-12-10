import SwiftUI
import UIKit

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        self.init(
            .sRGB,
            red: Double((int >> 16) & 0xFF) / 255.0,
            green: Double((int >> 8) & 0xFF) / 255.0,
            blue: Double(int & 0xFF) / 255.0,
            opacity: 1.0
        )
    }
}

enum TunTheme {
    static let bgPage = Color(hex: "F5F7FA")
    static let cardWhite = Color(hex: "FFFFFF")
    static let cardInner = Color(hex: "F1F5F9")
    static let borderLight = Color(hex: "E2E8F0")
    static let textPrimary = Color(hex: "0F172A")
    static let textSecondary = Color(hex: "64748B")
    static let emerald = Color(hex: "10B981")
    static let emeraldDark = Color(hex: "059669")
    static let emeraldSoft = Color(hex: "ECFDF5")
    static let crimsonBg = Color(hex: "FEF2F2")
    static let crimsonText = Color(hex: "DC2626")
    static let crimsonBorder = Color(hex: "FECACA")
}

struct BrandLogoView: View {
    var body: some View {
        if let uiImg = UIImage(named: "MenuLogo")
            ?? Bundle.main.path(forResource: "MenuLogo", ofType: "png").flatMap({ UIImage(contentsOfFile: $0) }) {
            Image(uiImage: uiImg)
                .resizable()
                .scaledToFill()
        } else {
            ZStack {
                TunTheme.emeraldSoft
                Image(systemName: "bolt.shield.fill")
                    .font(.title2)
                    .foregroundColor(TunTheme.emerald)
            }
        }
    }
}
