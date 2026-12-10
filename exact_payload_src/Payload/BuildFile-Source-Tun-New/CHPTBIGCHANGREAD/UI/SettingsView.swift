import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var auth: KeyAuthManager
    @EnvironmentObject var store: PatchManager
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Phiên đăng nhập Key")) {
                    HStack {
                        Text("Trạng thái")
                        Spacer()
                        Text("Đã kích hoạt")
                            .foregroundColor(.green)
                    }
                    HStack {
                        Text("Key hiện tại")
                        Spacer()
                        Text(auth.savedKey)
                            .font(.system(.body, design: .monospaced))
                    }
                    Button(role: .destructive) {
                        auth.lockApp()
                        dismiss()
                    } label: {
                        Text("Khóa ứng dụng / Đổi Key")
                    }
                }

                Section(header: Text("Gói Patch tích hợp")) {
                    ForEach(store.patches) { p in
                        VStack(alignment: .leading, spacing: 4) {
                            Text(p.fileName).font(.headline)
                            Text("UUID: \(p.packageUUID)")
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
