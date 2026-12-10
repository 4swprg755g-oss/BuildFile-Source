# `Format3105` — đặc tả tệp `.3105`

Thư mục này là **nơi duy nhất mô tả định dạng tệp `.3105`** trong repo: magic,
AAD, shape của `Envelope`/`Payload`, kích thước khoá. Hành vi đọc/ghi nằm ở
`bad_query/Patch/Patch3105Codec.swift` và dùng trực tiếp các hằng số/type ở
đây, nên không có bản sao codec thứ hai.

Đặc tả được đối chiếu byte-for-byte với app tham chiếu **3106 2.2**:

| Thành phần | Giá trị |
| --- | --- |
| IPA | `3106_2.2_1794645453.ipa` |
| Binary | `Payload/3105.app/3105`, Mach-O arm64 |
| SHA-256 binary | `244fce9dcf5576a66332683f293c12b5375c9b1d1d1273eff054a3bd95470808` |
| `CFBundleShortVersionString` | `2.2` (build 15) |

Báo cáo dịch ngược đầy đủ (kể cả ma trận iOS và các khác biệt với repo):
[`docs/2026-11-14-reverse-3106-2.2-format-and-ios-matrix.md`](../../../docs/2026-11-14-reverse-3106-2.2-format-and-ios-matrix.md).

## 1. Bố cục tệp

```
+----------------+---------------------------------+
| "3105PATCH\0"  |  Envelope (binary plist)        |
|   10 byte      |  PropertyListEncoder(.binary)   |
+----------------+---------------------------------+
                             |
                             | encryptedPayload = AES-GCM(Payload)
                             v
                 +-------------------------------+
                 | Payload (binary plist)        |
                 |  project, replacementDigests  |
                 +-------------------------------+
```

- Tệp phải **dài hơn 10 byte** và bắt đầu bằng magic; phần còn lại decode bằng
  `PropertyListDecoder` (binary plist).
- **Magic không có trong `__cstring`.** Swift dựng nó bằng `movz/movk`
  (inline small string) ở lazy initializer `0x1001fb8f4`, ghi vào global
  `0x100979178`. Vì vậy `strings` trên binary tham chiếu **không** thấy
  `3105PATCH`; kết luận "2.2 bỏ magic" là sai. Hằng số trong
  `Patch3105Wire.magic` vì thế khai báo bằng mảng byte, và test so khớp từng
  byte với `b"3105PATCH\0"`.
- `parseEnvelope` của 2.2 là `FUN_1001fca74`; nó kiểm tra `count(magic) <
  count(data)` rồi mới `dropFirst(magic.count)`.

## 2. `Envelope`

`CodingKeys.init?(rawValue:)` decompile nguyên vẹn tại `FUN_100205578`, thứ tự
case (cũng là thứ tự `Patch3105Wire.envelopeKeyOrder`):

| # | Khoá | Kiểu | Ghi chú |
| --- | --- | --- | --- |
| 0 | `schemaVersion` | `Int` | dải chấp nhận: 1…9 |
| 1 | `keyAADVersion` | `Int?` | version dùng cho AAD của khoá; thiếu thì rơi về `schemaVersion` (gói v1–v8) |
| 2 | `packageID` | `UUID` | phải trùng `payload.project.id` |
| 3 | `isPasswordProtected` | `Bool` | quyết định đọc khoá từ `wrappedContentKey` hay `publicContentKey` |
| 4 | `kdfSalt` | `Data?` | 16 byte, chỉ có khi bảo vệ bằng mật khẩu |
| 5 | `kdfIterations` | `Int?` | tham số PBKDF2 do gói khai báo |
| 6 | `wrappedContentKey` | `Data?` | `AES-GCM(contentKey, key = PBKDF2(...), aad = keyAAD)` |
| 7 | `publicContentKey` | `Data?` | content key trần (32 byte) khi **không** có mật khẩu |
| 8 | `keyFingerprint` | `Data` | `SHA-256(contentKey)`, 32 byte |
| 9 | `encryptedPayload` | `Data` | AES-GCM combined: nonce 12 ‖ ciphertext ‖ tag 16 |

