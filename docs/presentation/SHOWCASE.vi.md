<p align="center"><img src="images/banner-vi.png" alt="HiTechCloud Mail cho iPhone và iPad"></p>

# Showcase: HiTechCloud Mail cho iPhone và iPad

[English](SHOWCASE.md) · **Tiếng Việt** · [Về README](../../README.vi.md)

Ứng dụng thư SwiftUI cho iOS 26, thư và phiên đăng nhập nằm trên máy.

Tải về: [PowerPoint](hitechcloud-mail-ios-vi.pptx) · [PDF](hitechcloud-mail-ios-vi.pdf)

Tài liệu đầy đủ: [mục lục](../vi/README.md) · [bài trình bày 108 trang](hitechcloud-mail-ios-day-du-vi.pdf) · [catalog](hitechcloud-mail-ios-catalog-vi.pdf) · [sổ tay kỹ thuật](hitechcloud-mail-ios-so-tay-ky-thuat-vi.pdf)

## Xoay quanh chiếc điện thoại, không phải máy chủ

| Trước đây | Với dự án này |
| --- | --- |
| Dịch vụ thông báo đọc thư để báo cho bạn | iPhone tự tải và tự đọc thư mới |
| Người gửi nào cũng là chữ cái xám | Logo xác minh chỉ hiện khi thư qua được DMARC |
| Thư người lạ nằm cạnh thư người nhà | Người gác cổng giữ thư đầu tiên chờ bạn quyết định |

## Dùng hằng ngày

<img src="images/features-vi.png" alt="Nhóm hộp thư; Cuộc trò chuyện dễ đọc; Tạm ẩn; S/MIME và OpenPGP; Bộ lọc; 26 ngôn ngữ">

## Hình ảnh thực tế

**Hộp thư đến trên iPhone, giao diện sáng**

<img src="../../.github/assets/screens/en-inbox-light.png" alt="Hộp thư đến trên iPhone, giao diện sáng">

**Một cuộc trò chuyện ở giao diện tối**

<img src="../../.github/assets/screens/en-thread-dark.png" alt="Một cuộc trò chuyện ở giao diện tối">

**Hộp thư đến với giao diện tiếng Việt**

<img src="../../.github/assets/screens/vi-inbox-light.png" alt="Hộp thư đến với giao diện tiếng Việt">

## Thư đến với bạn thế nào

<img src="images/flow-vi.png" alt="Đăng nhập → Đồng bộ → Lưu trữ → Đọc">

## Trong repo

| Thành phần | Nhiệm vụ |
| --- | --- |
| HiTechCloudMail/ | Ứng dụng: giao diện SwiftUI, tác vụ nền, cài đặt |
| Lõi thư | Gói Swift kèm XCFramework dựng sẵn |
| project.yml | Mô tả dự án Xcode cho XcodeGen |
| docs/ | Hướng dẫn phát triển, thư mẫu và số liệu sử dụng |

## Chạy thử trên trình giả lập

1. Cài Xcode 26 và XcodeGen trên máy Mac
2. Chạy xcodegen rồi mở dự án
3. Chạy scheme HiTechCloudMail
4. Thêm tài khoản IMAP bằng mật khẩu ứng dụng

```bash
git clone https://github.com/hitechcloudvn/hitechcloud-mail-ios
cd hitechcloud-mail-ios

# Xcode 26 on a Mac, no Rust needed
brew install xcodegen
xcodegen
open HiTechCloudMail.xcodeproj

# run the "HiTechCloudMail" scheme on an iOS 26 simulator
```

## Những gì chưa có

- **IPA chưa ký.** Muốn cài bản phát hành, bạn tự ký bằng tài khoản Apple Developer
- **Chưa có App Store, TestFlight.** Bản phát hành chỉ có trên GitHub
- **Chỉ làm mới trong nền.** HiTechCloud chưa chạy máy chủ đẩy, iOS tự chọn lúc kiểm tra
- **Cần iOS 26 trở lên.** Các bản iOS cũ hơn không được hỗ trợ

## Xem trước bài giới thiệu

[<img src="images/deck-vi.png" alt="Xem trước bài giới thiệu">](hitechcloud-mail-ios-vi.pdf)
