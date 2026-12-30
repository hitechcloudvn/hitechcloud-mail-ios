<p align="center"><img src="docs/presentation/images/banner-vi.png" alt="HiTechCloud Mail cho iPhone và iPad: Ứng dụng thư SwiftUI cho iOS 26, thư và phiên đăng nhập nằm trên máy"></p>

# HiTechCloud Mail cho iPhone và iPad

[English](README.md) · **Tiếng Việt**

Ứng dụng email cho iPhone và iPad, viết bằng Swift 6 và SwiftUI. Ứng dụng đọc tài khoản Gmail, Microsoft, JMAP, IMAP và SMTP trên cùng lõi Rust với HiTechCloud Mail trên máy tính. Phiên đăng nhập nằm trong Keychain, thư nằm trong kho mã hoá và không vào bản sao lưu. Dự án ở giai đoạn đầu, là bản chỉnh sửa của một dự án mã nguồn mở ghi trong NOTICE.

**Showcase**: [tính năng, luồng xử lý, thành phần](docs/presentation/SHOWCASE.vi.md) · **Bài giới thiệu**: [PowerPoint](docs/presentation/hitechcloud-mail-ios-vi.pptx), [PDF](docs/presentation/hitechcloud-mail-ios-vi.pdf)

**Tài liệu đầy đủ**: [mục lục và hướng dẫn](docs/vi/README.md) · [bài trình bày 108 trang](docs/presentation/hitechcloud-mail-ios-day-du-vi.pdf) ([PowerPoint](docs/presentation/hitechcloud-mail-ios-day-du-vi.pptx)) · [catalog](docs/presentation/hitechcloud-mail-ios-catalog-vi.pdf) · [sổ tay kỹ thuật](docs/presentation/hitechcloud-mail-ios-so-tay-ky-thuat-vi.pdf)

<p align="center"><img src="docs/presentation/images/features-vi.png" alt="Dùng hằng ngày: Nhóm hộp thư; Cuộc trò chuyện dễ đọc; Tạm ẩn; S/MIME và OpenPGP; Bộ lọc; 26 ngôn ngữ"></p>

<p align="center">
<img src=".github/assets/screens/en-inbox-light.png" width="32%" alt="Hộp thư đến trên iPhone, giao diện sáng">
<img src=".github/assets/screens/en-thread-dark.png" width="32%" alt="Một cuộc trò chuyện ở giao diện tối">
<img src=".github/assets/screens/vi-inbox-light.png" width="32%" alt="Hộp thư đến với giao diện tiếng Việt">
</p>

## Cách hoạt động

<p align="center"><img src="docs/presentation/images/flow-vi.png" alt="Đăng nhập → Đồng bộ → Lưu trữ → Đọc"></p>

## Nguồn gốc

