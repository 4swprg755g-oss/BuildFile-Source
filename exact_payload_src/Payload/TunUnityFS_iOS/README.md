# TunUnityFS iOS project

## Thành phần
- `TunUnityFS/TunUnityFSApp.swift`: SwiftUI + WKWebView; nạp HTML nội bộ và nhận file xuất qua `saveFile`.
- `TunUnityFS/Info.plist`: Bundle Identifier và cấu hình ứng dụng.
- `TunUnityFS/Resources/index.html`: giao diện HTML nguồn.
- `scripts/build_app.sh`: build và kiểm tra `.app`; không tạo thư mục `.app` rỗng.
- `scripts/sign_ipa.sh`: nếu thiếu `.app` sẽ tự gọi build, sau đó Archive và Export IPA bằng Xcode.
- `ExportOptions.example.plist`: mẫu cấu hình xuất IPA.

## Tạo `.app`
Trên máy Mac đã cài Xcode, mở Terminal tại thư mục dự án và chạy:

```bash
chmod +x scripts/*.sh
./scripts/build_app.sh
```

File `.app` được Xcode tạo tại:

`build/DerivedData/Build/Products/Release-iphoneos/TunUnityFS.app`

## Ký và xuất IPA
1. Trong Apple Developer, đăng nhập Xcode và cài/đăng ký chứng chỉ, provisioning profile phù hợp.
2. Sao chép `ExportOptions.example.plist` thành `ExportOptions.plist`.
3. Sửa `YOUR_TEAM_ID` thành Team ID thật. Chọn `method` phù hợp:
   - `development`: cài thử trên thiết bị đã đăng ký.
   - `ad-hoc`: phân phối cho thiết bị có UDID trong profile.
   - `app-store-connect`: tải lên App Store Connect.
   - `enterprise`: chỉ dùng khi tổ chức có quyền Enterprise.
4. Chạy:

```bash
TEAM_ID=ABCDE12345 ./scripts/sign_ipa.sh
```

IPA đầu ra nằm trong `build/ipa/`.

## Lưu ý quan trọng
- Script tự tạo `.app` khi thiếu, nhưng `.app` không thể là thư mục rỗng: nó phải có executable và Info.plist hợp lệ. Xcode chịu trách nhiệm tạo các thành phần này.
- Script dùng Automatic Signing và `-allowProvisioningUpdates`. Máy Mac phải đăng nhập Apple ID trong Xcode; Team phải có quyền ký phù hợp.
- Không thể tạo chữ ký hợp lệ nếu thiếu chứng chỉ ký, provisioning profile phù hợp hoặc quyền của Team. Không nên chép một `embedded.mobileprovision` bất kỳ vào `.app`; profile phải khớp Bundle ID, Team và entitlement.
- ZIP là mã nguồn + script build/ký, không phải IPA đã ký. Việc build/ký cần macOS + Xcode.
