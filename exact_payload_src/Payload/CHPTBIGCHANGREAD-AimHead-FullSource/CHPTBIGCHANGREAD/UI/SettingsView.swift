import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var auth: KeyAuthManager
    @EnvironmentObject var store: PatchManager
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Tài khoản & Key kích hoạt")) {
                    HStack {
                        Text("Trạng thái")
                        Spacer()
                        Text("Đã kích hoạt")
                            .foregroundColor(.green)
                    }
                    HStack {
                        Text("Key đang dùng")
                        Spacer()
                        Text(auth.savedKey)
                            .font(.system(.body, design: .monospaced))
                    }
                    Button(role: .destructive) {
                        auth.lockApp()
                        dismiss()
                    } label: {
                        Text("Đăng xuất / Đổi Key")
                    }
                }

                Section(header: Text("Tệp Patch AimHead tích hợp")) {
                    ForEach(store.patches) { p in
                        VStack(alignment: .leading, spacing: 4) {
                            Text(p.fileName).font(.headline)
                            Text("Package ID: \(p.packageUUID)")
                                .font(.caption2)
                                .foregroundColor(.secondary)
                            Text("Fingerprint: \(p.keyFingerprintHex)...")
                                .font(.caption2)
                                .foregroundColor(.secondary)
                        }
                    }
                }
            }
            .navigationTitle("Cài đặt")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Xong") { dismiss() }
                }
            }
        }
    }
}
