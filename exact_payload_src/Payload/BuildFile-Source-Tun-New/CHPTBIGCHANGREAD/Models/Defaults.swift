import Foundation
import SwiftUI

enum AppDefaults {
    static let bundleIdentifier = "com.apple.mobile.MobileHouseArrest"
    static let appName = "Menu BIGCHANG"
    static let developerURL = "https://t.me/BIGKER1"
    static let validKeys: [String] = ["tun"]
    static let bundledPatchFiles: [String] = ["AIMHEAD FFVN.3105"]
    static let endpoints: [String] = [
        "https://github.com/YangJiiii/3105",
        "https://raw.githubusercontent.com/YangJiiii/3105-repo/main/sources.json",
        "https://t.me/BIGKER1"
    ]
}

final class KeyAuthManager: ObservableObject {
    static let shared = KeyAuthManager()

    @AppStorage("tun_is_unlocked") var isUnlocked: Bool = false
    @AppStorage("tun_saved_key") var savedKey: String = ""
    @Published var lastError: String? = nil

    func verifyKey(_ rawInput: String) -> Bool {
        let cleaned = rawInput.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleaned.isEmpty else {
            lastError = "Vui lòng nhập key kích hoạt."
            return false
        }
        if AppDefaults.validKeys.contains(cleaned.lowercased()) {
            savedKey = cleaned
            lastError = nil
            withAnimation(.easeInOut(duration: 0.25)) {
                isUnlocked = true
            }
            Logger.shared.log("[Auth] Đã kích hoạt thành công với key: \(cleaned)")
            return true
        } else {
            lastError = "Key không hợp lệ. Vui lòng kiểm tra lại."
            Logger.shared.log("[Auth] Nhập sai key: \(cleaned)")
            return false
        }
    }

    func lockApp() {
        withAnimation(.easeInOut(duration: 0.2)) {
            isUnlocked = false
            savedKey = ""
        }
        Logger.shared.log("[Auth] Đã khóa phiên đăng nhập.")
    }
}

struct PatchPackageInfo: Identifiable, Equatable {
    let id: String
    let fileName: String
    let fileURL: URL
    let packageUUID: String
    let schemaVersion: Int
    let isPasswordProtected: Bool
    let payloadBytes: Int
    let totalBytes: Int

    var formattedSize: String {
        ByteCountFormatter.string(fromByteCount: Int64(totalBytes), countStyle: .file)
    }
}

struct GameTargetItem: Identifiable, Equatable {
    let id: String
    let badge: String
    let name: String
    let bundleID: String
    let urlScheme: String
    var isSelected: Bool
    var isInstalled: Bool
    var isPatched: Bool
}

final class PatchManager: ObservableObject {
    static let shared = PatchManager()

    @Published var patches: [PatchPackageInfo] = []
    @Published var selectedPatchID: String = ""
    @Published var targets: [GameTargetItem] = [
        GameTargetItem(
            id: "ffvn",
            badge: "FF",
            name: "Free Fire VN",
            bundleID: "com.dts.freefireth",
            urlScheme: "freefireth://",
            isSelected: true,
            isInstalled: false,
            isPatched: false
        ),
        GameTargetItem(
            id: "ffmax",
            badge: "MAX",
            name: "Free Fire MAX",
            bundleID: "com.dts.freefiremax",
            urlScheme: "freefiremax://",
            isSelected: false,
            isInstalled: false,
            isPatched: false
        ),
        GameTargetItem(
            id: "kgvn",
            badge: "VN",
            name: "Liên Quân Mobile VN",
            bundleID: "com.garena.game.kgvn",
            urlScheme: "garenakgvn://",
            isSelected: false,
            isInstalled: false,
            isPatched: false
        )
    ]
    @Published var isVietnamese: Bool = true
    @Published var statusBanner: String? = nil

    private var patchesDirectory: URL {
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let dir = docs.appendingPathComponent("Patches", isDirectory: true)
        if !FileManager.default.fileExists(atPath: dir.path) {
            try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        }
        return dir
    }

    init() {
        installBundledPatchesIfNeeded()
        reloadPatches()
        refreshInstalledStatus()
    }

    func installBundledPatchesIfNeeded() {
        for name in AppDefaults.bundledPatchFiles {
            let ext = (name as NSString).pathExtension
            let base = (name as NSString).deletingPathExtension
            let bundleURL = Bundle.main.url(forResource: base, withExtension: ext, subdirectory: "Patches")
                ?? Bundle.main.url(forResource: base, withExtension: ext)
            guard let srcURL = bundleURL else { continue }
            let dstURL = patchesDirectory.appendingPathComponent(name)
            if !FileManager.default.fileExists(atPath: dstURL.path) {
                do {
                    try FileManager.default.copyItem(at: srcURL, to: dstURL)
                    Logger.shared.log("[PatchStore] Đã nạp gói patch mặc định: \(name)")
                } catch {
                    Logger.shared.log("[PatchStore] Lỗi chép gói patch: \(error.localizedDescription)")
                }
            }
        }
    }

    func reloadPatches() {
        var loaded: [PatchPackageInfo] = []
        let files = (try? FileManager.default.contentsOfDirectory(at: patchesDirectory, includingPropertiesForKeys: nil)) ?? []
        for url in files where url.pathExtension.lowercased() == "3105" {
            if let info = parse3105Patch(at: url) {
                loaded.append(info)
            }
        }
        loaded.sort { $0.fileName < $1.fileName }
        patches = loaded
        if selectedPatchID.isEmpty || !loaded.contains(where: { $0.id == selectedPatchID }) {
            selectedPatchID = loaded.first?.id ?? ""
        }
    }

