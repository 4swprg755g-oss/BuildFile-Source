import SwiftUI
import UniformTypeIdentifiers

struct MainView: View {
    @EnvironmentObject var auth: KeyAuthManager
    @EnvironmentObject var store: PatchManager
    @EnvironmentObject var logger: Logger

    @State private var showFileImporter: Bool = false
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
                    patchPackageCard
                    targetSelectionCard
                    actionButtonsSection
                    infoGuideCard
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
                .padding(.bottom, 28)
            }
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

    private var topNavigationBar: some View {
        HStack {
            Button {
                showSettingsSheet = true
            } label: {
                ZStack {
                    Circle()
                        .fill(cardDark)
                        .frame(width: 38, height: 38)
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

    private var heroHeaderCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .top, spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Color(hex: "140C1C"))
                        .frame(width: 58, height: 58)
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(emerald.opacity(0.35), lineWidth: 1)
                        )
                    Image(systemName: "flame.fill")
                        .font(.system(size: 26, weight: .bold))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [Color(hex: "FF4FD8"), emerald],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                }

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
                deviceBadge(icon: "key.fill", text: "Key: \(auth.savedKey)")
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

    private var patchPackageCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(store.isVietnamese ? "Tệp Patch (.3105)" : "Patch Package (.3105)")
                        .font(.headline.bold())
                        .foregroundColor(.white)
                    Text(store.isVietnamese ? "Đã tích hợp sẵn vào mục Patch" : "Loaded in Patch slot")
                        .font(.caption)
                        .foregroundColor(Color.white.opacity(0.6))
                }
                Spacer()
                Button {
                    showFileImporter = true
                } label: {
                    HStack(spacing: 5) {
                        Image(systemName: "plus.circle.fill")
                        Text(store.isVietnamese ? "Thêm file" : "Import")
                    }
                    .font(.caption.weight(.semibold))
                    .foregroundColor(emerald)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(emerald.opacity(0.14))
                    .clipShape(Capsule())
                }
            }

            ForEach(store.patches) { patch in
                let isCurrent = patch.id == store.selectedPatchID
                Button {
                    store.selectedPatchID = patch.id
                } label: {
                    HStack(spacing: 12) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 10)
                                .fill(emerald.opacity(0.15))
                                .frame(width: 40, height: 40)
                            Text("3105")
                                .font(.caption2.bold())
                                .foregroundColor(emerald)
                        }

                        VStack(alignment: .leading, spacing: 3) {
                            Text(patch.fileName)
                                .font(.subheadline.bold())
                                .foregroundColor(.white)
                            Text("\(patch.formattedSize) • Schema v\(patch.schemaVersion) • 3105PATCH")
                                .font(.caption2)
                                .foregroundColor(Color.white.opacity(0.6))
                        }

                        Spacer()

                        Image(systemName: isCurrent ? "checkmark.circle.fill" : "circle")
                            .font(.title3)
                            .foregroundColor(isCurrent ? emerald : Color.white.opacity(0.35))
                    }
                    .padding(12)
                    .background(cardInner)
                    .overlay(
                        RoundedRectangle(cornerRadius: 14)
                            .stroke(isCurrent ? emerald : emerald.opacity(0.18), lineWidth: isCurrent ? 1.5 : 1)
                    )
                    .cornerRadius(14)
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
                                .frame(width: 44, height: 44)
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
                            Text(
                                item.isPatched
                                ? (store.isVietnamese ? "Đã áp dụng patch" : "Patch applied")
                                : (item.isInstalled
                                   ? (store.isVietnamese ? "Đã cài đặt game" : "Game installed")
                                   : (store.isVietnamese ? "Chưa cài đặt game" : "Game not installed"))
                            )
                            .font(.caption2.weight(.medium))
                            .foregroundColor(item.isPatched ? emerald : (item.isInstalled ? emerald : Color(hex: "F5B841")))
                        }

                        Spacer()

                        Image(systemName: item.isSelected ? "checkmark.circle.fill" : "circle")
                            .font(.title3)
                            .foregroundColor(item.isSelected ? emerald : Color.white.opacity(0.3))
                    }
                    .padding(12)
                    .background(cardInner)
                    .overlay(
                        RoundedRectangle(cornerRadius: 14)
                            .stroke(item.isSelected ? emerald : emerald.opacity(0.15), lineWidth: item.isSelected ? 1.5 : 1)
                    )
                    .cornerRadius(14)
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

    private var actionButtonsSection: some View {
        VStack(spacing: 12) {
            if let banner = store.statusBanner {
                HStack(spacing: 8) {
                    Image(systemName: "checkmark.seal.fill")
                        .foregroundColor(emerald)
                    Text(banner)
                        .font(.caption.weight(.medium))
                        .foregroundColor(.white)
                    Spacer()
                }
                .padding(12)
                .background(emerald.opacity(0.14))
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(emerald.opacity(0.4), lineWidth: 1)
                )
                .cornerRadius(12)
            }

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
                .background(emerald)
                .foregroundColor(Color(hex: "04130A"))
                .cornerRadius(16)
            }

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
        }
    }

    private var infoGuideCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(store.isVietnamese ? "Thông tin" : "Information")
                    .font(.headline.bold())
                    .foregroundColor(.white)
                Spacer()
                Button {
                    showLogSheet = true
                } label: {
                    Text("Nhật ký (\(logger.logs.count))")
                        .font(.caption.weight(.semibold))
                        .foregroundColor(emerald)
                }
            }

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
