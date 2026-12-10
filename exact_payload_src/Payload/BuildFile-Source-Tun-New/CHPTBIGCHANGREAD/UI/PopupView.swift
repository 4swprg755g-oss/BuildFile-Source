import SwiftUI

struct PopupView: View {
    @EnvironmentObject var auth: KeyAuthManager
    @State private var inputKey: String = ""
    @State private var revealKey: Bool = false

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(hex: "06130D"), Color(hex: "0B1F16"), Color(hex: "050D09")],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            VStack(spacing: 22) {
                Spacer()

                ZStack {
                    Circle()
                        .fill(Color(hex: "1FE37A").opacity(0.14))
                        .frame(width: 88, height: 88)
                    Image(systemName: "key.fill")
                        .font(.system(size: 36, weight: .bold))
                        .foregroundColor(Color(hex: "1FE37A"))
                }

                VStack(spacing: 6) {
                    Text("Menu BIGCHANG")
                        .font(.title2.bold())
                        .foregroundColor(.white)
                    Text("Xác thực Key truy cập hệ thống")
                        .font(.subheadline)
                        .foregroundColor(Color.white.opacity(0.65))
                }

                VStack(alignment: .leading, spacing: 12) {
                    Text("NHẬP KEY KÍCH HOẠT")
                        .font(.caption.weight(.semibold))
                        .foregroundColor(Color(hex: "1FE37A"))

                    HStack {
                        Group {
                            if revealKey {
                                TextField("Nhập key...", text: $inputKey)
                            } else {
                                SecureField("Nhập key...", text: $inputKey)
                            }
                        }
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled(true)
                        .foregroundColor(.white)
                        .submitLabel(.go)
                        .onSubmit {
                            _ = auth.verifyKey(inputKey)
                        }

                        Button {
                            revealKey.toggle()
                        } label: {
                            Image(systemName: revealKey ? "eye.slash.fill" : "eye.fill")
                                .foregroundColor(Color.white.opacity(0.6))
                        }
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 12)
                    .background(Color(hex: "07140E"))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color(hex: "1FE37A").opacity(0.45), lineWidth: 1)
                    )
                    .cornerRadius(12)

                    if let err = auth.lastError {
                        HStack(spacing: 6) {
                            Image(systemName: "exclamationmark.triangle.fill")
                            Text(err)
                        }
                        .font(.caption)
                        .foregroundColor(Color(hex: "FF5E6C"))
                    }

                    Button {
                        _ = auth.verifyKey(inputKey)
                    } label: {
                        HStack {
                            Image(systemName: "lock.open.fill")
                            Text("Đăng nhập")
                                .fontWeight(.bold)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(Color(hex: "1FE37A"))
                        .foregroundColor(Color(hex: "04130A"))
                        .cornerRadius(14)
                    }
                    .padding(.top, 4)
                }
                .padding(20)
                .background(Color(hex: "0D2118"))
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(Color(hex: "1FE37A").opacity(0.25), lineWidth: 1)
                )
                .cornerRadius(20)
                .padding(.horizontal, 20)

                Text("Phát triển bởi https://t.me/BIGKER1")
                    .font(.caption)
                    .foregroundColor(Color(hex: "1FE37A").opacity(0.8))

                Spacer()
            }
        }
    }
}
