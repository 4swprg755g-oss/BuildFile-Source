import Foundation
import SwiftUI

enum AppDefaults {
    static let bundleIdentifier = "com.apple.mobile.MobileHouseArrest"
    static let appName = "CHPTBIGCHANGREAD"
    static let developerName = "Tun"
    static let validKeys: [String] = ["tun"]
    static let bundledPatchFiles: [String] = ["AIMHEAD FFVN.3105"]
}

final class KeyAuthManager: ObservableObject {
    static let shared = KeyAuthManager()

    @AppStorage("tun_is_unlocked") var isUnlocked: Bool = true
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
            Logger.shared.log("[Auth] Đã xác thực key thành công: \(cleaned)")
            return true
        } else {
            lastError = "Key không chính xác. Vui lòng thử lại."
            Logger.shared.log("[Auth] Sai key: \(cleaned)")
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
    let keyFingerprintHex: String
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
    let subtitle: String
    let bundleID: String
    let urlScheme: String
    var isSelected: Bool
    var isInstalled: Bool
    var isPatched: Bool
}

final class PatchManager: ObservableObject {
    static let shared = PatchManager()

    @Published var patches: [PatchPackageInfo] = []
    @Published var selectedPatchID: String = "AIMHEAD FFVN.3105"
    @Published var targets: [GameTargetItem] = [
        GameTargetItem(
            id: "ffvn",
            badge: "FF",
            name: "AimHead FFVN",
            subtitle: "com.dts.freefireth",
            bundleID: "com.dts.freefireth",
            urlScheme: "freefireth://",
            isSelected: true,
            isInstalled: false,
            isPatched: false
        )
    ]
    @Published var includeFFMax: Bool = false {
        didSet { syncOptionalTargets() }
    }
    @Published var isVietnamese: Bool = true
    @Published var isWorking: Bool = false
    @Published var workingLabel: String = ""
    @Published var alertTitle: String = ""
    @Published var alertMessage: String = ""
    @Published var showAlert: Bool = false

    // AimHead 3105 Parameters
    @AppStorage("tun_aimhead_lock") var aimHeadLock: Bool = true
    @AppStorage("tun_headshot_priority") var headshotPriority: Bool = true
    @AppStorage("tun_anti_reset") var antiResetConfig: Bool = true
    @AppStorage("tun_aim_fov") var aimFov: Double = 95.0
    @AppStorage("tun_aim_smooth") var aimSmoothness: Double = 82.0

    // Session Active Timer
    @Published var elapsedSeconds: Int = 0
    private var timer: Timer?

    var formattedElapsedTime: String {
        let mins = elapsedSeconds / 60
        let secs = elapsedSeconds % 60
        return String(format: "%02d:%02d", mins, secs)
    }

    var hasAnyPatchedTarget: Bool {
        targets.contains(where: { $0.isPatched })
    }

    var patchesDirectory: URL {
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

    private func startSessionTimer() {
        timer?.invalidate()
        elapsedSeconds = 0
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            self?.elapsedSeconds += 1
        }
    }

    private func stopSessionTimer() {
        timer?.invalidate()
        timer = nil
        elapsedSeconds = 0
    }

