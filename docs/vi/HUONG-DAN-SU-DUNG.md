# Hướng dẫn sử dụng

Hướng dẫn này đi từ cài đặt, thêm tài khoản tới từng màn hình của HiTechCloud Mail trên iPhone và iPad, theo bản **1.0.0-hitechcloud.8**. Tên nút và mục viết **đậm**, đúng như trong ứng dụng khi dùng tiếng Việt.

## Cài đặt

### Bạn cần có

- iPhone hoặc iPad chạy iOS 26 trở lên.
- Một chứng chỉ ký của Apple, thường là từ tài khoản Apple Developer của bạn hoặc của công ty.
- Địa chỉ email và cách đăng nhập của nó: mật khẩu, mật khẩu ứng dụng hoặc API token.

Ứng dụng chưa có trên App Store và TestFlight. Tệp trong bản phát hành **chưa ký**, nên iPhone chưa cài được ngay.

### Chọn đúng tệp

Mở [trang phát hành](https://github.com/hitechcloudvn/hitechcloud-mail-ios/releases) và tải một trong hai tệp:

| Tệp | Khi nào dùng |
| --- | --- |
| `HiTechCloudMail-1.0.0-hitechcloud.8-unsigned.ipa` | Chứng chỉ của bạn ký được cả ứng dụng và phần mở rộng thông báo (hai App ID) |
| `HiTechCloudMail-1.0.0-hitechcloud.8-unsigned-no-extensions.ipa` | Chứng chỉ chỉ dùng cho một App ID |
| `SHA256SUMS.txt` | Kiểm tra tệp tải về có nguyên vẹn |

App ID là mã Apple cấp cho mỗi ứng dụng hoặc phần mở rộng. Phần mở rộng thông báo chỉ có việc khi có máy chủ đẩy, mà HiTechCloud chưa chạy máy chủ này. Vì vậy tệp không có phần mở rộng vẫn đọc, gửi và nhận thư như thường.

### Kiểm tra, ký và cài

1. Tải tệp IPA và `SHA256SUMS.txt` về cùng một thư mục.
2. Trên Mac, chạy `shasum -a 256 -c SHA256SUMS.txt --ignore-missing`. Kết quả `OK` nghĩa là tệp đúng.
3. Ký tệp bằng công cụ ký bạn đang dùng, với chứng chỉ và hồ sơ cấp phép (provisioning profile) của bạn.
4. Cài tệp đã ký lên iPhone hoặc iPad.
5. Mở **HiTechCloud Mail**.

Từ bản .7, bản bạn tự ký giữ được phiên đăng nhập: ứng dụng đọc nhóm Chuỗi khoá từ chính hồ sơ cấp phép đã dùng để ký. Nếu đang dùng bản cũ hơn, hãy cập nhật.

Có máy Mac và Xcode 26 thì bạn có thể tự dựng. Xem [Tài liệu kỹ thuật](KY-THUAT.md).

### Cập nhật

Ứng dụng không tự cập nhật. Khi có bản mới, tải tệp mới, ký bằng cùng chứng chỉ và cài đè lên. Trước khi cập nhật, bạn nên xuất cài đặt ở **Cài đặt**, phần **SAO LƯU**.

## Thêm tài khoản

Lần đầu mở, ứng dụng đưa bạn tới màn hình thêm hộp thư. Sau này, vào **Cài đặt › Thêm tài khoản**.

![Màn hình thêm hộp thư, ngăn kéo khi mở một tài khoản và hộp thư với cỡ chữ lớn](images/them-tai-khoan.png)

### Gmail bằng mật khẩu ứng dụng

Đây là cách dùng được ngay, không cần HiTechCloud ID.

1. Bật Xác minh 2 bước trong Tài khoản Google.
2. Mở [trang mật khẩu ứng dụng của Google](https://myaccount.google.com/apppasswords) và tạo một mật khẩu 16 chữ cái.
3. Trong ứng dụng, chọn **Địa chỉ khác** và nhập địa chỉ Gmail.
4. Dán mật khẩu ứng dụng vào ô **Mật khẩu ứng dụng**, rồi chạm **Đăng nhập**.

### Gmail và Outlook qua HiTechCloud ID

1. Chọn **Gmail qua HiTechCloud ID** hoặc **Outlook qua HiTechCloud ID**.
2. Đăng nhập HiTechCloud ID.
3. Trên trang của Google hoặc Microsoft, cho phép ứng dụng truy cập thư.

Cách này chỉ chạy khi HiTechCloud đã bật trên máy chủ. Nếu chưa bật, ứng dụng báo rõ lý do. Lúc đó, dùng mật khẩu ứng dụng cho Gmail. Outlook chưa có cách thay thế.

### Địa chỉ khác

1. Chọn **Địa chỉ khác** và nhập địa chỉ email. Ứng dụng tự tìm máy chủ.
2. Nhập thứ mà nhà cung cấp yêu cầu:

| Nhà cung cấp | Bạn nhập |
| --- | --- |
| iCloud | Mật khẩu ứng dụng tạo ở account.apple.com |
| Yahoo, AOL | Mật khẩu ứng dụng tạo trong phần Account security |
| Fastmail | API token có quyền Mail và Email submission |
| Zoho, máy chủ công ty | Mật khẩu, hoặc mật khẩu ứng dụng nếu bật đăng nhập hai bước |
| Máy chủ có JMAP | Mật khẩu, mật khẩu ứng dụng hoặc khoá API |

3. Nếu không tìm được máy chủ, chọn **Tự nhập máy chủ**. Điền **Tên người dùng**, **Máy chủ**, **Cổng** và **Bảo mật** (SSL/TLS hoặc STARTTLS) cho **THƯ ĐẾN (IMAP)** và **THƯ ĐI (SMTP)**. Người quản trị email của bạn có các thông tin này.

Hai cảnh báo bạn có thể gặp:

- **Chứng chỉ cấp cho tên khác.** Ứng dụng cho biết tên đó và hỏi bạn có dùng không. Chỉ đồng ý khi bạn nhận ra tên máy chủ của nhà cung cấp.
- **Máy chủ JMAP thuộc tổ chức khác.** Ai đó có thể đang giả làm nhà cung cấp để lấy mật khẩu. Chỉ tiếp tục khi chính nhà cung cấp đưa bạn máy chủ này.

### Lần tải đầu tiên

Ứng dụng hiện thông báo đang tải thư lần đầu cho tới khi hộp thư đến có thư. Bạn có thể thêm tài khoản khác ngay lúc đó.

## Hộp thư trên iPhone

![Hộp thư đến, ngăn kéo Hộp thư và lúc chọn nhiều thư](images/hop-thu.png)

| Vị trí | Dùng để |
| --- | --- |
| Nút ☰, hoặc vuốt từ cạnh trái | Mở ngăn kéo **Hộp thư** |
| **Tìm trong thư** | Mở tìm kiếm |
| Ảnh tài khoản, góc trên bên phải | Đổi tài khoản, thêm tài khoản, mở **Cài đặt** |
| Các ô **Người**, **Thông báo**, **Bản tin** | Chỉ xem một nhóm của hộp thư đến |
| Nút ⋯ | **Chọn**, **Đánh dấu tất cả đã đọc**, hoặc chỉ hiện thư chưa đọc |
| Ngôi sao cuối dòng | Gắn sao hoặc bỏ sao |
| **Soạn thư** | Viết thư mới |

Thư chưa đọc có tên người gửi, tiêu đề và giờ viết đậm. Kéo danh sách xuống để kiểm tra thư ngay.

### Ngăn kéo Hộp thư

Ngăn kéo có, từ trên xuống: tài khoản, **Mẫu thư**, các nhóm của hộp thư đến, các hộp thư (**Có gắn sao**, **Đã tạm ẩn**, **Đã gửi**, **Thư nháp**, **Thư rác**, **Thùng rác**…), nhãn hoặc thư mục, thanh Không gian và **Cài đặt**.

- Nút mặt trời ở góc trên đổi nhanh giao diện theo hệ thống, sáng hoặc tối.
- **Sửa** cạnh chữ TÀI KHOẢN đổi thứ tự tài khoản.
- Mục **Đã hẹn gửi** chỉ hiện khi có thư đang chờ gửi.

### Vuốt

| Thao tác | Mặc định |
| --- | --- |
| Vuốt sang phải | **Xong** |
| Vuốt sang trái | **Tạm ẩn** |
| Vuốt hết cỡ sang trái | **Thùng rác** |

Đổi trong **Cài đặt**, phần **THAO TÁC VUỐT**. Mỗi hướng nhận một trong các việc: **Xong**, **Tạm ẩn**, **Thùng rác**, **Đã đọc**, **Gắn sao** hoặc **Không có**. **Xong** đưa cuộc trò chuyện ra khỏi hộp thư đến và vẫn giữ thư.

### Chọn nhiều thư

1. Chạm ảnh người gửi, hoặc chọn **Chọn** trong menu ⋯.
2. Chạm các cuộc trò chuyện cần xử lý, hoặc **Chọn tất cả**.
3. Chọn việc ở thanh phía trên: xong, đã đọc, gắn sao, nhãn, chuyển thư mục, tạm ẩn, thư rác, thùng rác.

Thông báo ngắn ở cuối màn hình cho biết tiến độ. Nút huỷ dừng phần chưa gửi lên máy chủ. **Hoàn tác** đảo lại toàn bộ. Cuộc trò chuyện nào máy chủ từ chối sẽ quay lại danh sách kèm lý do.

### Chia nhóm hộp thư đến

Vào **Cài đặt**, mở tài khoản, chọn **Danh mục hộp thư đến**:

- **Tắt**: một danh sách duy nhất. Đây là mặc định.
- **Danh mục**: **Người**, **Thông báo** và **Bản tin**.
- **Quan trọng và Khác**: hai nhóm.

Thư của một người vào sai nhóm thì mở thư, chọn **Luôn hiện trong…** trong menu ⋯. Với Gmail, **Phân loại cả trên Gmail** chuyển thư tự động ra khỏi mục Chính của Gmail trên mọi thiết bị. Tắt mục này về sau không đưa thư đã chuyển trở lại.

## Đọc thư

![Một cuộc trò chuyện ở giao diện sáng, giao diện tối và cỡ chữ lớn](images/doc-thu.png)

### Nút trên màn hình

- Phía trên: **Xong**, **Chuyển vào thùng rác**, **Đánh dấu chưa đọc**, **Thêm**.
- Cạnh tiêu đề: ngôi sao.
- Phía dưới: **Trả lời**, **Trả lời tất cả**, **Chuyển tiếp**.

### Menu Thêm

| Mục | Việc |
| --- | --- |
| **Tạm ẩn…** | Cất cuộc trò chuyện tới lúc bạn chọn |
| **Chuyển tiếp dưới dạng tệp đính kèm** | Gửi nguyên thư gốc thành tệp `.eml` |
| **Gắn nhãn…**, **Chuyển vào…** | Xếp vào nhãn hoặc thư mục |
| **Huỷ đăng ký** | Ngừng nhận bản tin, khi thư có thông tin huỷ |
| **Lọc các thư như thế này** | Tạo bộ lọc từ thư đang mở |
| **Sao chép liên kết HiTechCloud Mail** | Chép liên kết mở đúng thư này trên thiết bị có ứng dụng và có thư đó |
| **Mở trong Gmail** | Chỉ có với tài khoản Gmail |
| **Báo cáo thư rác**, **Chặn người gửi** | Đưa vào thư rác, hoặc chặn hẳn người gửi |

### Cuộc trò chuyện dài

Khi mở, ứng dụng mở sẵn các thư chưa đọc và thư mới nhất. Từ năm thư trở lên, phần giữa gộp thành một dòng; chạm để hiện hết. Bạn có thể đổi thứ tự ở **Cài đặt › Giao diện › Thư mới nhất ở trên cùng**.

### Hình ảnh trong thư

Hình ảnh từ xa là ảnh nằm trên máy chủ của người gửi. Ứng dụng tải ảnh theo mặc định, trừ thư trong **Thư rác**, **Thùng rác** và thư mã hoá S/MIME. Điểm ảnh theo dõi không được tải.

Muốn tự quyết định: tắt **Tải hình ảnh từ xa** trong **Cài đặt › Giao diện**. Khi đó mỗi thư có nút **Tải hình ảnh**. Bạn có thể cho phép luôn một địa chỉ hoặc cả tên miền; ứng dụng chỉ áp dụng khi thư chứng minh được là do họ gửi.

### Người gửi đã xác minh và con dấu bảo mật

- **Dấu xanh cạnh tên**: logo của thương hiệu có chứng chỉ xác nhận, và thư đã qua kiểm tra người gửi.
- **Con dấu trên thư**: thư có ký số hoặc mã hoá. Chạm vào để xem ai ký và chữ ký có tin được không.
- **Cảnh báo khoá đã đổi**: khoá của người gửi khác lần trước. Hãy hỏi lại họ qua kênh khác trước khi chọn **Chấp nhận khoá mới**.

### Tệp đính kèm và lời mời

Chạm tệp để xem, rồi chia sẻ hoặc lưu. Tệp mở từ thư được xoá khỏi bộ nhớ tạm khi bạn đóng phần xem. Với lời mời họp, chọn **Thêm vào Lịch**.

## Soạn và gửi thư

![Màn hình soạn thư, danh sách Mẫu thư và danh sách Đã hẹn gửi](images/soan-thu.png)

1. Chạm **Soạn thư**, hoặc **Trả lời** trong một thư.
2. Kiểm tra dòng **Từ**. Chạm để đổi địa chỉ gửi.
3. Nhập người nhận ở **Đến**. Chạm **Cc Bcc** khi cần.
4. Nhập **Tiêu đề** và nội dung. Thanh định dạng có đậm, nghiêng, gạch chân, danh sách và liên kết.
5. Chạm kẹp giấy để đính kèm ảnh hoặc tệp, tổng tối đa 25 MB.
6. Chạm nút gửi.

Thư nháp tự lưu khi bạn ngừng gõ. Khi đóng thư đang viết, ứng dụng hỏi lưu hay xoá thư nháp.

### Hoàn tác gửi

Sau khi gửi, thư được giữ lại 5 giây. Chạm **Hoàn tác** để quay lại sửa. Đổi thời gian ở **Cài đặt › Hoàn tác gửi**: **Tắt**, 5, 10, 20 hoặc 30 giây.

### Gửi sau

1. Trong màn hình soạn, mở menu ⋯ và chọn **Gửi sau**.
2. Chọn một mốc như **Một giờ nữa**, **Tối nay**, **Sáng mai**, hoặc **Chọn ngày và giờ**.

Thư chờ trên iPhone này, không chờ trên máy chủ. Nếu tới giờ mà ứng dụng không chạy được, thư được gửi sớm nhất sau đó. Vì vậy, nếu thư phải đi đúng giờ, hãy mở ứng dụng vào lúc đó.

Xem thư đang chờ ở **Đã hẹn gửi**. Chạm để viết tiếp. Nhấn giữ để chọn **Gửi ngay**, **Đổi thời gian** hoặc **Huỷ hẹn gửi**.

### Mẫu thư

- **Tạo:** viết thư, mở menu ⋯, chọn **Lưu làm mẫu thư**. Mẫu giữ tiêu đề và nội dung, không giữ người nhận, tệp đính kèm, chữ ký và phần trích dẫn.
- **Dùng:** chạm biểu tượng trang giấy khi soạn, rồi chọn mẫu. Hoặc mở **Mẫu thư** trong ngăn kéo.
- **Cập nhật:** lưu lại với cùng tên.

Mọi tài khoản dùng chung mẫu thư. Mỗi thiết bị có bộ mẫu riêng.

### Chữ ký

Vào **Cài đặt**, mở tài khoản, chọn **Chữ ký mới**. Chữ ký có thể có định dạng, liên kết và ảnh. Một chữ ký được đặt làm mặc định cho tài khoản. Khi soạn, bạn có thể sửa chữ ký cho riêng thư đó.

### Ký số và mã hoá

**Ký số** cho người nhận biết thư đúng là của bạn và chưa bị sửa. **Mã hoá** để chỉ người nhận đọc được.

1. Mở tài khoản trong **Cài đặt**, chọn **Bảo mật**.
2. Tạo hoặc nhập khoá OpenPGP, hoặc nhập chứng chỉ S/MIME từ tệp `.p12`.
3. Chọn thư mới có **Ký số**, **Mã hoá** hay không.
4. Khi soạn, chạm con dấu cạnh dòng **Từ** để đổi cho thư đó.

Muốn mã hoá, ứng dụng cần khoá của người nhận. Nếu thiếu, chạm **Tìm khoá** để tìm trên tên miền của họ, hoặc **Tìm trên keys.openpgp.org**. Thư không bảo vệ được như bạn chọn sẽ ở lại màn hình soạn. Ứng dụng không tự gửi bản chưa mã hoá; chỉ bạn mới chọn được **Gửi không mã hoá**.

Hãy sao lưu khoá bí mật và nhớ cụm mật khẩu của bản sao lưu. Mất khoá thì thư đã mã hoá cho khoá đó không đọc lại được.

## Tạm ẩn và nhắc lại

1. Vuốt sang trái, hoặc chọn **Tạm ẩn…** trong menu ⋯.
2. Chọn một mốc có sẵn như **Ngày mai**, **Cuối tuần này**, **Tuần sau**, hoặc **Chọn ngày và giờ**.
3. Muốn chỉ được nhắc khi chưa có trả lời, bật **Chỉ khi không ai trả lời**.

Bạn cũng có thể gõ thời gian, ví dụ `7d` hoặc `fri 4pm`. Từ chỉ thời gian viết bằng tiếng Anh; ứng dụng hiện ngày đã hiểu trước khi bạn chọn. Tới giờ, thư trở lại đầu hộp thư đến. Xem thư đang chờ ở **Đã tạm ẩn**.

## Tìm, lọc và chặn

![Kết quả tìm kiếm, Người gác cổng trong hộp thư đến và Thùng rác](images/tim-va-loc.png)

### Tìm kiếm

Chạm **Tìm trong thư** và gõ. Kết quả có trên máy hiện trước, kết quả từ máy chủ hiện sau. Các ô dưới thanh tìm kiếm chọn một tài khoản hoặc **Tất cả tài khoản**. Bật **Thùng rác và Thư rác** để tìm cả trong đó.

| Gõ | Tìm |
| --- | --- |
| `from:mai` | Thư từ người có tên hoặc địa chỉ chứa “mai” |
| `cc:` hoặc `bcc:` kèm địa chỉ | Thư có người đó ở Cc hoặc Bcc |
| `has:attachment` | Thư có tệp đính kèm |
| `is:unread` | Thư chưa đọc |
| `newer_than:7d` | Thư trong 7 ngày qua |

Khi gõ tên, ứng dụng gợi ý tối đa ba người. Chạm một người để xem tất cả thư đã trao đổi với họ.

### Bộ lọc

1. Mở một thư, chọn **Lọc các thư như thế này**. Hoặc vào **Cài đặt › Bộ lọc › Bộ lọc mới**.
2. Điền điều kiện: **Từ**, **Đến**, **Tiêu đề**, **Có chứa từ**, **Không chứa**, **Có tệp đính kèm**.
3. Chọn việc cần làm: **Bỏ qua hộp thư đến**, **Đánh dấu đã đọc**, **Gắn sao**, gắn nhãn, chuyển thư mục hoặc **Chuyển vào thùng rác**.
4. Xem số thư hiện có khớp với điều kiện. Bật **Áp dụng cho thư hiện có** nếu muốn.
5. Chạm **Tạo bộ lọc**.

Bộ lọc nằm trên iPhone này và chạy khi ứng dụng kiểm tra thư. Thư đến lúc ứng dụng đóng được xử lý ở lần mở sau. Mỗi tài khoản có tối đa 200 bộ lọc.

### Người gác cổng

Bật cho từng tài khoản ở **Cài đặt › Quyền riêng tư và bảo mật**. Mặc định là tắt.

- Thư đầu tiên của người lạ chờ ở dòng **Người gác cổng** đầu hộp thư đến và không thông báo.
- **Chấp nhận**: thư của họ vào hộp thư đến từ nay về sau.
- **Chặn**: thư của họ không vào hộp thư đến nữa.

Cả hai đều có **Hoàn tác** trong vài giây. Cài đặt này riêng cho từng thiết bị.

### Chặn và bỏ chặn

Chặn bằng **Chặn người gửi** trong menu ⋯. Xem danh sách và bỏ chặn ở **Cài đặt › Người gửi bị chặn**.

### Dọn thùng rác

Mở **Thùng rác**, chạm **Dọn sạch thùng rác**. Thư bị xoá vĩnh viễn khỏi máy chủ và không khôi phục được. Với Gmail đăng nhập bằng Google, lần đầu xoá vĩnh viễn cần cấp thêm một quyền.

## Không gian, nhãn và thư mục

### Không gian

Không gian là một nhóm tài khoản, ví dụ Công việc và Cá nhân.

- **Tạo:** chạm **+** ở thanh dưới cùng của ngăn kéo, đặt tên, chọn biểu tượng, màu và tài khoản.
- **Chuyển:** chạm biểu tượng của Không gian, hoặc vuốt ngang trong ngăn kéo.
- **Sửa:** nhấn giữ biểu tượng để đổi tên, tắt thông báo, chọn **Không tính vào số trên biểu tượng**, hoặc xoá.

Xoá một Không gian không xoá tài khoản hay thư.

### Nhãn và thư mục

Nhấn giữ một nhãn hoặc thư mục trong ngăn kéo để sửa, chuyển hoặc tạo mục con. Viết `Mẹ/Con` để tạo mục nằm trong mục khác.

Lưu ý khi xoá thư mục: với tài khoản trên máy chủ riêng và tài khoản Microsoft, **thư trong thư mục bị xoá theo**. Ứng dụng cảnh báo trước, và nút ghi **Xóa thư mục và thư**. Nhãn của Gmail khi xoá vẫn giữ thư.

## Cài đặt

![Màn hình Cài đặt, Giao diện và Bảo mật](images/cai-dat.png)

### Màn hình chính

| Mục | Lựa chọn | Mặc định |
| --- | --- | --- |
| **Kiểm tra thư** | 10 giây, 30 giây, 1 phút, 5 phút | 30 giây |
| **Gửi thư mới từ** | Tài khoản dùng khi viết thư mới | |
| **Hoàn tác gửi** | **Tắt**, 5, 10, 20, 30 giây | 5 giây |
| **Trích dẫn khi trả lời** | Bật, tắt | Bật |
| **Đánh dấu xong sau khi trả lời hoặc chuyển tiếp** | Bật, tắt | Tắt |

Tần suất kiểm tra chỉ áp dụng khi ứng dụng đang mở.

### Giao diện

| Mục | Lựa chọn |
| --- | --- |
| Chủ đề | **Theo hệ thống**, **Sáng**, **Tối** |
| Màu sắc | HiTechCloud Mail, Mono, One, Nord, JetBrains, Meridian |
| **Cỡ chữ của thư** | **Nhỏ**, **Mặc định**, **Lớn**, **Rất lớn** |
| **Kiểu hộp thư đến** | **Mặc định**, **Có gắn sao trước** |
| **Gộp thư thành cuộc trò chuyện** | Bật theo mặc định |
| **Hiện định dạng gốc** | Bật theo mặc định; tắt để đọc ở chế độ đọc |
| **Hiện tệp đính kèm** | **Phía dưới thư**, **Phía trên thư** |
| **Đánh dấu đã đọc** | Khi mở thư, **Sau 2 giây**, **Thủ công** |
| **Ảnh hồ sơ** | Chọn nguồn ảnh của người gửi |

Trong **Ảnh hồ sơ**, một số nguồn gửi thông tin ra ngoài. Gravatar nhận mã băm của địa chỉ và địa chỉ IP của bạn. Trang web của người gửi, hoặc Google, thấy địa chỉ IP của bạn. Mỗi nguồn có dòng giải thích ngay bên dưới.

### Thông báo

Ở **Cài đặt › Thông báo**, bạn chọn có báo thư mới không, âm thanh, thông báo cho **Hộp thư đến** hay **Tất cả thư mục**, số trên biểu tượng ứng dụng, và các nút **Xong**, **Đánh dấu đã đọc**, **Xoá** trên thông báo. Muốn tắt riêng một tài khoản, mở tài khoản đó và bật **Tắt thông báo**.

### Trang của một tài khoản

| Mục | Dùng để |
| --- | --- |
| Tên, màu | Phân biệt tài khoản trong ứng dụng; không gửi ra ngoài |
| Chữ ký, **Địa chỉ** | Chữ ký và các địa chỉ gửi khác của tài khoản |
| **Danh mục hộp thư đến** | Chia nhóm hộp thư đến |
| **Luôn gửi Bcc** | Tự thêm địa chỉ Bcc vào mọi thư gửi đi |
| **Bảo mật** | Khoá, chứng chỉ, ký số, mã hoá |
| **Thư mục hệ thống** | Chọn thư mục dùng làm lưu trữ, thùng rác, thư rác, đã gửi, thư nháp |
| **Hộp thư dùng chung** | Thêm hộp thư dùng chung của Microsoft 365 |
| **Xoá thư đã lưu của tài khoản này** | Giải phóng dung lượng; thư vẫn ở trên máy chủ |
| **Tắt tài khoản này** | Tạm ngừng kiểm tra mà không đăng xuất |
| Gỡ tài khoản | Đăng xuất và xoá thư của tài khoản khỏi iPhone này |

### Quyền riêng tư và bảo mật

Tại đây có nút xoá thư lưu trên iPhone này, công tắc **Người gác cổng**, **Danh bạ Apple** và **Số liệu sử dụng ẩn danh**. Danh bạ chỉ được đọc trên máy khi bạn bật. Bản phát hành của HiTechCloud không gửi số liệu sử dụng, dù công tắc bật hay tắt.

### Sao lưu cài đặt

- **Xuất…** lưu cài đặt, danh sách tài khoản, chữ ký, địa chỉ và màu nhãn vào một tệp. Tệp không có mật khẩu, phiên đăng nhập và thư.
- **Nhập…** cho xem những gì sẽ đổi trước khi áp dụng. Tài khoản chưa có trên máy được thêm ở trạng thái chưa đăng nhập.

Tệp không mã hoá, nên hãy cất ở nơi chỉ bạn mở được. **Người gác cổng** và **Danh bạ Apple** không nằm trong bản sao lưu.

### Đổi ngôn ngữ

Mở Cài đặt của iOS, chọn HiTechCloud Mail, rồi chọn Ngôn ngữ.

## Trên iPad

Khi cửa sổ đủ rộng, iPad hiện thanh bên, danh sách thư và cuộc trò chuyện cạnh nhau. Cửa sổ hẹp dùng bố cục như iPhone. iPad dùng được cả chiều dọc và chiều ngang.

Với bàn phím rời:

| Phím | Việc | Phím | Việc |
| --- | --- | --- | --- |
| R | Trả lời | S | Gắn sao |
| A | Trả lời tất cả | U | Đã đọc, chưa đọc |
| F | Chuyển tiếp | Z | Hoàn tác |
| ⇧F | Chuyển tiếp dạng tệp | J, K | Thư sau, thư trước |
| E | Xong | ⌘N | Thư mới |
| H | Tạm ẩn | ⌘F | Tìm kiếm |
| ⌫ | Thùng rác | ⌘R | Kiểm tra thư |
| ! | Báo cáo thư rác | ⌘↩ | Gửi |

## Xử lý sự cố

| Hiện tượng | Nguyên nhân thường gặp | Cách xử lý |
| --- | --- | --- |
| Không cài được tệp IPA | Tệp chưa ký, hoặc hồ sơ cấp phép không có thiết bị này | Ký lại bằng chứng chỉ và hồ sơ có thiết bị của bạn |
| Công cụ ký báo lỗi ở phần mở rộng | Chứng chỉ chỉ dùng cho một App ID | Dùng tệp `unsigned-no-extensions` |
| Thêm tài khoản xong lại mất | Bản tự ký cũ hơn .7 không dùng được Chuỗi khoá | Cập nhật lên bản .8 rồi ký lại |
| Đăng nhập Gmail hoặc Outlook qua HiTechCloud ID bị từ chối | Tính năng chưa bật trên máy chủ, hoặc bạn chưa cấp đủ quyền | Đọc thông báo trong ứng dụng; với Gmail, dùng mật khẩu ứng dụng |
| Máy chủ không nhận mật khẩu | Nhà cung cấp yêu cầu mật khẩu ứng dụng | Tạo mật khẩu ứng dụng và nhập lại |
| Không tìm được máy chủ | Tên miền không công bố thông tin máy chủ thư | Chọn **Tự nhập máy chủ** |
| Thư mới tới chậm khi ứng dụng đóng | Chưa có thông báo đẩy, iOS tự chọn lúc kiểm tra | Mở ứng dụng để kiểm tra ngay; bật Làm mới ứng dụng trong nền ở Cài đặt của iOS |
| Không có thông báo | Thông báo tắt trong iOS, ở tài khoản hoặc ở Không gian | Kiểm tra cả ba nơi |
| Thư hẹn gửi đi trễ | iPhone chưa cho ứng dụng chạy đúng lúc | Mở ứng dụng; thư đến hạn được gửi ngay |
| Bộ lọc chưa chạy | Ứng dụng chưa kiểm tra thư từ lúc thư đến | Mở ứng dụng hoặc kéo danh sách xuống |
| Không thấy hình trong thư | Đã tắt tải hình, hoặc thư ở Thư rác, Thùng rác | Chạm **Tải hình ảnh** nếu bạn tin người gửi |
| Không gửi được thư mã hoá | Thiếu khoá của người nhận | Chạm **Tìm khoá**, hoặc nhờ họ gửi khoá công khai |
| Tài khoản cần đăng nhập lại | Mật khẩu đổi hoặc phiên hết hạn | Mở trang tài khoản, chọn **Đăng nhập lại** |
| Không mở được hộp thư dùng chung | Thiếu quyền Full Access hoặc chưa bật IMAP | Nhờ quản trị viên Microsoft 365 kiểm tra; quyền mới có thể mất tới một giờ |
| Ứng dụng chiếm nhiều dung lượng | Thư đã lưu trên máy | Chọn **Xoá thư đã lưu của tài khoản này** |

Khi cần hỗ trợ, hãy gửi cho [HiTechCloud Support](https://support.hitechcloud.vn): bản ứng dụng (xem ở **Giới thiệu** trong Cài đặt), bản iOS, loại tài khoản và nội dung thông báo lỗi. Đừng gửi mật khẩu hoặc khoá bí mật.

## Hỏi đáp

**Ứng dụng có miễn phí không?**
Mã nguồn mở theo GPL-3.0-or-later, tệp phát hành tải tự do trên GitHub. Chứng chỉ ký của Apple do bạn tự lo.

**HiTechCloud có đọc được thư của tôi không?**
Thư đi thẳng giữa máy của bạn và nhà cung cấp email. Khi dùng HiTechCloud ID, máy chủ giữ phiên đăng nhập và cấp quyền ngắn hạn cho ứng dụng. Nội dung thư không đi qua đó.

**Đọc thư khi mất mạng được không?**
Được với những gì đã lưu trên máy: tối đa 300 cuộc trò chuyện mới nhất của mỗi hộp thư đã mở, trong đó tối đa 100 cuộc giữ cả nội dung. Nội dung chỉ có khi thư đã được tải về lúc còn mạng. Phần còn lại cần mạng. Thư bạn gửi khi mất mạng sẽ chờ và đi khi có mạng.

**Tắt gộp cuộc trò chuyện thì có gì khác?**
Mỗi thư là một dòng riêng. Danh sách kiểu này không lưu trên máy, nên cần mạng để mở. **Tạm ẩn** vẫn áp dụng cho cả cuộc trò chuyện.

**Cài đặt có đồng bộ giữa các máy không?**
Không. Bạn chuyển cài đặt bằng **Xuất…** và **Nhập…**. Thư, nhãn và trạng thái đã đọc nằm trên máy chủ email.

**Gỡ tài khoản có mất thư không?**
Không mất trên máy chủ. Ứng dụng chỉ đăng xuất và xoá bản lưu trên iPhone này.

**Có dùng được POP3 hoặc Exchange cũ không?**
Chưa. Ứng dụng không hỗ trợ POP3, EWS và ActiveSync.

**Đây có phải ứng dụng gốc của HiTechCloud không?**
<!-- hitechcloud:keep -->
Không. Đây là bản chỉnh sửa của dự án mã nguồn mở [Nimbra](https://github.com/nimbra-mail/ios), theo GPL-3.0-or-later. Nhóm Nimbra không phát hành và không bảo trợ bản này. Khi cần hỗ trợ, hãy liên hệ HiTechCloud.
<!-- /hitechcloud:keep -->
