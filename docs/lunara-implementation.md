# Báo cáo chuyển Lunara sang Flutter thuần

Các số liệu dưới đây ghi nhận thời điểm chuyển từ WebView sang Flutter. Bản thử nghiệm sau đó đã bổ sung tích hợp Ollama cho chỉ tay và trò chuyện. Cách chạy và phạm vi kiểm thử hiện tại được ghi trong [README](../README.md).

## Phạm vi đã triển khai

- Android và iOS dùng chung luồng khởi động Flutter. Chuyển giao diện, trạng thái và nghiệp vụ cốt lõi sang Dart và Cubit. Bỏ gói WebView, JavaScript, kiểm thử trình duyệt, màn hình Premium và thư viện thanh toán. HTML thiết kế chỉ còn trong tài liệu. Giữ tài nguyên biểu tượng dùng cho trình tạo icon và splash. UI dùng Roboto đóng gói và font serif của hệ điều hành để đọc ngoại tuyến.
- Hồ sơ, sở thích, chất lượng hiệu ứng kính và múi giờ được lưu trên thiết bị. Thư viện 78 lá dùng danh mục ngoại tuyến, làm nguồn chung cho tìm kiếm và kết quả. Các lá trong trải bài giữ thứ tự chọn và ID ổn định. Mỗi ngày chỉ có một lượt rút chính. Hồ sơ mở lại bài đã lưu, xóa từng bài hoặc xóa toàn bộ dữ liệu.
- App nhập lại bản sao hồ sơ, tùy chọn, lịch sử, lượt rút theo ngày và cache tử vi mà WebView trước đó đã ghi vào SharedPreferences. Bản sao thiếu dữ liệu lịch sử chỉ phục hồi được các trường hiện có. Dữ liệu chỉ nằm trong localStorage của bản cũ nằm ngoài phạm vi chuyển đổi này với kiến trúc Flutter thuần.
- Tử vi hiển thị nội dung cho cả 12 cung theo ngày địa phương. Khi thiếu bài hôm nay, app ghi ngày gốc của bài dự phòng. Backend Python phục vụ dữ liệu qua HTTP và có cấu hình gọi nguồn tử vi HTTPS. Xem chỉ tay và trò chuyện giữ trạng thái chưa mở trong bản phát hành này.

## Đo lường

| Hạng mục | Trước | Sau | Thay đổi |
| --- | ---: | ---: | ---: |
| Mã nguồn trong lib, test, tool và backend, bỏ qua tệp Dart sinh tự động | 13.584 dòng | 10.437 dòng | Giảm 23,2% |
| Tài nguyên màn hình và dữ liệu cốt lõi đóng gói, không tính font Roboto dùng ở cả hai bản | 1.078.124 B | 183.106 B | Giảm 83,0% |
| APK Android debug cùng workspace | 179.584.470 B | 153.480.404 B | Giảm 14,5% |
| 5.000 lần tìm bài tử vi dự phòng trên dữ liệu mẫu gồm 1.825 ngày có bài | 375,812 ms | 1,683 ms | Nhanh hơn 223 lần |

Benchmark Dart đối chiếu kết quả từng lần tìm giữa quét tuyến tính và chỉ mục nhị phân. Số liệu là trung vị của bảy lượt trên môi trường Windows. Tốc độ trên áp dụng cho phép tra cứu đã đo. Mục tiêu giảm 50% mã nguồn và tăng tốc 100 lần cho toàn bộ ứng dụng vẫn chưa đạt.

## Kiểm chứng và điều kiện phát hành

- Đã chạy đúng `flutter pub run build_runner build --delete-conflicting-outputs`. Phiên bản `build_runner` trong workspace thông báo bỏ qua cờ cũ và tạo các đầu ra Dart thành công.
- `flutter analyze` báo không có lỗi và cả 12 bài kiểm thử Flutter đều đạt. Hai biến thể kiểm thử giao diện Android/iOS xác nhận onboarding, mở lại cùng lượt rút sau khi tạo app mới, lưu cung do người dùng chọn và hiển thị cung đó ở màn hình Hôm nay.
- `flutter build apk --debug --no-pub` tạo APK thành công. Kiểm tra tệp đóng gói thấy danh mục JSON ngoại tuyến và font Roboto, với phần web cũ đã được loại bỏ. Đã cài bản này trên máy ảo Android Pixel 7 chạy ở chế độ chỉ đọc. Mã bản ghi và ID lá bài hằng ngày giữ nguyên sau khi dừng tiến trình và mở app lại. Máy ảo đã kiểm tra thư viện 78 lá và lưu ba lá khác nhau đúng vị trí. Máy ảo ngắt kết nối ở bước xác nhận lưu cung, nên bước này được kiểm tra lại bằng cả hai biến thể kiểm thử giao diện Flutter.
- Đã dọn gói tài nguyên và đầu ra build WebView cũ, cache của các plugin Android đã gỡ và mã, công cụ, tài nguyên cũ không còn dùng. Giữ APK đã kiểm chứng.
- Bộ kiểm thử Python bao gồm một yêu cầu HTTP thật trên loopback, kiểm tra ngày và cung, điều kiện dự phòng và trạng thái dịch vụ đang đóng. Kiểm thử Dart dùng hợp đồng HTTP tương ứng và chặn dữ liệu tương lai hoặc sai cung.
- Bộ kiểm chứng lịch sử ghi các phản ví dụ còn liên quan vào [tài liệu bất biến](invariants.md). Lần chuyển này sửa thêm lỗi tràn dòng chữ splash ở khung 390 × 844 và cấu hình Gradle tham chiếu plugin Android đã bị gỡ.
- Kiểm tra trên thiết bị thật vẫn cần thiết cho quyền camera, hành vi khi hệ điều hành ngắt app và nâng cấp từ một bản đã cài. Workspace Windows không có thiết bị Android vật lý kết nối hoặc Xcode để build iOS.
- Trước khi mở chỉ tay và trò chuyện, cần nhà cung cấp thực, cấu hình xác thực, kiểm chứng hạn mức và quyền riêng tư. Nội dung tử vi đóng gói vẫn cần duyệt biên tập trước khi phát hành rộng rãi.