> **HiTechCloud Mail** là bản chỉnh sửa của một dự án mã nguồn mở, do [HiTechCloud](https://hitechcloud.vn) đổi thương hiệu theo cùng giấy phép GPL-3.0-or-later. Dự án gốc và tác giả được ghi trong [NOTICE](NOTICE), các thay đổi trong [CHANGES-HITECHCLOUD.md](CHANGES-HITECHCLOUD.md).

## Tính năng

- **Mọi tài khoản một nơi.** Gmail, Microsoft, JMAP và mọi địa chỉ có IMAP, SMTP. Tạm tắt tài khoản chưa cần; mở được hộp thư dùng chung của Microsoft.
- **Mọi thứ trong tầm tay.** Thanh tìm kiếm ở đầu mỗi danh sách; hộp thư, tài khoản, nhãn và Cài đặt trong ngăn kéo bên trái; nút Soạn thư nổi ở góc dưới bên phải.
- **Hộp thư đến chia nhóm.** Người, Thông báo và Bản tin, hoặc Quan trọng và Khác, bật cho từng tài khoản khi bạn muốn.
- **Người gửi đã xác minh.** Logo thương hiệu (BIMI) kèm dấu xác minh khi chứng chỉ khẳng định logo là của họ. Kiểm tra chữ ký S/MIME, OpenPGP; ký và mã hoá bằng chứng chỉ của bạn.
- **Người gác cổng.** Thư đầu tiên từ người lạ chờ bạn nhận hoặc chặn, không thông báo.
- **Một chạm là xong.** Xong, Xoá và Đánh dấu chưa đọc ở đầu cuộc trò chuyện, Tạm ẩn trong menu Thêm; Trả lời, Trả lời tất cả và Chuyển tiếp ở cuối. Trong danh sách, chạm ngôi sao, vuốt, hoặc chạm ảnh người gửi để chọn nhiều thư.
- **Tạm ẩn và nhắc lại.** Đến lúc bạn chọn thư mới quay lại, hoặc chỉ nhắc khi chưa ai trả lời.
- **Soạn thư, mẫu thư, bộ lọc.** Chữ ký theo tài khoản, định dạng, tệp đính kèm, hoàn tác gửi và gửi sau; thư mới tự sắp xếp.
- **Tìm kiếm, nhãn, chặn.** Tìm trong mọi tài khoản và theo người.
- **Liquid Glass và cỡ chữ động.** Theo cỡ chữ của hệ thống, sáng và tối.
- **26 ngôn ngữ,** có tiếng Việt, theo ngôn ngữ của máy hoặc do bạn chọn.

## Tài khoản

| Tài khoản | Cách kết nối |
| --- | --- |
| Gmail, Google Workspace | Đăng nhập Google qua HiTechCloud ID khi HiTechCloud mở tính năng này; trước lúc đó, chọn **Địa chỉ khác** và dùng [mật khẩu ứng dụng](https://myaccount.google.com/apppasswords) (IMAP và SMTP) |
| Outlook.com, Hotmail, Microsoft 365 | Đăng nhập Microsoft qua HiTechCloud ID, khi HiTechCloud mở tính năng này |
| Fastmail, Stalwart, máy chủ JMAP bất kỳ | JMAP, với mã API hoặc mật khẩu |
| iCloud, Yahoo, Zoho, máy chủ riêng của công ty | IMAP và SMTP, tự tìm máy chủ từ địa chỉ, với mật khẩu hoặc mật khẩu ứng dụng |

Chưa hỗ trợ: POP3, và Exchange qua EWS hoặc ActiveSync.

## Cài đặt

Ứng dụng chưa có trên App Store hay TestFlight. Mỗi [bản phát hành](https://github.com/hitechcloudvn/hitechcloud-mail-ios/releases) có tệp IPA cho iOS 26 trở lên nhưng **chưa ký**: iPhone chỉ cài được sau khi bạn ký tệp bằng tài khoản Apple Developer của mình.

Muốn tự dựng trên Mac với Xcode 26, xem [hướng dẫn phát triển](docs/development.md) (tiếng Anh).

## Quyền riêng tư

- **Thư nằm trên iPhone,** được mã hoá. Ứng dụng nói chuyện thẳng với nhà cung cấp thư của bạn. Khi đăng nhập Gmail hay Outlook, HiTechCloud ID giữ phiên đăng nhập và cấp quyền truy cập ngắn hạn cho ứng dụng; nội dung thư không đi qua đó.
- **Mật khẩu chỉ nằm trong Keychain** của máy, không đồng bộ, không vào bản sao lưu.
- **Danh bạ, Gravatar, biểu tượng trang web** chỉ dùng khi bạn bật.
- **Thông báo đẩy tức thì chưa bật,** vì HiTechCloud chưa vận hành máy chủ đẩy; thư mới đến theo chế độ làm mới nền của iOS.
- **Không gửi số liệu sử dụng.** Các bản phát hành của HiTechCloud không gửi gì cả. Chi tiết ở [docs/telemetry.md](docs/telemetry.md).

## HiTechCloud Mail trên mọi thiết bị

| Thiết bị | Tải về | Ngôn ngữ |
| --- | --- | --- |
| [Mac, Windows, Linux](https://github.com/hitechcloudvn/hitechcloud-mail-desktop) | [Trang phát hành](https://github.com/hitechcloudvn/hitechcloud-mail-desktop/releases/latest), hoặc [Homebrew](https://github.com/hitechcloudvn/homebrew-tap) | 26 |
| [Android](https://github.com/hitechcloudvn/hitechcloud-mail-android) | [Trang phát hành](https://github.com/hitechcloudvn/hitechcloud-mail-android/releases) | 26 |
| [iPhone và iPad](https://github.com/hitechcloudvn/hitechcloud-mail-ios) | [Trang phát hành](https://github.com/hitechcloudvn/hitechcloud-mail-ios/releases) | 26 |
| [HarmonyOS](https://github.com/hitechcloudvn/hitechcloud-mail-harmony) | [Trang phát hành](https://github.com/hitechcloudvn/hitechcloud-mail-harmony/releases) (chưa chạy thử trên máy thật) | Anh, Việt |

Tất cả dùng chung một [lõi thư](https://github.com/hitechcloudvn/hitechcloud-mail-desktop-core) viết bằng Rust.

## Đóng góp

Xem [CONTRIBUTING.md](CONTRIBUTING.md). Phát hiện lỗ hổng bảo mật? Hãy báo riêng theo [SECURITY.md](SECURITY.md). Có câu hỏi? Liên hệ [HiTechCloud Support](https://support.hitechcloud.vn).

## Giấy phép

GPL-3.0-or-later ([LICENSE](LICENSE)), kèm điều khoản bổ sung cho các kho ứng dụng ([APP_STORE_EXCEPTION.md](APP_STORE_EXCEPTION.md)).

## Tài liệu dự án

[Giấy phép](LICENSE) · [Thông báo pháp lý](NOTICE) · [Chính sách bảo mật](SECURITY.md) · [Đóng góp](CONTRIBUTING.md) · [Quy tắc ứng xử](CODE_OF_CONDUCT.md) · [Hỗ trợ](SUPPORT.md) · [Nhật ký thay đổi](CHANGELOG.md)
