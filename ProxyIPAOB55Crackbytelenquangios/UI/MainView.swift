import SwiftUI
import UIKit

struct MainView: View {
    @StateObject private var logger = Logger.shared

    // Trạng thái hoạt động chính
    @State private var isActive: Bool = false
    @State private var statusText: String = "Sẵn sàng · Đã bỏ qua xác thực Key"

    // Cấu hình trực tiếp trên trang chủ
    @State private var proxyHost: String = "127.0.0.1"
    @State private var proxyPort: String = "8080"
    @State private var enableLocalPairing: Bool = true
    @State private var enableAntiBanDNS: Bool = true
    @State private var enablePacketFilter: Bool = false
    @State private var enableKeepAlive: Bool = true

    private var deviceSummary: String {
        let model = UIDevice.current.model
        let osVersion = DeviceInfo.systemVersion
        let rawId = UIDevice.current.identifierForVendor?.uuidString.replacingOccurrences(of: "-", with: "") ?? "9E8E90EF"
        return "\(model) · iOS \(osVersion) · ID: \(String(rawId.prefix(8)))"
    }

    var body: some View {
        NavigationView {
            ZStack {
                LinearGradient(
                    colors: [Color(hex: "0E081C"), Color(hex: "07040F")],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()

                DiagonalGridBackground()
                    .opacity(0.08)
                    .ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 14) {
                        headerSection
                        mainPowerButton
                        proxyConfigCard
                        featureSwitchesCard
                        liveLogCard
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
                logger.log("[System] Khởi động trực tiếp trang chủ (No-Key Mode)")
                logger.log("[Bundle] \(AppDefaults.bundleIdentifier)")
            }
        }
    }

    // MARK: - Header
    private var headerSection: some View {
        VStack(spacing: 8) {
            ZStack {
                HexagonShape()
                    .fill(Color(hex: "1C1136"))
                    .frame(width: 60, height: 68)
                    .overlay(
                        HexagonShape()
                            .stroke(
                                isActive ? Color(hex: "34D399") : Color(hex: "7C3AED").opacity(0.8),
                                lineWidth: 1.5
                            )
                    )
                    .shadow(
                        color: (isActive ? Color(hex: "34D399") : Color(hex: "7C3AED")).opacity(0.35),
                        radius: 14,
                        x: 0,
                        y: 4
                    )

                Image(systemName: isActive ? "bolt.shield.fill" : "shield.lefthalf.filled")
                    .font(.system(size: 24, weight: .semibold))
                    .foregroundStyle(
                        LinearGradient(
                            colors: isActive
                                ? [Color(hex: "34D399"), Color(hex: "10B981")]
                                : [Color(hex: "C084FC"), Color(hex: "7C3AED")],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            }

            Text("PROXYIPA OB55")
                .font(.system(size: 21, weight: .heavy, design: .rounded))
                .tracking(2.0)
                .foregroundColor(.white)

            Text(statusText)
                .font(.system(size: 12, weight: .semibold, design: .monospaced))
                .foregroundColor(isActive ? Color(hex: "34D399") : Color(hex: "A855F7"))

            Text(deviceSummary)
                .font(.system(size: 11, weight: .regular, design: .monospaced))
                .foregroundColor(Color(hex: "9CA3AF"))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .padding(.horizontal, 12)
        .background(Color(hex: "120C22").opacity(0.92))
        .cornerRadius(16)
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color(hex: "312154"), lineWidth: 1.2)
        )
    }

    // MARK: - Nút kích hoạt chính
    private var mainPowerButton: some View {
        Button(action: toggleService) {
            HStack(spacing: 10) {
                Image(systemName: isActive ? "power.circle.fill" : "bolt.fill")
                    .font(.system(size: 17, weight: .bold))
                    .foregroundColor(isActive ? .white : Color(hex: "FBBF24"))

                Text(isActive ? "ĐANG CHẠY · NHẤN ĐỂ DỪNG" : "KÍCH HOẠT PROXY NGAY")
                    .font(.system(size: 14.5, weight: .bold))
                    .tracking(1.3)
                    .foregroundColor(.white)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 50)
            .background(
                LinearGradient(
                    colors: isActive
                        ? [Color(hex: "059669"), Color(hex: "047857")]
                        : [Color(hex: "7C3AED"), Color(hex: "5B21B6")],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color(hex: "A855F7").opacity(0.45), lineWidth: 1)
            )
        }
    }

    // MARK: - Cấu hình Host / Port
    private var proxyConfigCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("CẤU HÌNH KẾT NỐI CỤC BỘ")
                .font(.system(size: 11, weight: .bold, design: .monospaced))
                .tracking(1.1)
                .foregroundColor(Color(hex: "9CA3AF"))

            HStack(spacing: 10) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("HOST / IP")
                        .font(.system(size: 10, weight: .bold, design: .monospaced))
                        .foregroundColor(Color(hex: "6B7280"))
                    TextField("127.0.0.1", text: $proxyHost)
                        .font(.system(size: 13.5, weight: .semibold, design: .monospaced))
                        .foregroundColor(.white)
                        .padding(.horizontal, 12)
                        .frame(height: 42)
                        .background(Color(hex: "0B0716"))
                        .cornerRadius(10)
                        .overlay(
                            RoundedRectangle(cornerRadius: 10)
                                .stroke(Color(hex: "312154"), lineWidth: 1)
                        )
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text("PORT")
                        .font(.system(size: 10, weight: .bold, design: .monospaced))
                        .foregroundColor(Color(hex: "6B7280"))
                    TextField("8080", text: $proxyPort)
                        .keyboardType(.numberPad)
                        .font(.system(size: 13.5, weight: .semibold, design: .monospaced))
                        .foregroundColor(.white)
                        .padding(.horizontal, 12)
                        .frame(width: 96, height: 42)
                        .background(Color(hex: "0B0716"))
                        .cornerRadius(10)
                        .overlay(
                            RoundedRectangle(cornerRadius: 10)
                                .stroke(Color(hex: "312154"), lineWidth: 1)
                        )
                }
            }
        }
        .padding(14)
        .background(Color(hex: "120C22").opacity(0.92))
        .cornerRadius(14)
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(Color(hex: "312154"), lineWidth: 1)
        )
    }

    // MARK: - Công tắc tính năng
    private var featureSwitchesCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("TÙY CHỌN CHỨC NĂNG")
                .font(.system(size: 11, weight: .bold, design: .monospaced))
                .tracking(1.1)
                .foregroundColor(Color(hex: "9CA3AF"))

            FeatureToggleRow(
                icon: "antenna.radiowaves.left.and.right",
                title: "Ghép đôi cục bộ (Local Pairing)",
                subtitle: "Tự động kết nối dịch vụ hệ thống",
                isOn: $enableLocalPairing
            )

            FeatureToggleRow(
                icon: "lock.shield.fill",
                title: "Lọc tên miền & Anti-Ban DNS",
                subtitle: "Chặn telemetry & giữ ổn định kết nối",
                isOn: $enableAntiBanDNS
            )

            FeatureToggleRow(
                icon: "waveform.path.ecg",
                title: "Tối ưu gói tin OB55",
                subtitle: "Giảm độ trễ phản hồi mạng",
                isOn: $enablePacketFilter
            )

            FeatureToggleRow(
                icon: "arrow.triangle.2.circlepath",
                title: "Giữ chạy nền (Background Audio)",
                subtitle: "Duy trì tiến trình khi chuyển ứng dụng",
                isOn: $enableKeepAlive
            )
        }
        .padding(14)
        .background(Color(hex: "120C22").opacity(0.92))
        .cornerRadius(14)
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(Color(hex: "312154"), lineWidth: 1)
        )
    }

    // MARK: - Nhật ký trực tiếp
    private var liveLogCard: some View {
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
                .foregroundColor(Color(hex: "A855F7"))
            }

            VStack(alignment: .leading, spacing: 4) {
                if logger.logs.isEmpty {
                    Text("// Chưa có nhật ký")
                        .font(.system(size: 11, design: .monospaced))
                        .foregroundColor(Color(hex: "6B7280"))
                } else {
                    ForEach(Array(logger.logs.suffix(6).enumerated()), id: \.offset) { _, line in
                        Text(line)
                            .font(.system(size: 11, design: .monospaced))
                            .foregroundColor(Color(hex: "D1D5DB"))
                            .lineLimit(2)
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(10)
            .background(Color(hex: "090512"))
            .cornerRadius(10)
        }
        .padding(14)
        .background(Color(hex: "120C22").opacity(0.92))
        .cornerRadius(14)
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(Color(hex: "312154"), lineWidth: 1)
        )
    }

    private func toggleService() {
        isActive.toggle()
        if isActive {
            statusText = "Đang chạy · \(proxyHost):\(proxyPort)"
            logger.log("[Proxy] Kích hoạt \(proxyHost):\(proxyPort)")
            logger.log("[Config] Pairing=\(enableLocalPairing ? "ON" : "OFF"), DNS=\(enableAntiBanDNS ? "ON" : "OFF"), OB55=\(enablePacketFilter ? "ON" : "OFF")")
        } else {
            statusText = "Đã dừng · Sẵn sàng kích hoạt lại"
            logger.log("[Proxy] Đã ngắt kết nối cục bộ")
        }
    }
}

