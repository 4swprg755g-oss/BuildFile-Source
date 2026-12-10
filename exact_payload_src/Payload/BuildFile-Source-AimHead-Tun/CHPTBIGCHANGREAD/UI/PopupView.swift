import SwiftUI

struct PopupView: View {
    @EnvironmentObject var auth: KeyAuthManager
    @State private var inputKey: String = ""
    @State private var revealKey: Bool = false

    private let bgDark = Color(hex: "06130D")
    private let cardDark = Color(hex: "0D2118")
    private let cardInner = Color(hex: "081710")
    private let emerald = Color(hex: "1FE37A")

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [bgDark, Color(hex: "0B1F16"), Color(hex: "040C08")],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            VStack(spacing: 22) {
                Spacer()

                BrandLogoView()
                    .frame(width: 84, height: 84)
                    .clipShape(RoundedRectangle(cornerRadius: 22))
                    .overlay(
                        RoundedRectangle(cornerRadius: 22)
                            .stroke(emerald.opacity(0.45), lineWidth: 1.5)
                    )
                    .shadow(color: emerald.opacity(0.25), radius: 14)

                VStack(spacing: 6) {
                    Text("Menu BIGCHANG")
                        .font(.title2.bold())
                        .foregroundColor(.white)
                    Text("AIMHEAD FFVN • Xác thực Key")
                        .font(.subheadline)
                        .foregroundColor(emerald.opacity(0.9))
                }

                VStack(alignment: .leading, spacing: 12) {
                    Text("NHẬP KEY ĐĂNG NHẬP")
                        .font(.caption.weight(.semibold))
                        .foregroundColor(emerald)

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
                    .background(cardInner)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(emerald.opacity(0.45), lineWidth: 1)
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
                        HStack(spacing: 8) {
                            Image(systemName: "lock.open.fill")
                            Text("Xác nhận")
                                .fontWeight(.bold)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(emerald)
                        .foregroundColor(Color(hex: "04130A"))
                        .cornerRadius(14)
                    }
                    .padding(.top, 4)
                }
                .padding(20)
                .background(cardDark)
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(emerald.opacity(0.25), lineWidth: 1)
                )
                .cornerRadius(20)
                .padding(.horizontal, 20)

                Text("Phát triển bởi https://t.me/BIGKER1")
                    .font(.caption)
                    .foregroundColor(emerald.opacity(0.8))

                Spacer()
            }
        }
    }
}
