# TunUnityFS — Full Source Build IPA (iOS)

Bộ mã nguồn hoàn chỉnh đóng gói giao diện **Biên tập nhị phân UnityFS (`tun-v28_2.html`)** thành ứng dụng iOS `.app` -> `.ipa` (không cần tài khoản Apple Developer).

## Cấu trúc thư mục
- `Sources/App.swift`: Mã nguồn Swift (UIKit + `WKWebView`), tích hợp sẵn cầu nối `window.webkit.messageHandlers.saveFile` để bấm **Tải file đã sửa** trong app là bật ngay bảng chia sẻ/lưu vào ứng dụng **Tệp (Files)** của iOS.
- `Resources/index.html`: Giao diện HTML/JS đầy đủ từ file `tun-v28_2.html` của bạn.
- `Info.plist`: Cấu hình ứng dụng iOS (hỗ trợ mở/lưu tệp trong Files, quyền mạng lấy IP/nhiệt độ).
- `project.yml`: Cấu hình tự động sinh `TunUnityFS.xcodeproj` chuẩn xác qua `xcodegen` (khắc phục triệt để lỗi build không ra tệp `.app`).
- `build_unsigned.sh`: Script tự động build Release `iphoneos arm64`, tìm chính xác đường dẫn `TunUnityFS.app` và nén thành `TunUnityFS.ipa`.
- `.github/workflows/build-ipa.yml`: Workflow chạy tự động trên GitHub Actions (`macos-latest`).

## Cách build ra file `.ipa` trên GitHub (không cần máy Mac)
1. Giải nén file `TunUnityFS-IPA-Source.zip` và tải toàn bộ thư mục bên trong lên một repository GitHub mới (đảm bảo có cả thư mục ẩn `.github/workflows/build-ipa.yml`).
2. Vào tab **Actions** trên GitHub -> chọn **Build Unsigned IPA** -> bấm **Run workflow**.
3. Chờ khoảng 1–2 phút build xong, tải **Artifacts -> `TunUnityFS-IPA`** để lấy file `TunUnityFS.ipa` cài qua TrollStore, ESign, Scarlet hoặc Sideloadly.
