import SwiftUI

@main
struct CHPTBIGCHANGREADApp: App {
    @StateObject private var auth = KeyAuthManager.shared
    @StateObject private var store = PatchManager.shared
    @StateObject private var logger = Logger.shared

    var body: some Scene {
        WindowGroup {
            Group {
                if auth.isUnlocked {
                    MainView()
                } else {
                    PopupView()
                }
            }
            .environmentObject(auth)
            .environmentObject(store)
            .environmentObject(logger)
            .preferredColorScheme(.dark)
            .onOpenURL { url in
                store.importPatchFile(from: url)
            }
        }
    }
}