    func parse3105Patch(at url: URL) -> PatchPackageInfo? {
        guard let data = try? Data(contentsOf: url), data.count > 16 else { return nil }
        let magic = Data("3105PATCH\0".utf8)
        let plistData: Data
        if data.prefix(10) == magic {
            plistData = data.subdata(in: 10..<data.count)
        } else {
            plistData = data
        }
        guard let dict = try? PropertyListSerialization.propertyList(from: plistData, options: [], format: nil) as? [String: Any] else {
            return nil
        }
        let pkgUUID = (dict["packageID"] as? String) ?? UUID().uuidString.uppercased()
        let schema = (dict["schemaVersion"] as? Int) ?? 3
        let protected = (dict["isPasswordProtected"] as? Bool) ?? false
        let payloadLen = (dict["encryptedPayload"] as? Data)?.count ?? data.count
        return PatchPackageInfo(
            id: url.lastPathComponent,
            fileName: url.lastPathComponent,
            fileURL: url,
            packageUUID: pkgUUID,
            schemaVersion: schema,
            isPasswordProtected: protected,
            payloadBytes: payloadLen,
            totalBytes: data.count
        )
    }

    func importPatchFile(from externalURL: URL) {
        let accessed = externalURL.startAccessingSecurityScopedResource()
        defer {
            if accessed { externalURL.stopAccessingSecurityScopedResource() }
        }
        let dstURL = patchesDirectory.appendingPathComponent(externalURL.lastPathComponent)
        do {
            if FileManager.default.fileExists(atPath: dstURL.path) {
                try FileManager.default.removeItem(at: dstURL)
            }
            try FileManager.default.copyItem(at: externalURL, to: dstURL)
            reloadPatches()
            selectedPatchID = externalURL.lastPathComponent
            statusBanner = "Đã thêm gói patch: \(externalURL.lastPathComponent)"
            Logger.shared.log("[Import] Đã nhập file patch: \(externalURL.lastPathComponent)")
        } catch {
            statusBanner = "Không thể đọc file: \(error.localizedDescription)"
            Logger.shared.log("[Import] Lỗi nhập file: \(error.localizedDescription)")
        }
    }

    func refreshInstalledStatus() {
        for idx in targets.indices {
            if let url = URL(string: targets[idx].urlScheme), UIApplication.shared.canOpenURL(url) {
                targets[idx].isInstalled = true
            } else {
                targets[idx].isInstalled = false
            }
        }
    }

    var selectedTargets: [GameTargetItem] {
        targets.filter { $0.isSelected }
    }

    var activePatch: PatchPackageInfo? {
        patches.first(where: { $0.id == selectedPatchID }) ?? patches.first
    }

    func toggleSelectAll() {
        let shouldSelectAll = selectedTargets.count < targets.count
        for idx in targets.indices {
            targets[idx].isSelected = shouldSelectAll
        }
    }

    func toggleTarget(_ id: String) {
        if let idx = targets.firstIndex(where: { $0.id == id }) {
            targets[idx].isSelected.toggle()
        }
    }

    func applySelectedPatches() {
        guard let patch = activePatch else {
            statusBanner = "Chưa có tệp .3105 nào được chọn."
            return
        }
        let chosen = selectedTargets
        guard !chosen.isEmpty else {
            statusBanner = "Vui lòng chọn ít nhất một game mục tiêu."
            return
        }

        let stagingDir = patchesDirectory.appendingPathComponent("ActiveStaging", isDirectory: true)
        try? FileManager.default.createDirectory(at: stagingDir, withIntermediateDirectories: true)

        for target in chosen {
            let targetStageFile = stagingDir.appendingPathComponent("\(target.bundleID).3105")
            try? FileManager.default.removeItem(at: targetStageFile)
            try? FileManager.default.copyItem(at: patch.fileURL, to: targetStageFile)
            _ = InstallationManager.install(at: targetStageFile.path)
            if let idx = targets.firstIndex(where: { $0.id == target.id }) {
                targets[idx].isPatched = true
            }
            Logger.shared.log("[Patch] Áp dụng \(patch.fileName) -> \(target.name) (\(target.bundleID))")
        }
        statusBanner = "Đã áp dụng \(patch.fileName) cho \(chosen.count) mục tiêu."
    }

    func restoreSelectedPatches() {
        let chosen = selectedTargets
        guard !chosen.isEmpty else {
            statusBanner = "Vui lòng chọn ít nhất một game để hoàn tác."
            return
        }
        let stagingDir = patchesDirectory.appendingPathComponent("ActiveStaging", isDirectory: true)
        for target in chosen {
            let targetStageFile = stagingDir.appendingPathComponent("\(target.bundleID).3105")
            try? FileManager.default.removeItem(at: targetStageFile)
            if let idx = targets.firstIndex(where: { $0.id == target.id }) {
                targets[idx].isPatched = false
            }
            Logger.shared.log("[Restore] Đã hoàn tác tệp gốc cho \(target.name) (\(target.bundleID))")
        }
        statusBanner = "Đã hoàn tác khôi phục tệp gốc cho \(chosen.count) mục tiêu."
    }
}
