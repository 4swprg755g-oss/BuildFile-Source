import SwiftUI
import UIKit

struct MainView: View {
    @StateObject private var logger = Logger.shared

    // Trạng thái hoạt động trang chủ chính
    @State private var isActivated: Bool = false
    @State private var statusMessage: String = "Sẵn sàng · Đã xóa kiểm tra Key"

    // Cấu hình trực tiếp trên trang chủ
    @State private var localHost: String = "127.0.0.1"
    @State private var localPort: String = "4335"
    @State private var packagePath: String = "/var/mobile/Documents/default.3105"

    // Công tắc chức năng
    @State private var enableEntitlementSeal: Bool = true
    @State private var enableRootSpawn: Bool = true
    @State private var enableRemountRW: Bool = false
    @State private var enablePatchApply: Bool = true

    private var deviceBanner: String {
        let model = UIDevice.current.model
        let ios = DeviceInfo.systemVersion
        let vendorPrefix = String(
            (UIDevice.current.identifierForVendor?.uuidString.replacingOccurrences(of: "-", with: "") ?? "SS4335FF")
                .prefix(8)
        )
        return "\(model) · iOS \(ios) · ID: \(vendorPrefix)"
    }

    var body: some View {
        NavigationView {
            ZStack {
                LinearGradient(
                    colors: [Color(hex: "09090D"), Color(hex: "111118")],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 14) {
                        headerCard
                        activationButton
                        connectionConfigCard
                        moduleSwitchesCard
                        quickToolsCard
                        liveConsoleCard
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 12)
                    .padding(.bottom, 28)
                }
            }
            .navigationBarHidden(true)
        }
        .navigationViewStyle(.stack)
        .preferredColorScheme(.dark)
        .onAppear {
            if logger.logs.isEmpty {
                logger.log("[SovereignSolitude] Vào thẳng trang chủ chính (Build 4335 · No-Key)")
                logger.log("[Bundle] \(AppDefaults.bundleIdentifier)")
            }
        }
    }

    // MARK: - Header
    private var headerCard: some View {
        VStack(spacing: 8) {
            ZStack {
                Circle()
                    .fill(Color(hex: "181820"))
                    .frame(width: 64, height: 64)
                    .overlay(
                        Circle()
                            .stroke(
                                isActivated ? Color(hex: "10B981") : Color(hex: "DC2626"),
                                lineWidth: 1.6
                            )
                    )
                    .shadow(
                        color: (isActivated ? Color(hex: "10B981") : Color(hex: "DC2626")).opacity(0.35),
                        radius: 12,
                        x: 0,
                        y: 4
                    )

                Text("SS")
                    .font(.system(size: 22, weight: .black, design: .serif))
                    .tracking(1.5)
                    .foregroundColor(.white)
            }

            Text("SOVEREIGN SOLITUDE")
                .font(.system(size: 20, weight: .heavy, design: .rounded))
                .tracking(2.2)
                .foregroundColor(.white)

            Text(statusMessage)
                .font(.system(size: 12, weight: .semibold, design: .monospaced))
                .foregroundColor(isActivated ? Color(hex: "34D399") : Color(hex: "F87171"))

            Text(deviceBanner)
                .font(.system(size: 11, design: .monospaced))
                .foregroundColor(Color(hex: "9CA3AF"))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .padding(.horizontal, 12)
        .background(Color(hex: "13131A"))
        .cornerRadius(16)
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color(hex: "272733"), lineWidth: 1.2)
        )
    }

    // MARK: - Nút kích hoạt chính
    private var activationButton: some View {
        Button(action: handleToggleActivation) {
            HStack(spacing: 10) {
                Image(systemName: isActivated ? "checkmark.shield.fill" : "bolt.fill")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(.white)

                Text(isActivated ? "ĐANG HOẠT ĐỘNG · NHẤN ĐỂ TẮT" : "KÍCH HOẠT SOVEREIGN SOLITUDE")
                    .font(.system(size: 14, weight: .bold))
                    .tracking(1.2)
                    .foregroundColor(.white)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 50)
            .background(
                LinearGradient(
                    colors: isActivated
                        ? [Color(hex: "059669"), Color(hex: "047857")]
                        : [Color(hex: "DC2626"), Color(hex: "991B1B")],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.white.opacity(0.15), lineWidth: 1)
            )
        }
    }

    // MARK: - Cấu hình kết nối & gói patch
    private var connectionConfigCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("CẤU HÌNH ENDPOINT & GÓI PATCH")
                .font(.system(size: 11, weight: .bold, design: .monospaced))
                .tracking(1.1)
                .foregroundColor(Color(hex: "9CA3AF"))

            HStack(spacing: 10) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("HOST")
                        .font(.system(size: 10, weight: .bold, design: .monospaced))
                        .foregroundColor(Color(hex: "6B7280"))
                    TextField("127.0.0.1", text: $localHost)
                        .font(.system(size: 13.5, weight: .semibold, design: .monospaced))
                        .foregroundColor(.white)
                        .padding(.horizontal, 12)
                        .frame(height: 40)
                        .background(Color(hex: "0A0A0F"))
                        .cornerRadius(10)
                        .overlay(
                            RoundedRectangle(cornerRadius: 10)
                                .stroke(Color(hex: "272733"), lineWidth: 1)
                        )
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text("PORT")
                        .font(.system(size: 10, weight: .bold, design: .monospaced))
                        .foregroundColor(Color(hex: "6B7280"))
                    TextField("4335", text: $localPort)
                        .keyboardType(.numberPad)
                        .font(.system(size: 13.5, weight: .semibold, design: .monospaced))
                        .foregroundColor(.white)
                        .padding(.horizontal, 12)
                        .frame(width: 92, height: 40)
                        .background(Color(hex: "0A0A0F"))
                        .cornerRadius(10)
                        .overlay(
                            RoundedRectangle(cornerRadius: 10)
                                .stroke(Color(hex: "272733"), lineWidth: 1)
                        )
                }
            }

            VStack(alignment: .leading, spacing: 4) {
                Text("ĐƯỜNG DẪN GÓI (.3105 / .sovereignsolitude)")
                    .font(.system(size: 10, weight: .bold, design: .monospaced))
                    .foregroundColor(Color(hex: "6B7280"))
                TextField("/var/mobile/Documents/default.3105", text: $packagePath)
                    .font(.system(size: 12.5, design: .monospaced))
                    .foregroundColor(.white)
                    .padding(.horizontal, 12)
                    .frame(height: 40)
                    .background(Color(hex: "0A0A0F"))
                    .cornerRadius(10)
                    .overlay(
                        RoundedRectangle(cornerRadius: 10)
                            .stroke(Color(hex: "272733"), lineWidth: 1)
                    )
            }
        }
        .padding(14)
        .background(Color(hex: "13131A"))
        .cornerRadius(14)
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(Color(hex: "272733"), lineWidth: 1)
        )
    }

    // MARK: - Công tắc chức năng
    private var moduleSwitchesCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("CHỨC NĂNG HỆ THỐNG")
                .font(.system(size: 11, weight: .bold, design: .monospaced))
                .tracking(1.1)
                .foregroundColor(Color(hex: "9CA3AF"))

            SovereignToggleRow(
                icon: "checkmark.seal.fill",
                title: "Entitlement Seal (4335)",
                subtitle: "Bỏ qua hardlock & mở khóa toàn bộ quyền",
                isOn: $enableEntitlementSeal
            )

            SovereignToggleRow(
                icon: "cpu.fill",
                title: "Áp dụng Patch (Patch Apply)",
                subtitle: "Nạp cấu hình trực tiếp vào tiến trình đích",
                isOn: $enablePatchApply
            )

            SovereignToggleRow(
                icon: "terminal.fill",
                title: "Khởi chạy tiến trình (Root Spawn)",
                subtitle: "Thực thi tiến trình nền từ gói cài đặt",
                isOn: $enableRootSpawn
            )

            SovereignToggleRow(
                icon: "externaldrive.fill",
                title: "Gắn phân vùng (Remount RW)",
                subtitle: "Mở quyền ghi hệ thống tệp cục bộ",
                isOn: $enableRemountRW
            )
        }
        .padding(14)
        .background(Color(hex: "13131A"))
        .cornerRadius(14)
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(Color(hex: "272733"), lineWidth: 1)
        )
    }

    // MARK: - Điều hướng công cụ phụ
    private var quickToolsCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("CÔNG CỤ MỞ RỘNG")
                .font(.system(size: 11, weight: .bold, design: .monospaced))
                .tracking(1.1)
                .foregroundColor(Color(hex: "9CA3AF"))

            HStack(spacing: 8) {
                NavigationLink(destination: MenuView()) {
                    ToolChipLabel(icon: "square.grid.2x2.fill", title: "Menu")
                }
                NavigationLink(destination: UnsandboxView()) {
                    ToolChipLabel(icon: "lock.open.fill", title: "Unsandbox")
                }
                NavigationLink(destination: PersistenceHelperView()) {
                    ToolChipLabel(icon: "arrow.clockwise.circle.fill", title: "Helper")
                }
                NavigationLink(destination: SettingsView()) {
                    ToolChipLabel(icon: "gearshape.fill", title: "Cài đặt")
                }
            }
        }
        .padding(14)
        .background(Color(hex: "13131A"))
        .cornerRadius(14)
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(Color(hex: "272733"), lineWidth: 1)
        )
    }

    // MARK: - Nhật ký hoạt động
    private var liveConsoleCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("NHẬT KÝ HOẠT ĐỘNG")
                    .font(.system(size: 11, weight: .bold, design: .monospaced))
                    .tracking(1.1)
                    .foregroundColor(Color(hex: "9CA3AF"))
                Spacer()
                Button("Xóa log") {
                    logger.logs.removeAll()
                }
                .font(.system(size: 11, weight: .semibold, design: .monospaced))
                .foregroundColor(Color(hex: "F87171"))
            }

            VStack(alignment: .leading, spacing: 4) {
                if logger.logs.isEmpty {
                    Text("// Không có nhật ký")
                        .font(.system(size: 11, design: .monospaced))
                        .foregroundColor(Color(hex: "6B7280"))
                } else {
                    ForEach(Array(logger.logs.suffix(6).enumerated()), id: \.offset) { _, entry in
                        Text(entry)
                            .font(.system(size: 11, design: .monospaced))
                            .foregroundColor(Color(hex: "E5E7EB"))
                            .lineLimit(2)
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(10)
            .background(Color(hex: "09090D"))
            .cornerRadius(10)
        }
        .padding(14)
        .background(Color(hex: "13131A"))
        .cornerRadius(14)
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(Color(hex: "272733"), lineWidth: 1)
        )
    }

    private func handleToggleActivation() {
        isActivated.toggle()
        if isActivated {
            statusMessage = "Đang hoạt động · \(localHost):\(localPort)"
            let extracted = ArchiveExtractor.extract(at: packagePath)
            let installed = InstallationManager.install(at: packagePath)
            logger.log("[Activate] Kết nối \(localHost):\(localPort) (extract=\(extracted), pkg=\(installed))")
            logger.log("[Modules] Seal=\(enableEntitlementSeal ? "ON" : "OFF"), Patch=\(enablePatchApply ? "ON" : "OFF"), Spawn=\(enableRootSpawn ? "ON" : "OFF"), RW=\(enableRemountRW ? "ON" : "OFF")")
        } else {
            statusMessage = "Đã dừng · Sẵn sàng kích hoạt lại"
            logger.log("[Activate] Đã tạm dừng phiên hoạt động")
        }
    }
}

private struct SovereignToggleRow: View {
    let icon: String
    let title: String
    let subtitle: String
    @Binding var isOn: Bool

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(isOn ? Color(hex: "34D399") : Color(hex: "F87171"))
                .frame(width: 32, height: 32)
                .background(Color(hex: "1C1C26"))
                .cornerRadius(8)

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 13.5, weight: .semibold))
                    .foregroundColor(.white)
                Text(subtitle)
                    .font(.system(size: 11))
                    .foregroundColor(Color(hex: "9CA3AF"))
            }

            Spacer()

            Toggle("", isOn: $isOn)
                .labelsHidden()
                .tint(Color(hex: "DC2626"))
        }
        .padding(.vertical, 3)
    }
}

private struct ToolChipLabel: View {
    let icon: String
    let title: String

    var body: some View {
        VStack(spacing: 5) {
            Image(systemName: icon)
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(Color(hex: "F87171"))
            Text(title)
                .font(.system(size: 11, weight: .semibold))
                .foregroundColor(.white)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
        .background(Color(hex: "1C1C26"))
        .cornerRadius(10)
        .overlay(
            RoundedRectangle(cornerRadius: 10)
                .stroke(Color(hex: "272733"), lineWidth: 1)
        )
    }
}
