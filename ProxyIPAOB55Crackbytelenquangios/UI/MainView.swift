import SwiftUI
import UIKit

struct MainView: View {
    @StateObject private var logger = Logger.shared
    @State private var statusMessage: String = "Đã kích hoạt tự động · Sẵn sàng sử dụng"
    @State private var isProxyActive: Bool = false

    private var deviceSummary: String {
        let model = UIDevice.current.model
        let osVersion = UIDevice.current.systemVersion
        let rawId = UIDevice.current.identifierForVendor?.uuidString.replacingOccurrences(of: "-", with: "") ?? "9E8E90EF"
        let shortId = String(rawId.prefix(8))
        return "Thiết bị: \(model) · iOS \(osVersion) · \(shortId)"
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
                    VStack(spacing: 16) {
                        headerCard
                        quickToggleCard
                        modulesGrid
                        footerNote
                    }
                    .padding(.horizontal, 18)
                    .padding(.top, 14)
                    .padding(.bottom, 28)
                }
            }
            .navigationBarHidden(true)
        }
        .navigationViewStyle(.stack)
        .preferredColorScheme(.dark)
        .onAppear {
            logger.log("[MainView] Đã vào thẳng trang chủ (Bypass Key Auth)")
        }
    }

    private var headerCard: some View {
        VStack(spacing: 10) {
            ZStack {
                HexagonShape()
                    .fill(Color(hex: "1C1136"))
                    .frame(width: 66, height: 74)
                    .overlay(
                        HexagonShape()
                            .stroke(Color(hex: "7C3AED").opacity(0.75), lineWidth: 1.5)
                    )
                    .shadow(color: Color(hex: "7C3AED").opacity(0.35), radius: 14, x: 0, y: 4)

                Image(systemName: "checkmark.shield.fill")
                    .font(.system(size: 26, weight: .semibold))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [Color(hex: "34D399"), Color(hex: "7C3AED")],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            }

            Text("PROXYIPA OB55")
                .font(.system(size: 22, weight: .heavy, design: .rounded))
                .tracking(2.0)
                .foregroundColor(.white)

            Text(statusMessage)
                .font(.system(size: 12.5, weight: .medium, design: .monospaced))
                .foregroundColor(Color(hex: "34D399"))

            Text(deviceSummary)
                .font(.system(size: 11, weight: .regular, design: .monospaced))
                .foregroundColor(Color(hex: "9CA3AF"))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 18)
        .padding(.horizontal, 14)
        .background(Color(hex: "120C22").opacity(0.92))
        .cornerRadius(16)
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color(hex: "312154"), lineWidth: 1.2)
        )
    }

    private var quickToggleCard: some View {
        VStack(spacing: 12) {
            Button(action: toggleMainAction) {
                HStack(spacing: 10) {
                    Image(systemName: isProxyActive ? "bolt.circle.fill" : "bolt.fill")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(isProxyActive ? Color(hex: "34D399") : Color(hex: "FBBF24"))

                    Text(isProxyActive ? "ĐANG CHẠY · BẤM ĐỂ TẮT" : "KÍCH HOẠT NGAY")
                        .font(.system(size: 14.5, weight: .bold))
                        .tracking(1.3)
                        .foregroundColor(.white)
                }
                .frame(maxWidth: .infinity)
                .frame(height: 50)
                .background(
                    LinearGradient(
                        colors: isProxyActive
                            ? [Color(hex: "059669"), Color(hex: "047857")]
                            : [Color(hex: "7C3AED"), Color(hex: "5B21B6")],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .cornerRadius(12)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color(hex: "A855F7").opacity(0.4), lineWidth: 1)
                )
            }
        }
    }

    private var modulesGrid: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("CHỨC NĂNG HỆ THỐNG")
                .font(.system(size: 11, weight: .bold, design: .monospaced))
                .tracking(1.2)
                .foregroundColor(Color(hex: "9CA3AF"))
                .padding(.leading, 4)

            LazyVGrid(columns: [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)], spacing: 10) {
                NavigationLink(destination: MenuView()) {
                    ModuleCard(icon: "slider.horizontal.3", title: "Menu Mod", subtitle: "Bảng điều khiển")
                }
                NavigationLink(destination: UnsandboxView()) {
                    ModuleCard(icon: "lock.open.fill", title: "Unsandbox", subtitle: "Mở quyền hệ thống")
                }
                NavigationLink(destination: PersistenceHelperView()) {
                    ModuleCard(icon: "arrow.triangle.2.circlepath", title: "Persistence", subtitle: "Giữ trạng thái")
                }
                NavigationLink(destination: TrollHelperOTAView()) {
                    ModuleCard(icon: "arrow.down.app.fill", title: "Helper OTA", subtitle: "Cài đặt hỗ trợ")
                }
                NavigationLink(destination: SettingsView()) {
                    ModuleCard(icon: "gearshape.fill", title: "Cài đặt", subtitle: "Tùy chỉnh cấu hình")
                }
                NavigationLink(destination: LogView()) {
                    ModuleCard(icon: "terminal.fill", title: "Nhật ký", subtitle: "\(logger.logs.count) dòng log")
                }
            }

            NavigationLink(destination: CreditsView()) {
                HStack {
                    Image(systemName: "info.circle.fill")
                        .foregroundColor(Color(hex: "A855F7"))
                    Text("Thông tin phiên bản & Credits")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(.white)
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(Color(hex: "6B7280"))
                }
                .padding(.horizontal, 14)
                .frame(height: 46)
                .background(Color(hex: "120C22"))
                .cornerRadius(12)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color(hex: "312154"), lineWidth: 1)
                )
            }
        }
    }

    private var footerNote: some View {
        VStack(spacing: 4) {
            Text("// Đã gỡ bỏ xác thực Key Auth")
            Text("// Truy cập trực tiếp toàn bộ tính năng")
        }
        .font(.system(size: 11, weight: .regular, design: .monospaced))
        .foregroundColor(Color(hex: "6B7280"))
        .padding(.top, 6)
    }

    private func toggleMainAction() {
        isProxyActive.toggle()
        if isProxyActive {
            statusMessage = "Đang hoạt động · Đã áp dụng cấu hình"
            logger.log("[MainView] Kích hoạt trực tiếp thành công")
        } else {
            statusMessage = "Đã tạm dừng · Sẵn sàng kích hoạt"
            logger.log("[MainView] Đã tắt trạng thái hoạt động")
        }
    }
}

private struct ModuleCard: View {
    let icon: String
    let title: String
    let subtitle: String

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(Color(hex: "C084FC"))
                .frame(width: 34, height: 34)
                .background(Color(hex: "1C1136"))
                .cornerRadius(8)

            Text(title)
                .font(.system(size: 14, weight: .bold))
                .foregroundColor(.white)

            Text(subtitle)
                .font(.system(size: 11, weight: .regular))
                .foregroundColor(Color(hex: "9CA3AF"))
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(Color(hex: "120C22"))
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color(hex: "312154"), lineWidth: 1)
        )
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
