# Tun UnityFS — dự án build IPA

## Thành phần
- Giao diện HTML gốc `TunUnityFS/Resources/index.html` được đóng gói trong app.
- Ảnh người dùng gửi: `TunUnityFS/Resources/user-photo.webp`.
- Ảnh này cũng được dùng làm biểu tượng ứng dụng iOS tại `TunUnityFS/Assets.xcassets/AppIcon.appiconset/`.
- `App.swift`, `ContentView.swift`: ứng dụng iOS dùng WKWebView để chạy giao diện local.
- `TunUnityFS.xcodeproj`: project Xcode, Bundle ID `com.tun.unityfseditor`, iOS 14+.
- `.github/workflows/build-ipa.yml`: kiểm tra đủ tệp, build và đóng gói IPA unsigned bằng GitHub Actions.

## Build IPA bằng GitHub Actions
1. Giải nén ZIP và tải toàn bộ nội dung thư mục lên repository GitHub.
2. Mở tab **Actions** → **Build unsigned IPA** → **Run workflow**.
3. Chờ job hoàn tất, tải artifact **Tun-UnityFS-IPA**. Bên trong có `Tun-UnityFS-unsigned.ipa`.

## Lỗi “không tìm thấy tệp app” đã sửa
- Sửa group path trong Xcode project để trỏ đúng thư mục `TunUnityFS/`.
- Khai báo đúng `index.html`, ảnh WebP và asset catalog trong Resources build phase.
- Workflow kiểm tra file trước khi build và kiểm tra app bundle sau khi build; nếu thiếu file sẽ báo lỗi ngay tại bước cụ thể.

## Lưu ý
- ZIP là mã nguồn dự án + workflow tạo IPA, không phải IPA đã biên dịch sẵn. Cần GitHub Actions trên macOS/Xcode để tạo IPA.
- IPA workflow tạo là unsigned; cần ký ứng dụng bằng phương thức phù hợp trước khi cài đặt thông thường.


## Đã sửa lỗi không tìm thấy tệp app

Thư mục `Resources` được đóng gói thành folder reference trong Xcode để giữ nguyên cấu trúc `TunUnityFS.app/Resources/index.html` và `user-photo.webp`. `ContentView.swift` cũng có đường dẫn dự phòng tìm `index.html` ở thư mục gốc bundle. Workflow kiểm tra các tài nguyên trước khi đóng gói IPA.