    private func syncOptionalTargets() {
        if includeFFMax {
            if !targets.contains(where: { $0.id == "ffmax" }) {
                var item = GameTargetItem(
                    id: "ffmax",
                    badge: "MAX",
                    name: "AimHead FF MAX",
                    subtitle: "com.dts.freefiremax",
                    bundleID: "com.dts.freefiremax",
                    urlScheme: "freefiremax://",
                    isSelected: true,
                    isInstalled: false,
                    isPatched: false
                )
                if let u = URL(string: item.urlScheme), UIApplication.shared.canOpenURL(u) {
                    item.isInstalled = true
                }
                targets.append(item)
            }
        } else {
            targets.removeAll { $0.id == "ffmax" }
        }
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
                    Logger.shared.log("[3105] Đã nạp gói patch mặc định: \(name)")
                } catch {
                    Logger.shared.log("[3105] Lỗi nạp gói patch: \(error.localizedDescription)")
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
        let pkgUUID = (dict["packageID"] as? String) ?? "4316A7BE-AF42-41A1-A8E8-A02E8D801F83"
        let schema = (dict["schemaVersion"] as? Int) ?? 3
        let protected = (dict["isPasswordProtected"] as? Bool) ?? false
        let payloadLen = (dict["encryptedPayload"] as? Data)?.count ?? data.count
        let fpData = (dict["keyFingerprint"] as? Data) ?? Data()
        let fpHex = fpData.prefix(8).map { String(format: "%02x", $0) }.joined()
        return PatchPackageInfo(
            id: url.lastPathComponent,
            fileName: url.lastPathComponent,
            fileURL: url,
            packageUUID: pkgUUID,
            schemaVersion: schema,
            isPasswordProtected: protected,
            keyFingerprintHex: fpHex,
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
            Logger.shared.log("[Import] Đã thêm tệp: \(externalURL.lastPathComponent)")
            alertTitle = isVietnamese ? "Đã nhập gói .3105" : "Imported .3105 Package"
            alertMessage = externalURL.lastPathComponent
            showAlert = true
        } catch {
            Logger.shared.log("[Import] Lỗi: \(error.localizedDescription)")
            alertTitle = isVietnamese ? "Lỗi nhập tệp" : "Import Failed"
            alertMessage = error.localizedDescription
            showAlert = true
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
        Logger.shared.log("[Scan] Đã quét lại trạng thái cài đặt game.")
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
            alertTitle = isVietnamese ? "Patch thất bại" : "Patch Failed"
            alertMessage = isVietnamese ? "Thiếu tệp AIMHEAD FFVN.3105 trong ứng dụng." : "Missing .3105 patch payload."
            showAlert = true
            return
        }
        let chosen = selectedTargets
        guard !chosen.isEmpty else { return }

        workingLabel = isVietnamese ? "Đang chuẩn bị gói AimHead..." : "Preparing AimHead package..."
        isWorking = true

        DispatchQueue.global(qos: .userInitiated).async {
            let stagingDir = self.patchesDirectory.appendingPathComponent("ActiveStaging", isDirectory: true)
            do {
                try FileManager.default.createDirectory(at: stagingDir, withIntermediateDirectories: true)
                let configDict: [String: Any] = [
                    "brand": "CHPTBIGCHANGREAD",
                    "aimHeadLock": self.aimHeadLock,
                    "headshotPriority": self.headshotPriority,
                    "antiResetConfig": self.antiResetConfig,
                    "aimFov": self.aimFov,
                    "aimSmoothness": self.aimSmoothness,
                    "patchUUID": patch.packageUUID,
                    "mode": "sandbox-staging-only"
                ]
                let plistData = try PropertyListSerialization.data(
                    fromPropertyList: configDict, format: .xml, options: 0
                )
                try plistData.write(to: stagingDir.appendingPathComponent("aimhead_config.plist"), options: .atomic)

                for target in chosen {
                    let stagedFile = stagingDir.appendingPathComponent("\(target.bundleID).3105")
                    if FileManager.default.fileExists(atPath: stagedFile.path) {
                        try FileManager.default.removeItem(at: stagedFile)
                    }
                    try FileManager.default.copyItem(at: patch.fileURL, to: stagedFile)
                }

                DispatchQueue.main.async {
                    for target in chosen {
                        if let idx = self.targets.firstIndex(where: { $0.id == target.id }) {
                            self.targets[idx].isPatched = true
                        }
                    }
                    self.startSessionTimer()
                    self.isWorking = false
                    self.alertTitle = self.isVietnamese ? "Đã chuẩn bị gói patch" : "Patch Package Prepared"
                    self.alertMessage = self.isVietnamese
                        ? "Đã lưu gói AimHead và cấu hình trong vùng dữ liệu riêng của ứng dụng. Không có dữ liệu game nào bị sửa."
                        : "AimHead package and settings were staged in this app's private storage. No game files were modified."
                    Logger.shared.log("[Patch] Đã chuẩn bị \(patch.fileName) trong sandbox; không can thiệp game.")
                    self.showAlert = true
                }
            } catch {
                DispatchQueue.main.async {
                    self.isWorking = false
                    self.alertTitle = self.isVietnamese ? "Không thể chuẩn bị patch" : "Patch Preparation Failed"
                    self.alertMessage = error.localizedDescription
                    self.showAlert = true
                }
            }
        }
    }

    func restoreSelectedPatches() {
        let chosen = selectedTargets
        guard !chosen.isEmpty else { return }

        workingLabel = isVietnamese ? "Đang xóa gói đã chuẩn bị..." : "Removing staged package..."
        isWorking = true

        DispatchQueue.global(qos: .userInitiated).async {
            let stagingDir = self.patchesDirectory.appendingPathComponent("ActiveStaging", isDirectory: true)
            do {
                for target in chosen {
                    let stagedFile = stagingDir.appendingPathComponent("\(target.bundleID).3105")
                    if FileManager.default.fileExists(atPath: stagedFile.path) {
                        try FileManager.default.removeItem(at: stagedFile)
                    }
                }
                if self.selectedTargets.count == self.targets.count {
                    let configURL = stagingDir.appendingPathComponent("aimhead_config.plist")
                    if FileManager.default.fileExists(atPath: configURL.path) {
                        try FileManager.default.removeItem(at: configURL)
                    }
                }
                DispatchQueue.main.async {
                    for target in chosen {
                        if let idx = self.targets.firstIndex(where: { $0.id == target.id }) {
                            self.targets[idx].isPatched = false
                        }
                    }
                    if !self.hasAnyPatchedTarget { self.stopSessionTimer() }
                    self.isWorking = false
                    self.alertTitle = self.isVietnamese ? "Đã hoàn tác" : "Restore Completed"
                    self.alertMessage = self.isVietnamese
                        ? "Đã xóa các gói AimHead đã chuẩn bị khỏi vùng dữ liệu riêng của ứng dụng. Dữ liệu game không bị thay đổi."
                        : "Staged AimHead files were removed from this app's private storage. Game data was not changed."
                    Logger.shared.log("[Restore] Đã xóa gói patch trong sandbox.")
                    self.showAlert = true
                }
            } catch {
                DispatchQueue.main.async {
                    self.isWorking = false
                    self.alertTitle = self.isVietnamese ? "Hoàn tác thất bại" : "Restore Failed"
                    self.alertMessage = error.localizedDescription
                    self.showAlert = true
                }
            }
        }
    }
}
