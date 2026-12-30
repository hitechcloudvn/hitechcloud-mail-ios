# Giới thiệu HiTechCloud Mail cho iPhone và iPad

HiTechCloud Mail là ứng dụng email cho iPhone và iPad, chạy trên iOS 26 trở lên. Bạn thêm các tài khoản email đang có, rồi đọc, trả lời, sắp xếp và tìm thư của tất cả tài khoản trong một ứng dụng.

Tài liệu này viết theo bản **1.0.0-hitechcloud.8** (ngày 31/12/2026 trong [CHANGELOG](../../CHANGELOG.md)). Cách dùng từng màn hình nằm ở [Hướng dẫn sử dụng](HUONG-DAN-SU-DUNG.md), phần cho kỹ sư nằm ở [Tài liệu kỹ thuật](KY-THUAT.md).

![Hộp thư đến, ngăn kéo Hộp thư và lúc chọn nhiều thư trên iPhone](images/hop-thu.png)

Ảnh trong tài liệu chụp từ ứng dụng thật trên trình giả lập iPhone, với thư mẫu bằng tiếng Anh. Tên người và nội dung thư trong ảnh là dữ liệu mẫu.

## Ứng dụng làm được gì

- **Gom nhiều tài khoản.** Gmail, Microsoft, máy chủ JMAP, và mọi địa chỉ có IMAP và SMTP. Mục **Tất cả hộp thư đến** hiện thư của mọi tài khoản trong một danh sách.
- **Giữ hộp thư gọn.** Vuốt để đánh dấu xong, tạm ẩn thư tới lúc cần, chia hộp thư đến thành nhóm, để bộ lọc tự sắp xếp thư mới.
- **Chặn người lạ.** **Người gác cổng** giữ thư đầu tiên của người bạn chưa quen, cho tới khi bạn chấp nhận hoặc chặn.
- **Bảo vệ nội dung.** Ký số và mã hoá thư bằng OpenPGP hoặc S/MIME. Bản thư lưu trên máy được mã hoá.
- **Dùng bằng tiếng Việt.** Giao diện có 26 ngôn ngữ, theo ngôn ngữ của máy hoặc do bạn chọn.

## Dành cho ai

| Bạn là | Ứng dụng giúp gì |
| --- | --- |
| Người có nhiều địa chỉ email | Xem chung một danh sách, tìm trong mọi tài khoản, tách công việc và cá nhân bằng **Không gian** |
| Công ty dùng email tên miền riêng | Thêm địa chỉ qua IMAP và SMTP hoặc JMAP; ứng dụng tự tìm máy chủ từ địa chỉ |
| Người cần ký hoặc mã hoá thư | Quản lý khoá OpenPGP và chứng chỉ S/MIME ngay trong ứng dụng |
| Người quan tâm tới riêng tư | Không quảng cáo; các bản phát hành không gửi số liệu sử dụng; điểm ảnh theo dõi không được tải |
| Kỹ sư muốn xem hoặc sửa mã nguồn | Toàn bộ mã ứng dụng mở theo giấy phép GPL-3.0-or-later |

## Kết nối được với dịch vụ nào

| Tài khoản | Cách kết nối | Tình trạng |
| --- | --- | --- |
| Gmail, Google Workspace | **Gmail qua HiTechCloud ID** | Chỉ dùng được sau khi HiTechCloud bật đăng nhập này trên máy chủ |
| Gmail | **Địa chỉ khác**, dùng mật khẩu ứng dụng (IMAP và SMTP) | Dùng được, cần bật Xác minh 2 bước ở Google |
| Outlook.com, Hotmail, Microsoft 365 | **Outlook qua HiTechCloud ID** | Chỉ dùng được sau khi HiTechCloud bật đăng nhập này trên máy chủ |
| Fastmail, Stalwart, máy chủ JMAP | JMAP, với API token hoặc mật khẩu | Dùng được |
| iCloud, Yahoo, Zoho, máy chủ của công ty | IMAP và SMTP, với mật khẩu hoặc mật khẩu ứng dụng | Dùng được |

**HiTechCloud ID** là tài khoản đăng nhập chung của HiTechCloud. **Mật khẩu ứng dụng** là mật khẩu riêng do nhà cung cấp email tạo cho một ứng dụng, khác với mật khẩu chính của bạn.

Ứng dụng chưa hỗ trợ POP3, cũng chưa hỗ trợ Exchange qua EWS hoặc ActiveSync.

## Các nhóm tính năng

### Hộp thư

- Thanh tìm kiếm ở đầu mỗi danh sách, ngăn kéo **Hộp thư** ở bên trái, nút **Soạn thư** nổi ở góc dưới.
- Hộp thư đến chia thành **Người**, **Thông báo** và **Bản tin**, hoặc **Quan trọng** và **Khác**. Bạn bật riêng cho từng tài khoản.
- **Không gian** gom tài khoản theo việc. Khi mở một Không gian, hộp thư, tìm kiếm và địa chỉ gửi chỉ gồm tài khoản trong đó.
- Chọn nhiều cuộc trò chuyện rồi xử lý một lần, có **Hoàn tác**.
- Nhãn, thư mục, gắn sao, dọn sạch thùng rác và thư rác.

### Đọc thư