Bất biến khi parse (đúng như codec repo đang kiểm tra):

- `schemaVersion` ∈ 1…9 → ngoài dải là `unsupportedVersion`.
- `keyFingerprint.count == 32`, `encryptedPayload.count >= 28`.
- Có mật khẩu: `publicContentKey == nil`, `kdfSalt.count == 16`,
  `kdfIterations` trong `[100_000, 1_000_000]`, `wrappedContentKey != nil`,
  `keyAADVersion` (nếu có) cũng phải ∈ 1…9.
- Không mật khẩu: `kdfSalt`/`kdfIterations`/`wrappedContentKey` đều `nil`,
  `publicContentKey.count == 32`.

## 3. `Payload` (nằm trong `encryptedPayload`)

| Khoá | Kiểu | Ghi chú |
| --- | --- | --- |
| `project` | `Patch3105Project` | shape khớp `bad_query/Patch/Patch3105Models.swift` |
| `replacementDigests` | `[String: Data]` | key = `rule.id.uuidString`, value = `SHA-256(rule.replacementData)` |

`replacementDigests` là **không dư thừa**: sau khi giải mã, codec bắt buộc
đếm đủ digest cho từng rule và so khớp từng SHA-256; lệch ⇒
`corruptedPackage("digest nội dung không khớp…")`.

Model rule/project giữ nguyên ở `Patch3105Models.swift` (một nguồn duy nhất
cho `bundleID`/`relativePath`/`operation`/`containerKind` và các giới hạn).

## 4. Khoá và AAD

```
payloadAAD = "3105PATCH/v" + schemaVersion  + "/payload/" + packageID.uuidString
keyAAD     = "3105PATCH/v" + keyAADVersion  + "/key/"     + packageID.uuidString
```

- `uuidString` là dạng **HOA, có dấu `-`** (Foundation `UUID.uuidString`).
- Literal trong binary: `"/payload/"` = `0x64616f6c7961702f` (9 byte),
  `"/key/"` = `0x2f79656b2f`; phần `"3105PATCH/v"` là inline small string
  `0x4354415035303133` + `0xeb00000000762f48` (11 ký tự) trong
  `FUN_100205498`. AAD của khoá ghép ở `FUN_1001fd364` / `FUN_100205bb4`;
  AAD của payload ghép ở `FUN_1001fda1c`.
- AAD tuyệt đối không được "chuẩn hoá" (lowercase UUID, bỏ version, đổi dấu
  `/`) — GCM sẽ từ chối và người dùng chỉ thấy "sai mật khẩu hoặc gói hỏng".

## 5. Mật mã

| Bước | Thuật toán | Bằng chứng |
| --- | --- | --- |
| Payload | AES-256-GCM, AAD = `payloadAAD` | `AES.GCM.seal/open(...authenticating:)` stub `0x10072b038` / `0x10072b044`; wrapper trong `FUN_1001fda1c`, `FUN_100201ee8` |
| Content key | 32 byte ngẫu nhiên (`SymmetricKey(size: .bits256)`) | `seal` của repo; 2.2 dùng cùng độ dài (fingerprint 32 byte) |
| Bọc content key | PBKDF2-HMAC-SHA256(password, salt 16, iterations) → 32 byte, rồi AES-256-GCM với AAD = `keyAAD` | `CCKeyDerivationPBKDF(2, …, 3, …)` = `kCCPBKDF2`, `kCCPRFHmacAlgSHA256` trong `FUN_100200f04`, `FUN_100200774` |
| Fingerprint / digest | SHA-256 | CryptoKit `SHA256` |
| Plist | binary (`outputFormat = 200`) | `FUN_1001ff050`, `FUN_100205bb4` |

Tham số repo dùng khi **tạo** gói: `iterations = 250_000`
(`Patch3105Limits.defaultKDFIterations`), dải hợp lệ 100_000…1_000_000. Khi
**đọc**, `kdfIterations` lấy từ envelope, không đoán.

