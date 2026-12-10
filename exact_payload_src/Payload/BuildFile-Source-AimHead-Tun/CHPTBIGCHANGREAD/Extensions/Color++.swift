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

struct BrandLogoView: View {
    var body: some View {
        if let uiImg = UIImage(named: "MenuLogo")
            ?? Bundle.main.path(forResource: "MenuLogo", ofType: "png").flatMap({ UIImage(contentsOfFile: $0) }) {
            Image(uiImage: uiImg)
                .resizable()
                .scaledToFill()
        } else {
            ZStack {
                Color(hex: "12422A")
                Image(systemName: "bolt.shield.fill")
                    .font(.title2)
                    .foregroundColor(Color(hex: "1FE37A"))
            }
        }
    }
}
