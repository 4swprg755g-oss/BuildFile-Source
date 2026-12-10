import SwiftUI
import UniformTypeIdentifiers

struct MainView: View {
    @EnvironmentObject var auth: KeyAuthManager
    @EnvironmentObject var store: PatchManager
    @EnvironmentObject var logger: Logger

    @State private var showFileImporter: Bool = false
    @State private var showFullHubSheet: Bool = false
    @State private var showLogSheet: Bool = false
    @State private var showSettingsSheet: Bool = false

    private let bgDark = Color(hex: "06130D")
    private let cardDark = Color(hex: "0D2118")
    private let cardInner = Color(hex: "091811")
    private let emerald = Color(hex: "1FE37A")
    private let crimsonBg = Color(hex: "2B1218")
    private let crimsonText = Color(hex: "FF6B78")

    var body: some View {
        ZStack {
            bgDark.ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 16) {
                    topNavigationBar
                    heroHeaderCard
                    targetSelectionCard
                    actionButtonsSection
                    infoGuideCard
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
                .padding(.bottom, 28)
            }

            if store.isWorking {
                Color.black.opacity(0.55).ignoresSafeArea()
                VStack(spacing: 14) {
                    ProgressView()
                        .tint(emerald)
                        .scaleEffect(1.3)
                    Text(store.workingLabel)
                        .font(.headline)
                        .foregroundColor(.white)
                    Text(store.isVietnamese ? "Vui lòng giữ màn hình trong giây lát." : "Please keep this screen open.")
                        .font(.caption)
                        .foregroundColor(Color.white.opacity(0.7))
                }
                .padding(24)
                .background(cardDark)
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(emerald.opacity(0.35), lineWidth: 1)
                )
                .cornerRadius(20)
            }
        }
        .alert(store.alertTitle, isPresented: $store.showAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(store.alertMessage)
        }
        .fileImporter(
            isPresented: $showFileImporter,
            allowedContentTypes: [.data, .item],
            allowsMultipleSelection: false
        ) { result in
            if case .success(let urls) = result, let first = urls.first {
                store.importPatchFile(from: first)
            }
        }
        .sheet(isPresented: $showFullHubSheet) {
            Full3105HubView()
                .environmentObject(store)
                .environmentObject(logger)
        }
        .sheet(isPresented: $showLogSheet) {
            LogView()
                .environmentObject(logger)
        }
        .sheet(isPresented: $showSettingsSheet) {
            SettingsView()
                .environmentObject(auth)
                .environmentObject(store)
        }
    }

    // Top bar matching video 00:00 & 00:05.500 (5-item Menu on green shield button)
    private var topNavigationBar: some View {
        HStack {
            Menu {
                Button {
                    store.refreshInstalledStatus()
                } label: {
                    Label(
                        store.isVietnamese ? "Quét lại dữ liệu game" : "Rescan Game Data",
                        systemImage: "arrow.clockwise"
                    )
                }

                Button {
                    showFileImporter = true
                } label: {
                    Label(
                        store.isVietnamese ? "Tệp" : "Files",
                        systemImage: "folder"
                    )
                }

                Button {
                    showFullHubSheet = true
                } label: {
                    Label(
                        store.isVietnamese ? "Mở giao diện 3105 đầy đủ" : "Open Full 3105 Hub",
                        systemImage: "square.grid.2x2.fill"
                    )
                }

                Button {
                    showLogSheet = true
                } label: {
                    Label(
                        store.isVietnamese ? "Nhật ký phiên" : "Session Logs",
                        systemImage: "doc.text"
                    )
                }

                Button {
                    showSettingsSheet = true
                } label: {
                    Label(
                        store.isVietnamese ? "Cài đặt" : "Settings",
                        systemImage: "gearshape"
                    )
                }
            } label: {
                ZStack {
                    Circle()
                        .fill(cardDark)
                        .frame(width: 40, height: 40)
                        .overlay(Circle().stroke(emerald.opacity(0.35), lineWidth: 1))
                    Image(systemName: "checkmark.shield.fill")
                        .foregroundColor(emerald)
                        .font(.system(size: 16, weight: .semibold))
                }
            }

            Spacer()

            Text("Menu BIGCHANG")
                .font(.headline.bold())
                .foregroundColor(.white)

            Spacer()

            Button {
                store.isVietnamese.toggle()
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: "globe")
                        .foregroundColor(emerald)
                    Text(store.isVietnamese ? "Tiếng Việt" : "English")
                        .font(.caption.weight(.semibold))
                        .foregroundColor(.white)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(cardDark)
                .overlay(
                    Capsule().stroke(emerald.opacity(0.35), lineWidth: 1)
                )
                .clipShape(Capsule())
            }
        }
    }

    // Hero card matching video 00:00 with real BIGCHANG dragon icon
    private var heroHeaderCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .top, spacing: 12) {
                BrandLogoView()
                    .frame(width: 60, height: 60)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(emerald.opacity(0.35), lineWidth: 1)
                    )

                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text("Menu BIGCHANG")
                            .font(.title3.bold())
                            .foregroundColor(.white)
                        Spacer()
                        HStack(spacing: 5) {
                            Circle()
                                .fill(emerald)
                                .frame(width: 7, height: 7)
                            Text(store.isVietnamese ? "Sẵn sàng" : "Ready")
                                .font(.caption2.bold())
                                .foregroundColor(emerald)
                        }
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(emerald.opacity(0.14))
                        .clipShape(Capsule())
                    }

                    Text("Phát triển bởi https://t.me/BIGKER1")
                        .font(.caption.weight(.medium))
                        .foregroundColor(emerald)

                    Text(store.activePatch?.packageUUID.lowercased() ?? "4316a7be-af42-41a1-a8e8-a02e8d801f83")
                        .font(.system(size: 11, design: .monospaced))
                        .foregroundColor(Color.white.opacity(0.55))
                        .lineLimit(1)
                }
            }

            HStack(spacing: 10) {
                deviceBadge(icon: "iphone", text: "iOS \(DeviceInfo.systemVersion)")
                deviceBadge(icon: "cpu", text: DeviceInfo.machineIdentifier)
                Spacer()
                deviceBadge(icon: "key.fill", text: auth.savedKey)
            }
        }
        .padding(16)
        .background(cardDark)
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(emerald.opacity(0.25), lineWidth: 1)
        )
        .cornerRadius(20)
    }

    private func deviceBadge(icon: String, text: String) -> some View {
        HStack(spacing: 6) {
            Image(systemName: icon)
                .font(.caption2)
                .foregroundColor(emerald)
            Text(text)
                .font(.system(size: 12, weight: .medium, design: .monospaced))
                .foregroundColor(Color.white.opacity(0.85))
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(cardInner)
        .overlay(
            RoundedRectangle(cornerRadius: 10)
                .stroke(emerald.opacity(0.2), lineWidth: 1)
        )
        .cornerRadius(10)
    }

    // Target card with AimHead FFVN + AIMHEAD FFVN.3105
    private var targetSelectionCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(store.isVietnamese ? "Mục tiêu" : "Targets")
                        .font(.headline.bold())
                        .foregroundColor(.white)
                    Text(
                        store.isVietnamese
                        ? "Đã chọn \(store.selectedTargets.count) / \(store.targets.count)"
                        : "Selected \(store.selectedTargets.count) / \(store.targets.count)"
                    )
                    .font(.caption)
                    .foregroundColor(Color.white.opacity(0.6))
                }

                Spacer()

                Button {
                    store.toggleSelectAll()
                } label: {
                    HStack(spacing: 5) {
                        Image(systemName: "xmark.circle")
                        Text(
                            store.selectedTargets.count == store.targets.count
                            ? (store.isVietnamese ? "Bỏ chọn tất cả" : "Deselect All")
                            : (store.isVietnamese ? "Chọn tất cả" : "Select All")
                        )
                    }
                    .font(.caption.weight(.medium))
                    .foregroundColor(Color.white.opacity(0.8))
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(cardInner)
                    .overlay(Capsule().stroke(Color.white.opacity(0.18), lineWidth: 1))
                    .clipShape(Capsule())
                }
            }

            ForEach(store.targets) { item in
                Button {
                    store.toggleTarget(item.id)
                } label: {
                    HStack(spacing: 12) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 12)
                                .fill(emerald.opacity(0.12))
                                .frame(width: 46, height: 46)
                            Text(item.badge)
                                .font(.caption.bold())
                                .foregroundColor(emerald)
                        }

                        VStack(alignment: .leading, spacing: 3) {
                            Text(item.name)
                                .font(.subheadline.bold())
                                .foregroundColor(.white)
                            Text(item.bundleID)
                                .font(.system(size: 12, design: .monospaced))
                                .foregroundColor(Color.white.opacity(0.6))
                            HStack(spacing: 6) {
                                Text(store.activePatch?.fileName ?? "AIMHEAD FFVN.3105")
                                    .font(.caption2.bold())
                                    .foregroundColor(emerald)
                                Text("•")
                                    .font(.caption2)
                                    .foregroundColor(Color.white.opacity(0.4))
                                Text(
                                    item.isPatched
                                    ? (store.isVietnamese ? "Đã kích hoạt" : "Applied")
                                    : (item.isInstalled
                                       ? (store.isVietnamese ? "Đã cài đặt game" : "Installed")
                                       : (store.isVietnamese ? "Chưa cài đặt game" : "Not installed"))
                                )
                                .font(.caption2.weight(.medium))
                                .foregroundColor(item.isPatched ? emerald : (item.isInstalled ? emerald : Color(hex: "F5B841")))
                            }
                        }

                        Spacer()

                        Image(systemName: item.isSelected ? "checkmark.circle.fill" : "circle")
                            .font(.title3)
                            .foregroundColor(item.isSelected ? emerald : Color.white.opacity(0.3))
                    }
                    .padding(14)
                    .background(cardInner)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(item.isSelected ? emerald : emerald.opacity(0.18), lineWidth: item.isSelected ? 1.5 : 1)
                    )
                    .cornerRadius(16)
                }
            }
        }
        .padding(16)
        .background(cardDark)
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(emerald.opacity(0.22), lineWidth: 1)
        )
        .cornerRadius(20)
    }

    // Patch & Restore buttons matching video
    private var actionButtonsSection: some View {
        VStack(spacing: 12) {
            Button {
                store.applySelectedPatches()
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "bolt.shield.fill")
                    Text("Patch (\(store.selectedTargets.count))")
                        .fontWeight(.bold)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(store.selectedTargets.isEmpty ? emerald.opacity(0.35) : emerald)
                .foregroundColor(Color(hex: "04130A"))
                .cornerRadius(16)
            }
            .disabled(store.selectedTargets.isEmpty)

            Button {
                store.restoreSelectedPatches()
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "arrow.uturn.backward.circle.fill")
                    Text(store.isVietnamese ? "Hoàn tác (\(store.selectedTargets.count))" : "Restore (\(store.selectedTargets.count))")
                        .fontWeight(.bold)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(crimsonBg)
                .foregroundColor(crimsonText)
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(crimsonText.opacity(0.35), lineWidth: 1)
                )
                .cornerRadius(16)
            }
            .disabled(store.selectedTargets.isEmpty)
        }
    }

    // Information card matching video 01, 02, 03
    private var infoGuideCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(store.isVietnamese ? "Thông tin" : "Information")
                .font(.headline.bold())
                .foregroundColor(.white)

            guideRow(num: "01", text: store.isVietnamese ? "Chọn một hoặc nhiều game bên trên." : "Select one or more games above.")
            guideRow(num: "02", text: store.isVietnamese ? "Patch áp dụng bản hack, Hoàn tác khôi phục tệp gốc." : "Patch applies the mod, Restore recovers original files.")
            guideRow(num: "03", text: store.isVietnamese ? "Chỉ có thể patch các game đã cài đặt." : "Only installed games can be patched.")
        }
        .padding(16)
        .background(cardDark)
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(emerald.opacity(0.22), lineWidth: 1)
        )
        .cornerRadius(20)
    }

    private func guideRow(num: String, text: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Text(num)
                .font(.caption.bold())
                .foregroundColor(emerald)
                .frame(width: 28, height: 24)
                .background(emerald.opacity(0.14))
                .cornerRadius(7)

            Text(text)
                .font(.subheadline)
                .foregroundColor(Color.white.opacity(0.75))
        }
    }
}

