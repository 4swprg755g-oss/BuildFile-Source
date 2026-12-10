import SwiftUI

struct LogView: View {
    @EnvironmentObject var logger: Logger
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationView {
            List {
                if logger.logs.isEmpty {
                    Text("Chưa có nhật ký phiên.")
                        .foregroundColor(.secondary)
                } else {
                    ForEach(Array(logger.logs.enumerated()), id: \.offset) { _, line in
                        Text(line)
                            .font(.system(.caption, design: .monospaced))
                    }
                }
            }
            .navigationTitle("Nhật ký phiên")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Đóng") { dismiss() }
                }
            }
        }
    }
}
