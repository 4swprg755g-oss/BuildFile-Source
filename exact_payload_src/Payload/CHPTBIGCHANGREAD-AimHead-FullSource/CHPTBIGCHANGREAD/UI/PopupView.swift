import SwiftUI
import UIKit

struct PopupView: View {
    @EnvironmentObject var auth: KeyAuthManager
    @State private var inputKey: String = ""
    @State private var revealKey: Bool = true

    var body: some View {
        ZStack {
            TunTheme.bgPage.ignoresSafeArea()

            VStack(spacing: 22) {
                Spacer()

                BrandLogoView()
                    .frame(width: 88, height: 88)
                    .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 24, style: .continuous)
                            .stroke(TunTheme.borderLight, lineWidth: 1.5)
                    )
                    .shadow(color: Color.black.opacity(0.08), radius: 14, x: 0, y: 6)

                VStack(spacing: 6) {
                    Text("Tun")
                        .font(.title.bold())
                        .foregroundColor(TunTheme.textPrimary)
                    Text("AIMHEAD FFVN • Xác thực Key")
                        .font(.subheadline.weight(.medium))
                        .foregroundColor(TunTheme.emeraldDark)
                }

                VStack(alignment: .leading, spacing: 14) {
                    Text("NHẬP KEY ĐĂNG NHẬP")
                        .font(.caption.weight(.bold))
                        .foregroundColor(TunTheme.emeraldDark)

                    HStack(spacing: 10) {
                        Group {
                            if revealKey {
                                TextField("tun", text: $inputKey)
                            } else {
                                SecureField("tun", text: $inputKey)
                            }
                        }
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled(true)
                        .foregroundColor(TunTheme.textPrimary)
                        .submitLabel(.go)
                        .onSubmit {
                            _ = auth.verifyKey(inputKey)
                        }

                        if !inputKey.isEmpty {
                            Button {
                                inputKey = ""
                            } label: {
                                Image(systemName: "xmark.circle.fill")
                                    .foregroundColor(TunTheme.textSecondary.opacity(0.7))
                            }
                        } else {
                            Button {
                                if let pasted = UIPasteboard.general.string {
                                    inputKey = pasted.trimmingCharacters(in: .whitespacesAndNewlines)
                                }
                            } label: {
                                Image(systemName: "doc.on.clipboard")
                                    .foregroundColor(TunTheme.textSecondary)
                            }
                        }

                        Button {
                            revealKey.toggle()
                        } label: {
                            Image(systemName: revealKey ? "eye.slash.fill" : "eye.fill")
                                .foregroundColor(TunTheme.textSecondary)
                        }
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 13)
                    .background(TunTheme.cardInner)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .stroke(TunTheme.borderLight, lineWidth: 1)
                    )
                    .cornerRadius(12)

                    if let err = auth.lastError {
                        HStack(spacing: 6) {
                            Image(systemName: "exclamationmark.triangle.fill")
                            Text(err)
                        }
                        .font(.caption)
                        .foregroundColor(TunTheme.crimsonText)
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
                        .background(TunTheme.emerald)
                        .foregroundColor(.white)
                        .cornerRadius(14)
                        .shadow(color: TunTheme.emerald.opacity(0.28), radius: 8, x: 0, y: 4)
                    }
                    .padding(.top, 2)
                }
                .padding(20)
                .background(TunTheme.cardWhite)
                .overlay(
                    RoundedRectangle(cornerRadius: 22, style: .continuous)
                        .stroke(TunTheme.borderLight, lineWidth: 1)
                )
                .cornerRadius(22)
                .shadow(color: Color.black.opacity(0.05), radius: 16, x: 0, y: 6)
                .padding(.horizontal, 20)

                Text("Phát triển bởi Tun")
                    .font(.caption.weight(.medium))
                    .foregroundColor(TunTheme.emeraldDark)

                Spacer()
            }
        }
    }
}
