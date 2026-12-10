import SwiftUI

@main
struct CHPTBIGCHANGREADApp: App {
    @StateObject private var auth = KeyAuthManager.shared
    @StateObject private var store = PatchManager.shared
    @StateObject private var logger = Logger.shared

    var body: some Scene {
        WindowGroup {
            Group {
                MainView()
            }
            .environmentObject(auth)
            .environmentObject(store)
            .environmentObject(logger)
            .preferredColorScheme(.light)
            .onOpenURL { url in
                store.importPatchFile(from: url)
            }
        }
    }
}
