# UnityFS Binary Editor — Mã nguồn Build IPA iOS

Bộ mã nguồn iOS (Swift + UIKit + WKWebView) đóng gói đầy đủ công cụ **Biên tập nhị phân UnityFS** (`index.html`), tích hợp sẵn cầu nối Native Bridge (`window.webkit.messageHandlers.saveFile`) để lưu và xuất tệp `assetindexer` trực tiếp vào ứng dụng **Tệp (Files)** trên iPhone/iPad.

---

## Cấu trúc thư mục

```text
UnityFSEditor-IPA-Source/
├── .github/workflows/build-ipa.yml   # Tự động build file .ipa miễn phí trên GitHub Actions
├── UnityFSEditor.xcodeproj/          # Project Xcode hoàn chỉnh (mở và build trực tiếp)
├── project.yml                       # Cấu hình XcodeGen (tuỳ chọn)
├── build_ipa.sh                      # Script tự động build & đóng gói file .ipa
└── UnityFSEditor/
    ├── AppDelegate.swift             # Khởi tạo vòng đời ứng dụng
    ├── SceneDelegate.swift           # Quản lý cửa sổ & nhận tệp mở từ ứng dụng Tệp (Files)
    ├── ViewController.swift          # WKWebView + Native Bridge lưu tệp & Haptic Feedback
    ├── Info.plist                    # Cấu hình quyền lưu trữ tệp (UIFileSharingEnabled) & ATS
    ├── LaunchScreen.storyboard       # Màn hình khởi động tối màu đồng bộ giao diện
    ├── Assets.xcassets/              # AppIcon 1024x1024px & AccentColor
    └── Resources/
        └── index.html                # Toàn bộ giao diện & thuật toán xử lý UnityFS
```

---

## Cách 1: Build file `.ipa` miễn phí bằng GitHub Actions (Không cần máy Mac)

1. Tạo một repository mới trên **GitHub** (Public hoặc Private).
2. Giải nén file ZIP này và tải toàn bộ thư mục bên trong lên repository đó.
3. Vào tab **Actions** trên GitHub → chọn workflow **Build iOS IPA** → bấm **Run workflow**.
4. Chờ khoảng 2–3 phút, tải xuống tệp **`UnityFSEditor-IPA`** ở mục **Artifacts**.
5. Giải nén để lấy file **`UnityFSEditor.ipa`** và cài đặt lên iPhone bằng **TrollStore**, **ESign**, **Scarlet**, **AltStore** hoặc **Sideloadly**.

---

## Cách 2: Build trực tiếp trên máy Mac (Xcode hoặc Terminal)

### Bằng Terminal (Tạo `.ipa` tự động):
```bash
chmod +x build_ipa.sh
./build_ipa.sh
```
File **`UnityFSEditor.ipa`** sẽ được xuất ra ngay tại thư mục gốc.

### Bằng Xcode:
1. Mở file **`UnityFSEditor.xcodeproj`** bằng Xcode 15 trở lên.
2. Chọn target **`UnityFSEditor`** → tab **Signing & Capabilities** → chọn Apple ID / Team của bạn (nếu cài trực tiếp qua cáp USB).
3. Nhấn **Product → Archive** → **Distribute App** để xuất file `.ipa`.

---

## Tính năng Native iOS đã tích hợp sẵn

- **Tương thích 100% Bridge `saveFile`**: Khi bấm *Tạo file đã chỉnh sửa*, ứng dụng tự động lưu tệp vào thư mục `On My iPhone → UnityFS Editor` và mở bảng **Chia sẻ / Lưu vào Tệp (Save to Files)** kèm phản hồi rung Haptic.
- **Mở tệp trực tiếp từ ứng dụng Tệp (Open-In)**: Hỗ trợ chọn tệp `assetindexer` trong ứng dụng Tệp và chia sẻ trực tiếp sang **UnityFS Editor** để nạp tự động.
- **Tối ưu giao diện iOS**: Hỗ trợ Safe Area (tai thỏ / Dynamic Island), nền tối `#090D16` chống chói khi khởi động và hỗ trợ đầy đủ iPhone & iPad (iOS 15.0+).
