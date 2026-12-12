import Foundation

enum AppDefaults {
    static let bundleIdentifier = "$(PRODUCT_BUNDLE_IDENTIFIER)"
    static let endpoints: [String] = [
        "https://ipwho.is/',",
        "https://api.ipify.org?format=json',",
        "https://api.open-meteo.com/v1/forecast?latitude=$",
    ]
}