# Tài liệu kỹ thuật

Dành cho kỹ sư đọc, dựng, kiểm thử, phát hành hoặc mở rộng ứng dụng. Số liệu đếm trên mã nguồn của bản **1.0.0-hitechcloud.8**; lệnh đếm nằm ở cuối phần Bản đồ mã nguồn. Tài liệu tiếng Anh đi sâu hơn ở [architecture.md](../architecture.md) và [development.md](../development.md).

## Tổng quan

| Mục | Giá trị |
| --- | --- |
| Ngôn ngữ và giao diện | Swift 6, SwiftUI, Observation |
| Hệ điều hành | iOS 26 trở lên, iPhone và iPad |
| Hướng màn hình | iPhone: dọc. iPad: mọi hướng |
| Lõi thư | `HiTechCloudMailCore` bản `0.1.143-hitechcloud.1`, viết bằng Rust, dựng sẵn thành XCFramework |
| Dự án Xcode | Tạo từ `project.yml` bằng XcodeGen, không lưu trong Git |
| Bundle ID | `vn.hitechcloud.mail`, phần mở rộng `vn.hitechcloud.mail.NotificationService` |
| Phiên bản trong ứng dụng | `MARKETING_VERSION` 1.0, `CURRENT_PROJECT_VERSION` 1 |
| Kiểm thử | Swift Testing, 1.025 chỗ khai báo `@Test` trong 84 tệp |
| Giấy phép | GPL-3.0-or-later, kèm quyền bổ sung cho cửa hàng ứng dụng |