// Full 3105 Hub Sheet (opened from shield menu -> "Mở giao diện 3105 đầy đủ")
struct Full3105HubView: View {
    @EnvironmentObject var store: PatchManager
    @EnvironmentObject var logger: Logger
    @Environment(\.dismiss) private var dismiss
    @State private var showImporter = false

    var body: some View {
        NavigationView {
            List {
                Section(header: Text("Gói Patch (.3105) đang hoạt động")) {
                    ForEach(store.patches) { patch in
                        Button {
                            store.selectedPatchID = patch.id
                        } label: {
                            HStack {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(patch.fileName)
                                        .font(.headline)
                                        .foregroundColor(.primary)
                                    Text("UUID: \(patch.packageUUID)")
                                        .font(.caption2)
                                        .foregroundColor(.secondary)
                                    Text("Schema v\(patch.schemaVersion) • \(patch.formattedSize) • Payload: \(patch.payloadBytes) B")
                                        .font(.caption2)
                                        .foregroundColor(.green)
                                }
                                Spacer()
                                if patch.id == store.selectedPatchID {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundColor(.green)
                                }
                            }
                        }
                    }

                    Button {
                        showImporter = true
                    } label: {
                        Label("Nhập tệp .3105 khác...", systemImage: "square.and.arrow.down")
                    }
                }

                Section(header: Text("Mở rộng mục tiêu Free Fire")) {
                    Toggle("Thêm Free Fire MAX (com.dts.freefiremax)", isOn: $store.includeFFMax)
                }
            }
            .navigationTitle("Giao diện 3105 đầy đủ")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Xong") { dismiss() }
                }
            }
            .fileImporter(
                isPresented: $showImporter,
                allowedContentTypes: [.data, .item],
                allowsMultipleSelection: false
            ) { result in
                if case .success(let urls) = result, let first = urls.first {
                    store.importPatchFile(from: first)
                }
            }
        }
    }
}
