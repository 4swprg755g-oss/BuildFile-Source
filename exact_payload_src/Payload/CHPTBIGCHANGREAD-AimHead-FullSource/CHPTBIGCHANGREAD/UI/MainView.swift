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

    var body: some View {
        ZStack {
            TunTheme.bgPage.ignoresSafeArea()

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
                Color.black.opacity(0.3).ignoresSafeArea()
                VStack(spacing: 14) {
                    ProgressView()
                        .tint(TunTheme.emerald)
                        .scaleEffect(1.3)
                    Text(store.workingLabel)
                        .font(.headline)
                        .foregroundColor(TunTheme.textPrimary)
                    Text(store.isVietnamese ? "Vui lòng giữ màn hình trong giây lát." : "Please keep this screen open.")
                        .font(.caption)
                        .foregroundColor(TunTheme.textSecondary)
                }
                .padding(24)
                .background(TunTheme.cardWhite)
                .overlay(
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .stroke(TunTheme.borderLight, lineWidth: 1)
                )
                .cornerRadius(20)
                .shadow(color: Color.black.opacity(0.12), radius: 20)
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
                .preferredColorScheme(.light)
        }
        .sheet(isPresented: $showLogSheet) {
            LogView()
                .environmentObject(logger)
                .preferredColorScheme(.light)
        }
        .sheet(isPresented: $showSettingsSheet) {
            SettingsView()
                .environmentObject(auth)
                .environmentObject(store)
                .preferredColorScheme(.light)
        }
    }

    // Top bar with 5-item Shield Menu, "Tun" title, and Language pill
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
                        store.isVietnamese ? "Tệp (.3105)" : "Files (.3105)",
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
                        store.isVietnamese ? "Cài đặt & Đổi Key" : "Settings & Key",
                        systemImage: "gearshape"
                    )
                }
            } label: {
                ZStack {
                    Circle()
                        .fill(TunTheme.cardWhite)
                        .frame(width: 40, height: 40)
                        .overlay(Circle().stroke(TunTheme.borderLight, lineWidth: 1))
                        .shadow(color: Color.black.opacity(0.04), radius: 4, x: 0, y: 2)
                    Image(systemName: "checkmark.shield.fill")
                        .foregroundColor(TunTheme.emerald)
                        .font(.system(size: 16, weight: .semibold))
                }
            }

            Spacer()

            Text("Tun")
                .font(.headline.bold())
                .foregroundColor(TunTheme.textPrimary)

            Spacer()

            Button {
                store.isVietnamese.toggle()
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: "globe")
                        .foregroundColor(TunTheme.emerald)
                    Text(store.isVietnamese ? "Tiếng Việt" : "English")
                        .font(.caption.weight(.semibold))
                        .foregroundColor(TunTheme.textPrimary)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(TunTheme.cardWhite)
                .overlay(
                    Capsule().stroke(TunTheme.borderLight, lineWidth: 1)
                )
                .clipShape(Capsule())
                .shadow(color: Color.black.opacity(0.04), radius: 4, x: 0, y: 2)
            }
        }
    }

    // Hero card on white surface
    private var heroHeaderCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .top, spacing: 12) {
                BrandLogoView()
                    .frame(width: 60, height: 60)
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .stroke(TunTheme.borderLight, lineWidth: 1)
                    )

                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text("Tun")
                            .font(.title3.bold())
                            .foregroundColor(TunTheme.textPrimary)
                        Spacer()
                        HStack(spacing: 5) {
                            Circle()
                                .fill(TunTheme.emerald)
                                .frame(width: 7, height: 7)
                            Text(
                                store.hasAnyPatchedTarget
                                ? (store.isVietnamese ? "Đã chuẩn bị (\(store.formattedElapsedTime))" : "Staged (\(store.formattedElapsedTime))")
                                : (store.isVietnamese ? "Sẵn sàng" : "Ready")
                            )
                            .font(.caption2.bold())
                            .foregroundColor(TunTheme.emeraldDark)
                        }
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(TunTheme.emeraldSoft)
                        .clipShape(Capsule())
                    }

                    Text("Phát triển bởi Tun")
                        .font(.caption.weight(.semibold))
                        .foregroundColor(TunTheme.emeraldDark)

                    Text(store.activePatch?.packageUUID.lowercased() ?? "4316a7be-af42-41a1-a8e8-a02e8d801f83")
                        .font(.system(size: 11, design: .monospaced))
                        .foregroundColor(TunTheme.textSecondary)
                        .lineLimit(1)
                }
            }

            HStack(spacing: 8) {
                deviceBadge(icon: "iphone", text: "iOS \(DeviceInfo.systemVersion)")
                deviceBadge(icon: "cpu", text: DeviceInfo.machineIdentifier)
                Spacer()
                deviceBadge(icon: "key.fill", text: auth.savedKey)
            }
        }
        .padding(16)
        .background(TunTheme.cardWhite)
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(TunTheme.borderLight, lineWidth: 1)
        )
        .cornerRadius(20)
        .shadow(color: Color.black.opacity(0.04), radius: 10, x: 0, y: 4)
    }

    private func deviceBadge(icon: String, text: String) -> some View {
        HStack(spacing: 5) {
            Image(systemName: icon)
                .font(.caption2)
                .foregroundColor(TunTheme.emeraldDark)
            Text(text)
                .font(.system(size: 12, weight: .semibold, design: .monospaced))
                .foregroundColor(TunTheme.textPrimary)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(TunTheme.cardInner)
        .overlay(
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .stroke(TunTheme.borderLight, lineWidth: 1)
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
                        .foregroundColor(TunTheme.textPrimary)
                    Text(
                        store.isVietnamese
                        ? "Đã chọn \(store.selectedTargets.count) / \(store.targets.count)"
                        : "Selected \(store.selectedTargets.count) / \(store.targets.count)"
                    )
                    .font(.caption)
                    .foregroundColor(TunTheme.textSecondary)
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
                    .foregroundColor(TunTheme.textPrimary)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(TunTheme.cardInner)
                    .overlay(Capsule().stroke(TunTheme.borderLight, lineWidth: 1))
                    .clipShape(Capsule())
                }
            }

            ForEach(store.targets) { item in
                Button {
                    store.toggleTarget(item.id)
                } label: {
                    HStack(spacing: 12) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .fill(TunTheme.emeraldSoft)
                                .frame(width: 46, height: 46)
                            Text(item.badge)
                                .font(.caption.bold())
                                .foregroundColor(TunTheme.emeraldDark)
                        }

                        VStack(alignment: .leading, spacing: 3) {
                            Text(item.name)
                                .font(.subheadline.bold())
                                .foregroundColor(TunTheme.textPrimary)
                            Text(item.bundleID)
                                .font(.system(size: 12, design: .monospaced))
                                .foregroundColor(TunTheme.textSecondary)
                            HStack(spacing: 6) {
                                Text(store.activePatch?.fileName ?? "AIMHEAD FFVN.3105")
                                    .font(.caption2.bold())
                                    .foregroundColor(TunTheme.emeraldDark)
                                Text("•")
                                    .font(.caption2)
                                    .foregroundColor(TunTheme.textSecondary)
                                Text(
                                    item.isPatched
                                    ? (store.isVietnamese ? "Đã kích hoạt" : "Applied")
                                    : (item.isInstalled
                                       ? (store.isVietnamese ? "Đã cài đặt game" : "Installed")
                                       : (store.isVietnamese ? "Chưa cài đặt game" : "Not installed"))
                                )
                                .font(.caption2.weight(.semibold))
                                .foregroundColor(item.isPatched ? TunTheme.emeraldDark : (item.isInstalled ? TunTheme.emeraldDark : Color(hex: "D97706")))
                            }
                        }

                        Spacer()

                        Image(systemName: item.isSelected ? "checkmark.circle.fill" : "circle")
                            .font(.title3)
                            .foregroundColor(item.isSelected ? TunTheme.emerald : TunTheme.textSecondary.opacity(0.4))
                    }
                    .padding(14)
                    .background(item.isSelected ? TunTheme.emeraldSoft.opacity(0.45) : TunTheme.cardInner)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .stroke(item.isSelected ? TunTheme.emerald : TunTheme.borderLight, lineWidth: item.isSelected ? 1.5 : 1)
                    )
                    .cornerRadius(16)
                }
            }
        }
        .padding(16)
        .background(TunTheme.cardWhite)
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(TunTheme.borderLight, lineWidth: 1)
        )
        .cornerRadius(20)
        .shadow(color: Color.black.opacity(0.04), radius: 10, x: 0, y: 4)
    }

    // Patch & Restore buttons on white theme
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
                .background(store.selectedTargets.isEmpty ? TunTheme.emerald.opacity(0.4) : TunTheme.emerald)
                .foregroundColor(.white)
                .cornerRadius(16)
                .shadow(color: TunTheme.emerald.opacity(0.25), radius: 8, x: 0, y: 4)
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
                .background(TunTheme.crimsonBg)
                .foregroundColor(TunTheme.crimsonText)
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(TunTheme.crimsonBorder, lineWidth: 1)
                )
                .cornerRadius(16)
            }
            .disabled(store.selectedTargets.isEmpty)
        }
    }

    // Information card 01, 02, 03
    private var infoGuideCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(store.isVietnamese ? "Thông tin" : "Information")
                .font(.headline.bold())
                .foregroundColor(TunTheme.textPrimary)

            guideRow(num: "01", text: store.isVietnamese ? "Chọn một hoặc nhiều game bên trên." : "Select one or more games above.")
            guideRow(num: "02", text: store.isVietnamese ? "Patch áp dụng bản hack, Hoàn tác khôi phục tệp gốc." : "Patch applies the mod, Restore recovers original files.")
            guideRow(num: "03", text: store.isVietnamese ? "Chỉ có thể patch các game đã cài đặt." : "Only installed games can be patched.")
        }
        .padding(16)
        .background(TunTheme.cardWhite)
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(TunTheme.borderLight, lineWidth: 1)
        )
        .cornerRadius(20)
        .shadow(color: Color.black.opacity(0.04), radius: 10, x: 0, y: 4)
    }

    private func guideRow(num: String, text: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Text(num)
                .font(.caption.bold())
                .foregroundColor(TunTheme.emeraldDark)
                .frame(width: 28, height: 24)
                .background(TunTheme.emeraldSoft)
                .cornerRadius(7)

            Text(text)
                .font(.subheadline)
                .foregroundColor(TunTheme.textSecondary)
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
                Section(header: Text("Cấu hình AimHead FFVN (.3105)")) {
                    Toggle("Khóa tâm vùng đầu (AimHead Lock)", isOn: $store.aimHeadLock)
                        .tint(TunTheme.emerald)
                    Toggle("Ưu tiên tỷ lệ Headshot (bone_Head)", isOn: $store.headshotPriority)
                        .tint(TunTheme.emerald)
                    Toggle("Chống reset cấu hình (Anti-Reset)", isOn: $store.antiResetConfig)
                        .tint(TunTheme.emerald)

                    VStack(alignment: .leading, spacing: 6) {
                        HStack {
                            Text("Góc quét FOV AimHead")
                            Spacer()
                            Text("\(Int(store.aimFov))°")
                                .font(.caption.bold())
                                .foregroundColor(TunTheme.emeraldDark)
                        }
                        Slider(value: $store.aimFov, in: 30...180, step: 5)
                            .tint(TunTheme.emerald)
                    }

                    VStack(alignment: .leading, spacing: 6) {
                        HStack {
                            Text("Độ mượt kéo tâm (Smoothness)")
                            Spacer()
                            Text("\(Int(store.aimSmoothness))%")
                                .font(.caption.bold())
                                .foregroundColor(TunTheme.emeraldDark)
                        }
                        Slider(value: $store.aimSmoothness, in: 10...100, step: 2)
                            .tint(TunTheme.emerald)
                    }
                }

                Section(header: Text("Gói Patch (.3105) đang hoạt động")) {
                    ForEach(store.patches) { patch in
                        Button {
                            store.selectedPatchID = patch.id
                        } label: {
                            HStack {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(patch.fileName)
                                        .font(.headline)
                                        .foregroundColor(TunTheme.textPrimary)
                                    Text("UUID: \(patch.packageUUID)")
                                        .font(.caption2)
                                        .foregroundColor(TunTheme.textSecondary)
                                    Text("Schema v\(patch.schemaVersion) • \(patch.formattedSize) • Payload: \(patch.payloadBytes) B")
                                        .font(.caption2)
                                        .foregroundColor(TunTheme.emeraldDark)
                                }
                                Spacer()
                                if patch.id == store.selectedPatchID {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundColor(TunTheme.emerald)
                                }
                            }
                        }
                    }

                    Button {
                        showImporter = true
                    } label: {
                        Label("Nhập tệp .3105 khác...", systemImage: "square.and.arrow.down")
                            .foregroundColor(TunTheme.emeraldDark)
                    }
                }

                Section(header: Text("Mở rộng mục tiêu Free Fire")) {
                    Toggle("Thêm Free Fire MAX (com.dts.freefiremax)", isOn: $store.includeFFMax)
                        .tint(TunTheme.emerald)
                }
            }
            .navigationTitle("Tun • AimHead 3105")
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