## 6. Những điểm 2.2 làm mà repo chưa làm

Ghi nhận để lần sau không phải dịch ngược lại; **không** tự thêm vào repo khi
chưa có yêu cầu:

- **Nhớ content key** sau lần mở khoá đầu tiên: Keychain service
  `com.apple.mobile.MobileHouseArrest.patch-keys`, UI ghi rõ "this device
  remembers the content key — not the password". Hằng số đã có ở
  `Patch3105Wire.keychainService`; repo chưa đọc/ghi service này (mỗi lần mở
  gói riêng tư vẫn hỏi lại mật khẩu).
- **Gói legacy v1**: `.3105-project.plist` + thư mục payload rời vẫn được hỗ
  trợ (`patch.legacy_footer`). Repo chỉ hỗ trợ envelope v1–v9.
- **Placeholder `{{id}}` trong payload lấy từ `settings.json`**: chưa hỗ trợ.
  Rule merge có placeholder bị SKIP kèm lý do (`Patch3105Merge`), không ghi
  nguyên marker vào tệp của app đích.
- **`containerKind` = `appGroup`/`systemAppGroup`**: rule và thư mục loại này
  đọc được (và được giữ trong model) nhưng không ghi — app chỉ có quyền tới
  container của app đích.
- **Import qua link HTTPS** (`invalidImportLink`, `remoteImportFailed`).
- UTI tham chiếu là `com.yangjiii.3105.patch-package` với extension **`3105`**
  (UI của app đó gọi gói là ".3106"); repo giữ đúng extension `3105`.

Đã port (2026-11-14), để lần sau không "phát hiện lại":

- **`mergePlist` / `mergeJSON`** (`bad_query/Patch/Patch3105Merge.swift`): đọc
  tệp đích, gộp dictionary đệ quy (khoá của payload thắng, array/scalar thay
  nguyên), giữ đúng định dạng plist của tệp đích (binary ↔ XML), JSON ghi với
  `.sortedKeys`. Tệp đích vắng mặt ⇒ payload là nội dung đầy đủ. Rule đã gộp
  đi tiếp ĐÚNG đường ghi/xác minh/hoàn tác của rule replace.
- **`containerKind` trên `Patch3105Directory`**: decode có default
  `application` (gói v1–v3 không có khoá này), và applier chỉ tạo thư mục
  trong application scope.
- **Zip → `.3105` khai báo `directories`**: mọi thư mục cha của rule, deduped,
  `containerKind` = `application` — giống cấu trúc gói do chính 3105 tạo
  (`Patch3105Builder`).

## 7. Liên quan tới ma trận iOS

Định dạng tệp **không** phụ thuộc phiên bản iOS: cùng một `.3105` được đọc
giống nhau trên mọi dải mà app hỗ trợ. Khác biệt theo dải nằm ở *cơ chế truy
cập tệp* (kernel/MCM, bad_query, worse_query), không ở codec. Ma trận iOS của
3106 2.2 và các lệch so với repo: xem mục 3 của báo cáo trong `docs/`.

## 8. Cách kiểm chứng phần định dạng

```powershell
python scripts\test_3105_format3105.py   # magic/AAD/khoá envelope/không có codec thứ hai
python scripts\test_3105patch.py         # codec + applier + export
python scripts\test_3105_merge_scope.py  # mergePlist/mergeJSON + scope + directories khi xuất
python scripts\check_swift_syntax.py     # cú pháp toàn bộ bad_query (tree-sitter)
python scripts\check_project_structure.py
```

`test_3105_format3105.py` đối chiếu trực tiếp source của
`Patch3105Wire.swift`, `Patch3105WireEnvelope.swift` và `Patch3105Codec.swift`
— sửa một bên mà quên bên kia sẽ fail, không cần nhớ.

Phần **chưa** kiểm chứng được tại chỗ (host Windows, không có Xcode/thiết bị):
mở chéo một `.3105` do repo tạo bằng app 3106 2.2 thật, và ngược lại. Đó là
bước runtime cần máy Mac/iPhone.