- Thư cùng chủ đề gộp thành một cuộc trò chuyện. Bạn có thể tắt để mỗi thư là một dòng.
- Xem theo định dạng gốc hoặc theo chế độ đọc, ở giao diện sáng hoặc tối.
- Logo doanh nghiệp chỉ hiện khi thư được chứng minh là do doanh nghiệp đó gửi. Dấu xanh cho biết logo có chứng chỉ xác nhận.
- Tệp đính kèm mở xem ngay, lời mời họp thêm được vào Lịch.

### Soạn và gửi

- Chữ ký theo tài khoản, có ảnh; mẫu thư cho các thư hay viết; tệp đính kèm tổng cộng tối đa 25 MB.
- **Hoàn tác gửi** trong 5 giây theo mặc định, có thể đổi thành 10, 20, 30 giây hoặc tắt.
- **Gửi sau** vào giờ bạn chọn. Thư chờ trên iPhone này và được gửi khi ứng dụng chạy được vào lúc đó hoặc sớm nhất sau đó.

### Sắp xếp và tìm

- **Tạm ẩn** cất thư đi và đưa lại vào lúc bạn chọn, hoặc chỉ nhắc khi không ai trả lời.
- **Bộ lọc** xử lý thư mới: bỏ qua hộp thư đến, đánh dấu đã đọc, gắn sao, gắn nhãn, chuyển thư mục hoặc chuyển vào thùng rác.
- Tìm trong một tài khoản hoặc mọi tài khoản, theo người, có tệp đính kèm, chưa đọc hoặc theo thời gian.

### Giao diện

- Theo hệ thống, sáng hoặc tối; sáu bộ màu; bốn cỡ chữ cho nội dung thư.
- Theo cỡ chữ động của iOS. iPad có thanh bên, danh sách và cuộc trò chuyện cạnh nhau, dùng được phím tắt của bàn phím rời.

## Riêng tư và bảo mật

- **Mật khẩu và phiên đăng nhập** nằm trong Chuỗi khoá (Keychain) của máy, không đồng bộ sang thiết bị khác.
- **Bản thư lưu trên máy** được mã hoá và không vào bản sao lưu của iPhone.
- **Thư đi thẳng** giữa máy của bạn và nhà cung cấp email. Khi đăng nhập qua HiTechCloud ID, máy chủ chỉ giữ phiên đăng nhập và cấp quyền ngắn hạn; nội dung thư không đi qua đó.
- **Kết nối** luôn kiểm tra chứng chỉ của máy chủ.
- **Hình ảnh từ xa** được tải theo mặc định, trừ thư trong Thư rác, Thùng rác và thư mã hoá S/MIME. Bạn có thể tắt trong **Cài đặt › Giao diện**.
- **Số liệu sử dụng:** các bản phát hành của HiTechCloud không gửi. Chi tiết ở [telemetry.md](../telemetry.md).

## Những gì chưa có

Bạn nên biết trước các điểm này:

1. **Tệp cài chưa ký.** Mỗi bản phát hành có tệp IPA chưa ký. Bạn phải ký bằng chứng chỉ Apple của mình thì iPhone mới cài được.
2. **Chưa có trên App Store và TestFlight.**
3. **Chưa có ghi nhận chạy thử trên máy thật** trong kho mã nguồn. Kiểm thử tự động và ảnh chụp đều chạy trên trình giả lập.
4. **Gmail và Outlook qua HiTechCloud ID** cần HiTechCloud bật trên máy chủ.
5. **Chưa có thông báo đẩy tức thì.** HiTechCloud chưa chạy máy chủ đẩy. Khi ứng dụng đóng, iOS quyết định lúc nào kiểm tra thư.
6. **Không giữ toàn bộ thư trên máy.** Ứng dụng giữ các danh sách và thư đã tải gần đây, phần còn lại tải khi cần.
7. **Cần iOS 26 trở lên.** Trên iPhone, ứng dụng chỉ chạy dọc.

## Nguồn gốc và giấy phép

<!-- hitechcloud:keep -->
HiTechCloud Mail là bản chỉnh sửa của [Nimbra cho iOS](https://github.com/nimbra-mail/ios), một dự án mã nguồn mở. HiTechCloud đổi thương hiệu và sửa thêm theo giấy phép GPL-3.0-or-later. Nhóm Nimbra không phát hành, không bảo trợ và không hỗ trợ bản này.
<!-- /hitechcloud:keep -->

Tác giả gốc ghi trong [NOTICE](../../NOTICE). Những gì HiTechCloud thay đổi ghi trong [CHANGES-HITECHCLOUD.md](../../CHANGES-HITECHCLOUD.md).

HiTechCloud còn có bản cho [Mac, Windows, Linux](https://github.com/hitechcloudvn/hitechcloud-mail-desktop), [Android](https://github.com/hitechcloudvn/hitechcloud-mail-android) và [HarmonyOS](https://github.com/hitechcloudvn/hitechcloud-mail-harmony). Tất cả dùng chung một [lõi thư](https://github.com/hitechcloudvn/hitechcloud-mail-desktop-core) viết bằng Rust.

## Liên hệ

- Trang chủ: [hitechcloud.vn](https://hitechcloud.vn)
- Hỗ trợ: [support.hitechcloud.vn](https://support.hitechcloud.vn)
- Mã nguồn và bản phát hành: [github.com/hitechcloudvn/hitechcloud-mail-ios](https://github.com/hitechcloudvn/hitechcloud-mail-ios)