private struct FeatureToggleRow: View {
    let icon: String
    let title: String
    let subtitle: String
    @Binding var isOn: Bool

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(isOn ? Color(hex: "34D399") : Color(hex: "C084FC"))
                .frame(width: 32, height: 32)
                .background(Color(hex: "1C1136"))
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
                .tint(Color(hex: "7C3AED"))
        }
        .padding(.vertical, 4)
    }
}

private struct HexagonShape: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        var path = Path()
        path.move(to: CGPoint(x: w * 0.5, y: 0))
        path.addLine(to: CGPoint(x: w, y: h * 0.25))
        path.addLine(to: CGPoint(x: w, y: h * 0.75))
        path.addLine(to: CGPoint(x: w * 0.5, y: h))
        path.addLine(to: CGPoint(x: 0, y: h * 0.75))
        path.addLine(to: CGPoint(x: 0, y: h * 0.25))
        path.closeSubpath()
        return path
    }
}

private struct DiagonalGridBackground: View {
    var body: some View {
        GeometryReader { geo in
            Path { path in
                let step: CGFloat = 36
                let maxDim = max(geo.size.width, geo.size.height) * 2
                var x: CGFloat = -maxDim
                while x < maxDim {
                    path.move(to: CGPoint(x: x, y: 0))
                    path.addLine(to: CGPoint(x: x + geo.size.height, y: geo.size.height))
                    path.move(to: CGPoint(x: x, y: geo.size.height))
                    path.addLine(to: CGPoint(x: x + geo.size.height, y: 0))
                    x += step
                }
            }
            .stroke(Color(hex: "8B5CF6"), lineWidth: 0.7)
        }
    }
}