<!-- hitechcloud:keep -->
Mã nguồn là bản chỉnh sửa của [Nimbra cho iOS](https://github.com/nimbra-mail/ios), từ commit `184220a` và đã gộp tới `f2613dc`. Nhóm Nimbra không phát hành, không bảo trợ và không hỗ trợ bản này. Xem [NOTICE](../../NOTICE).
<!-- /hitechcloud:keep -->

Ứng dụng tách hai phần rõ ràng. Lõi thư lo giao thức, đăng nhập, đồng bộ, lưu trữ mã hoá, gửi thư, OpenPGP và S/MIME. Ứng dụng Swift lo màn hình, trạng thái, tác vụ nền, thông báo và những gì cần API của iOS.

## Kiến trúc theo lớp

```
Màn hình SwiftUI          Features/*, Design/*
      |  đọc trạng thái, gọi hàm
AppModel                  Model/AppModel*.swift      (@Observable, main actor)
      |  engine(for:report:work:)
EngineHost                Engine/EngineHost.swift
      |  BlockingWork: luồng riêng, ngoài main actor
MailEngine (protocol)     Engine/MailEngine.swift
      |
HiTechCloudMailCore       Rust qua UniFFI
      + KeychainSecretStore, SystemDNSResolver, EngineFolders
```

UniFFI là công cụ sinh mã Swift để gọi hàm Rust. XCFramework là gói thư viện nhị phân dùng được cho cả thiết bị và trình giả lập.

### Màn hình

Màn hình chỉ đọc `AppModel` từ environment và gọi hàm của nó. Màn hình không gọi thẳng lõi thư.

### AppModel

Một đối tượng `@Observable` duy nhất giữ trạng thái. Trạng thái lưu trữ khai báo trong `AppModel.swift`; mỗi mảng việc là một extension trong tệp riêng, ví dụ `AppModel+Compose.swift`. Có 59 tệp `AppModel*.swift`.

### EngineHost và BlockingWork

`EngineHost` mở lõi thư một lần cho cả vòng đời tiến trình. Mọi hàm của lõi đều chặn luồng, có hàm chờ tới khi máy chủ trả lời. Vì vậy `BlockingWork` chạy chúng trên một hàng đợi đồng thời riêng, không dùng nhóm luồng hợp tác của Swift. Nhờ đó một máy chủ chậm không làm đứng giao diện.

### MailEngine

Protocol liệt kê các hàm lõi mà ứng dụng dùng, với đúng chữ ký của lõi. Có ba kiểu tuân theo protocol này:

| Kiểu | Dùng khi |
| --- | --- |
| `Engine` | Ứng dụng thật |
| `SampleEngine` | Xem trước trong Xcode, chạy thử với thư mẫu, chụp ảnh |
| `FakeEngine` | Kiểm thử |

### Bố cục theo chiều rộng

| Chiều rộng cửa sổ | Bố cục | Thư mục |
| --- | --- | --- |
| Dưới 600 pt | Một danh sách, có ngăn kéo | `App/Phone/` |
| 600 đến dưới 900 pt | Danh sách và cuộc trò chuyện | `App/Duo/` |
| Từ 900 pt | Thanh bên, danh sách, cuộc trò chuyện | `App/Regular/` |

## Bản đồ mã nguồn

| Thư mục | Tệp Swift | Nội dung |
| --- | --- | --- |
| `HiTechCloudMail/App/` | 26 | Điểm vào, màn hình gốc, ba bố cục, bàn phím |
| `HiTechCloudMail/Features/` | 163 | 18 thư mục tính năng |
| `HiTechCloudMail/Model/` | 158 | `AppModel` và các kiểu dữ liệu |
| `HiTechCloudMail/Design/` | 62 | Kiểu chữ, biểu tượng, nút, thẻ dùng chung |
| `HiTechCloudMail/Background/` | 13 | Thông báo, làm mới nền, đẩy |
| `HiTechCloudMail/Engine/` | 12 | Cầu nối tới lõi thư, DNS, lỗi |
| `Shared/` | 11 | Mã dùng chung giữa ứng dụng và phần mở rộng |
| `NotificationService/` | 2 | Phần mở rộng thông báo |
| `HiTechCloudMailTests/` | 95 | Kiểm thử |
| **Tổng** | **542** | 71.640 dòng |

Các tệp khác nên biết:

| Đường dẫn | Nội dung |
| --- | --- |
| `project.yml` | Target, phiên bản lõi, cài đặt dựng |
| `Config/` | Các tệp xcconfig |
| `HiTechCloudMail/Resources/` | Màu, biểu tượng, phông chữ, chuỗi dịch, âm thanh |
| `scripts/` | Đổi lõi, chụp ảnh, cài qua mạng riêng |
| `tools/rebrand/` | Đổi thương hiệu sau khi gộp mã gốc |
| `.github/workflows/` | Kiểm thử, phát hành, chụp ảnh, kiểm tra tiêu đề PR |

Thư mục tính năng lớn nhất là `Settings` (43 tệp), `Thread` (26), `Compose` (17) và `Mailboxes` (14).

Lệnh đếm, chạy ở thư mục gốc:

```sh
find HiTechCloudMail HiTechCloudMailTests NotificationService Shared -name '*.swift' | wc -l
find HiTechCloudMail HiTechCloudMailTests NotificationService Shared -name '*.swift' -print0 | xargs -0 cat | wc -l
grep -rE '@Test' HiTechCloudMailTests | wc -l
ls HiTechCloudMail/Model/AppModel*.swift | wc -l
```

## Luồng dữ liệu

### Mở một hộp thư

1. Màn hình gọi `show(ListingKey(account:mailbox:))`.
2. `AppModel` đọc `cachedThreads`, tức những gì máy đang giữ, và hiện ngay.
3. `refresh(key)` gọi `refreshMailbox` để lấy thay đổi từ máy chủ, rồi đọc lại từ kho.
4. Khi cuộn tới cuối, `loadMore(key)` thêm một trang.
5. Sau khi làm mới, `readInboxAhead` đọc trước 10 cuộc trò chuyện mới nhất của hộp thư đến.

### Thao tác với thư

Đánh dấu xong, gắn sao, tạm ẩn và các thao tác tương tự hiện trên màn hình ngay. Nếu máy chủ từ chối, `AppModel` trả trạng thái cũ và báo lý do. Khi chọn nhiều thư, `applyMany` và `relabelMany` gửi theo lô; hoàn tác là một việc ngược lại cho cả nhóm.

### Gửi thư

1. `Composer` lưu thư nháp khi bạn ngừng gõ (`saveDraft`).
2. Trước khi gửi, `sealable` hỏi lõi xem thư có ký và mã hoá được như yêu cầu không. Không được thì thư ở lại màn hình soạn.
3. `queueSend` giữ thư trong thời gian hoàn tác, mặc định 5 giây.
4. Hết thời gian, lõi gửi thư. Mất mạng thì thư chờ và đi qua `catchUp`.
5. Gửi sau dùng `scheduleSend`; tới hạn thì `sendDueWithReport` gửi.

### Giữ thư luôn mới

Khi ứng dụng ở trước, `stayCurrent()` làm mới, rồi chờ thay đổi từ máy chủ hoặc chờ theo khoảng **Kiểm tra thư**. Khi ứng dụng vào nền, iOS quyết định lúc chạy tác vụ `vn.hitechcloud.mail.refresh`. Ứng dụng xin sớm nhất sau 60 giây, và mỗi lần chạy có ngân sách 22 giây.

### Lỗi

`engine(for:report:work:)` đưa lỗi vào `handle`:

- Mất mạng: đặt `isOffline`, không hiện cảnh báo.
- Mất phiên đăng nhập: thêm tài khoản vào `signedOut`.
- Việc do người dùng yêu cầu (`report: true`): hiện cảnh báo.
- Lõi báo bận: thử lại sau 2, 4, 8, 16 và 30 giây.

## Lưu trữ

| Dữ liệu | Nơi giữ | Bảo vệ |
| --- | --- | --- |
| Mật khẩu, phiên đăng nhập, khoá bí mật, khoá của kho | Keychain, service `vn.hitechcloud.mail` | `AfterFirstUnlockThisDeviceOnly`, không đồng bộ |
| Danh sách và nội dung thư đã tải, cài đặt | `Application Support/HiTechCloud Mail` | Mã hoá bằng ChaCha20-Poly1305, khoá 256 bit; không vào bản sao lưu |
| Dữ liệu tạm tải lại được | `Caches/HiTechCloud Mail` | Hệ thống có thể dọn |
| Tệp đính kèm đang xem | Thư mục tạm | Bảo vệ tệp mức cao nhất của iOS, xoá khi đóng |
| Thông tin cho phần mở rộng thông báo | App Group và nhóm Keychain chung | Theo quyền của chứng chỉ ký |

Mỗi hộp thư giữ tối đa 300 cuộc trò chuyện mới nhất, trong đó tối đa 100 cuộc kèm nội dung (`KEEP_THREADS`, `KEEP_BODIES` trong lõi). Bản iOS không dùng kho thư ngoại tuyến đầy đủ như bản máy tính.

Gỡ tài khoản xoá tệp và khoá của tài khoản đó.

## Mô hình bảo mật

### Nguyên tắc

- Bí mật chỉ nằm trong Keychain.
- Nội dung thư là dữ liệu không tin cậy.
- Chứng chỉ TLS luôn được kiểm tra.
- Thư không được bảo vệ như yêu cầu thì không gửi.

### Hiển thị thư HTML

| Lớp chặn | Cách làm |
| --- | --- |
| JavaScript của thư | Tắt |
| Content-Security-Policy | `default-src 'none'`, chỉ cho kiểu nhúng và ảnh do ứng dụng cấp |
| Danh sách luật nội dung | Chặn http, ws, ftp và file |
| Điều hướng | Huỷ, trừ liên kết người dùng chạm |
| Kho dữ liệu web | Không lưu lại |
| Ảnh từ xa | Đi qua scheme `hitechcloud-mail-image:`, do lõi tải |

Nếu không biên dịch được danh sách luật, ứng dụng hiện chế độ đọc thay cho HTML. Các tập lệnh của ứng dụng (làm tối thư, co giãn, cỡ chữ) chạy trong content world riêng, thư không gọi tới được.

### Kết nối và đăng nhập

- TLS dùng rustls. Trao đổi khoá hậu lượng tử X25519MLKEM768 được dùng khi máy chủ hỗ trợ.
- Đăng nhập Google và Microsoft dùng OAuth với PKCE trong `ASWebAuthenticationSession`, phiên không giữ cookie.
- Bản phát hành không có client ID riêng, nên hai nút này đi qua HiTechCloud ID. Dịch vụ giữ phiên với nhà cung cấp và cấp token ngắn hạn. Nội dung thư không đi qua dịch vụ.

### Mã hoá thư

OpenPGP dùng thư viện rPGP, S/MIME dùng OpenSSL, cả hai nằm trong lõi. Khoá công khai của người nhận được tìm trên tên miền của họ (WKD), hoặc trên keys.openpgp.org khi người dùng yêu cầu. Thông báo của cuộc trò chuyện mã hoá không hiện tiêu đề và nội dung.

### Báo lỗ hổng

Báo riêng qua mục Security của kho mã nguồn, theo [SECURITY.md](../../SECURITY.md). Đừng mở issue công khai. Chỉ bản phát hành mới nhất và nhánh `main` được sửa.

## Dựng ứng dụng

Cần máy Mac có Xcode 26 trở lên và XcodeGen. Không cần Rust.

```sh
git clone https://github.com/hitechcloudvn/hitechcloud-mail-ios
cd hitechcloud-mail-ios
brew install xcodegen
xcodegen
open HiTechCloudMail.xcodeproj
```

Chọn scheme `HiTechCloudMail` và một trình giả lập iOS 26. Chạy lại `xcodegen` sau khi thêm, chuyển hoặc xoá tệp.

### Chạy trên thiết bị thật

Điền Team ID vào `DEVELOPMENT_TEAM` trong `project.yml`, rồi chạy `xcodegen`. Hồ sơ cấp phép cần App Group `group.vn.hitechcloud.mail`, nhóm Keychain chung và quyền Push Notifications.

### Chạy với thư mẫu

Bản debug nhận tham số khởi động, không cần tài khoản và mạng:

| Tham số | Mở |
| --- | --- |
| `-SignedIn YES` | Hộp thư với thư mẫu |
| `-Present settings -SettingsScreen appearance` | Một màn hình Cài đặt |
| `-Present add-account` | Thêm tài khoản |
| `-Present search -SearchQuery mi` | Tìm kiếm |
| `-Drawer YES` | Ngăn kéo |
| `-Select 3` | Chọn ba thư |
| `-Compose attachments` | Soạn thư có tệp đính kèm |
| `-Mailbox trash` | Một hộp thư: `trash`, `scheduled`, `templates` |
| `-Gatekeeper YES` | Người gác cổng có bốn người chờ |
| `-SampleSpaces YES` | Ba Không gian mẫu |

### Dựng cùng lõi thư tại chỗ

Cần Rust. Đặt mã nguồn lõi ở thư mục `../core`:

```sh
git clone https://github.com/hitechcloudvn/hitechcloud-mail-desktop-core ../core
../core/scripts/build-ios-core.sh
scripts/local-core.sh on
scripts/local-core.sh status
scripts/local-core.sh off
```

`on` tạo `project.local.yml` (Git bỏ qua) và dùng lõi trong `../core`. Khi đang bật, tạo lại dự án bằng `xcodegen --spec project.local.yml`.

## Cấu hình

| Tệp hoặc khoá | Việc | Giá trị trong bản phát hành |
| --- | --- | --- |
| `Config/OAuth.xcconfig` | Client ID của Google và Microsoft; chép từ `OAuth.example.xcconfig` | Không có, đăng nhập qua HiTechCloud ID |
| `HITECHCLOUD_MAIL_GMAIL_TOPIC` trong `Config/Push.xcconfig` | Chủ đề Pub/Sub để đẩy thư Gmail | Trống, đẩy đang tắt |
| `HITECHCLOUD_MAIL_POSTHOG_KEY` | Khoá cho số liệu sử dụng ẩn danh | Trống, không gửi |
| `DEVELOPMENT_TEAM` trong `project.yml` | Team ID của Apple | Trống |
| `exactVersion` trong `project.yml` | Phiên bản lõi thư | `0.1.143-hitechcloud.1` |

Client ID của OAuth trên iOS không phải bí mật, nhưng không lưu trong kho mã nguồn. Đừng đưa token, chứng chỉ hoặc khoá vào Git.

## Kiểm thử

```sh
xcodebuild -project HiTechCloudMail.xcodeproj -scheme HiTechCloudMail \
  -destination 'platform=iOS Simulator,name=iPhone 17 Pro' \
  CODE_SIGN_IDENTITY=- test
```

`CODE_SIGN_IDENTITY=-` ký tạm tại chỗ. Thiếu nó, ứng dụng không truy cập được Keychain và các kiểm thử Keychain sẽ lỗi.

- Phần lớn kiểm thử chạy `AppModel` trên `FakeEngine`: danh sách, phân trang, thao tác, mất mạng, mất phiên.
- Các tệp có nhiều `@Test` nhất: `ReadingTests` (37), `PushTests` (35), `ProtectionTests` (34).
- Kiểm thử chạy trên trình giả lập. Kho mã nguồn không có kiểm thử trên máy thật và không có kiểm thử giao diện tự động.

## CI và phát hành

| Workflow | Khi nào chạy | Việc |
| --- | --- | --- |
| `ci.yml` | Đẩy lên `main`, mở PR | Tạo dự án, dựng, chạy kiểm thử trên trình giả lập |
| `pr-title.yml` | Mở hoặc sửa PR | Kiểm tra tiêu đề theo Conventional Commits |
| `screenshots.yml` | Chạy tay, hoặc PR sửa kịch bản chụp | Chụp ảnh với thư mẫu |
| `release.yml` | Đẩy tag `v*-hitechcloud.*`, hoặc chạy tay | Dựng IPA chưa ký và đăng bản phát hành |

### Các bước của một bản phát hành

1. Cập nhật `CHANGELOG.md` và gộp vào `main` khi CI xanh.
2. Tạo tag `v<phiên bản>-hitechcloud.<số>` và đẩy lên.
3. `release.yml` archive với `CODE_SIGNING_ALLOWED=NO`, kiểm tra kiến trúc arm64 và bundle ID.
4. Workflow đóng gói hai tệp IPA: đầy đủ, và không có `PlugIns/`.
5. Workflow tạo `SHA256SUMS.txt` và đăng lên GitHub dưới dạng prerelease.

Chạy tay mà không nhập tag thì workflow chỉ tạo artifact, giữ bảy ngày.

Muốn phát hành qua TestFlight hoặc App Store, cần tài khoản Apple Developer của HiTechCloud, chứng chỉ phân phối, hai hồ sơ cấp phép và khoá App Store Connect. Các phần này chưa có trong kho mã nguồn.

### Các bản đã phát hành

| Bản | Ngày trong CHANGELOG | Nội dung chính |
| --- | --- | --- |
| .8 | 31/12/2026 | Sửa lỗi xoá Không gian, cảnh báo khi xoá thư mục |
| .7 | 31/12/2026 | Bố cục mới trên iPhone, IPA không có phần mở rộng, sửa bản tự ký |
| .5 | 30/12/2026 | Dịch phần thêm Gmail và Outlook |
| .4 | 30/12/2026 | Tiếng Việt, dấu xác minh thương hiệu, mẫu thư, bộ lọc, Người gác cổng |

Kho mã nguồn không có tag .6. Các bản .1 tới .3 nằm trên [trang phát hành](https://github.com/hitechcloudvn/hitechcloud-mail-ios/releases).

## Mở rộng ứng dụng

### Thêm một tính năng

1. **Hàm của lõi.** Thêm đúng chữ ký vào `MailEngine`, rồi thêm câu trả lời cho `SampleEngine` và `FakeEngine`. Trình biên dịch báo chỗ còn thiếu.
2. **Trạng thái.** Tạo `AppModel+<Mảng>.swift`. Trạng thái lưu trữ khai báo trong `AppModel.swift`, vì extension không giữ được.
3. **Màn hình.** Tạo thư mục trong `Features/`, dùng thành phần của `Design/`.
4. **Chuỗi.** Mọi chữ hiện ra đều đi qua danh mục chuỗi. Thêm bản dịch tiếng Việt.
5. **Kiểm thử.** Viết bằng Swift Testing trên `FakeEngine`.
6. Chạy `xcodegen`, dựng và chạy toàn bộ kiểm thử.

Cài đặt do iPhone tự giữ phải được thêm vào `DevicePreferences`, để có trong bản sao lưu.

### Cập nhật lõi thư

Đổi `exactVersion` trong `project.yml`, chạy `xcodegen`, rồi chạy kiểm thử. Nếu lõi đổi chữ ký hàm, sửa `MailEngine` và hai lõi giả.

### Gộp thay đổi từ dự án gốc

Người bảo trì gộp nhánh `upstream/main`, chạy `tools/rebrand/rebrand.py ios --icons`, rồi kiểm tra bằng:

```sh
python3 -B tools/rebrand/rebrand.py ios --check
```

Lệnh trả về 0 khi không còn tên cũ ngoài các đoạn ghi nguồn. Đoạn cố ý nhắc tới dự án gốc đặt giữa hai dấu `hitechcloud:keep`.

## Vận hành và gỡ lỗi

| Hiện tượng khi phát triển | Kiểm tra |
| --- | --- |
| Xcode không thấy tệp mới | Chạy lại `xcodegen` |
| Kiểm thử Keychain lỗi | Thêm `CODE_SIGN_IDENTITY=-` |
| Không tải được gói lõi | Kết nối tới GitHub và phiên bản trong `project.yml` |
| Vẫn dùng lõi cũ | `scripts/local-core.sh status` |
| Bản tự ký không giữ phiên | Nhóm Keychain trong hồ sơ cấp phép; `Shared/Signing.swift` đọc từ `embedded.mobileprovision` |
| Gmail không có đẩy | `HITECHCLOUD_MAIL_GMAIL_TOPIC` trống và chưa có máy chủ đẩy |
| CI lỗi ở tiêu đề PR | Tiêu đề bắt đầu bằng chữ thường, không có dấu chấm cuối |

## Giới hạn kỹ thuật

- Chưa có bản ký chính thức; chưa có TestFlight và App Store.
- Kho mã nguồn chưa ghi nhận lần chạy trên iPhone hoặc iPad thật.
- Chưa có máy chủ đẩy. Phần mở rộng thông báo đã có mã nhưng chưa được dùng.
- Đăng nhập Gmail và Outlook qua HiTechCloud ID phụ thuộc cấu hình phía máy chủ.
- Gửi sau và bộ lọc chạy trên máy, nên phụ thuộc lúc iOS cho ứng dụng chạy.
- Không hỗ trợ POP3, EWS và ActiveSync.
- `docs/app-store.md` là bản nháp, chưa đăng.

## Thuật ngữ

| Thuật ngữ | Nghĩa |
| --- | --- |
| App Group | Vùng dữ liệu dùng chung giữa ứng dụng và phần mở rộng |
| BIMI | Chuẩn công bố logo của tên miền gửi thư |
| CSP | Content-Security-Policy, chính sách giới hạn những gì trang web được tải |
| DMARC | Chuẩn kiểm tra thư có đúng do tên miền ghi ở người gửi hay không |
| IMAP, SMTP | Giao thức nhận và gửi thư |
| IPA | Tệp cài ứng dụng của iOS |
| JMAP | Giao thức thư qua HTTPS |
| Keychain (Chuỗi khoá) | Kho bí mật của hệ điều hành |
| Main actor | Luồng xử lý giao diện trong Swift |
| OAuth, PKCE | Cách đăng nhập trên trang của nhà cung cấp mà không đưa mật khẩu cho ứng dụng |
| OpenPGP, S/MIME | Hai chuẩn ký số và mã hoá thư |
| Provisioning profile | Hồ sơ cấp phép của Apple, gắn ứng dụng với chứng chỉ và thiết bị |
| UniFFI | Công cụ sinh mã để gọi Rust từ Swift |
| VMC | Chứng chỉ xác nhận logo thuộc về thương hiệu |
| WKD | Cách tìm khoá OpenPGP trên tên miền của người nhận |
| XCFramework | Gói thư viện nhị phân cho nhiều nền tảng Apple |
| XcodeGen | Công cụ tạo dự án Xcode từ `project.yml` |
