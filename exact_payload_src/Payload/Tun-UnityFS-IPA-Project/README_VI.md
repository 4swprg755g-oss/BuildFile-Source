# Tun UnityFS — dự án build IPA

## Có gì trong ZIP
- `TunUnityFS/Resources/index.html`: giao diện và mã JavaScript gốc từ `tun-v28.html`, giữ nguyên chức năng phía trình duyệt.
- `App.swift`, `ContentView.swift`: ứng dụng iOS dùng WKWebView để chạy giao diện offline.
- `TunUnityFS.xcodeproj`: project Xcode, Bundle ID `com.tun.unityfseditor`, iOS 14+.
- `.github/workflows/build-ipa.yml`: GitHub Actions build và đóng gói IPA unsigned.

## Build IPA bằng GitHub Actions
1. Giải nén ZIP và đưa toàn bộ thư mục lên một repository GitHub.
2. Mở tab **Actions** → workflow **Build unsigned IPA** → **Run workflow**.
3. Chờ job hoàn tất, tải artifact **Tun-UnityFS-IPA**. Bên trong có `Tun-UnityFS-unsigned.ipa`.

## Build bằng Mac có Xcode
Mở `TunUnityFS.xcodeproj`, chọn target `TunUnityFS`, chọn thiết bị iPhone, sau đó Build.
Muốn cài trực tiếp qua App Store/TestFlight cần ký ứng dụng bằng Apple Developer account và provisioning profile phù hợp.

## Lưu ý
- ZIP này là **mã nguồn dự án + workflow tạo IPA**, không phải IPA đã biên dịch sẵn. Môi trường hiện tại không có Xcode/macOS nên không thể biên dịch IPA tại đây.
- IPA do workflow tạo là **unsigned**; cần ký bằng công cụ ký hợp lệ trước khi cài trên iPhone (trừ quy trình cài đặt đặc biệt hỗ trợ unsigned).
- Công cụ HTML được nhúng cục bộ; các phần tra IP/thời tiết trong trang cần Internet. Quyền vị trí chỉ dùng khi người dùng cấp quyền.
- Tính đúng đắn của thao tác sửa bundle UnityFS phụ thuộc định dạng tệp đầu vào; hãy giữ bản sao lưu file gốc.
