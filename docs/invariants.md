# Kiểm chứng bất biến Lunara

## Quy tắc hiện hành

| Bất biến | Lập luận và kiểm thử |
| --- | --- |
| Ngày sinh hợp lệ trong khoảng 1900–2100 | Dart đối chiếu ngày với độ dài tháng Gregorian. Bài kiểm thử duyệt 74.772 bộ năm, tháng và ngày. |
| Mỗi ngày hợp lệ ứng với đúng một cung | Mỗi tháng có một mốc chuyển ngày. Hai nhánh phủ hết các ngày của tháng, giao nhau rỗng. Tháng 12 cuộn về cung đầu năm. Bài kiểm thử duyệt toàn bộ 366 ngày của năm nhuận và kiểm tra đổi ngày ở Việt Nam và Los Angeles. |
| Kết quả Tarot chứa các lá khác nhau theo đúng thứ tự chọn | Bộ bài được xáo từ hoán vị của 78 chỉ số. Tập vị trí giữ thứ tự thêm và chặn vị trí trùng, ngoài biên hoặc sau khi đủ lá. Bài kiểm thử đối chiếu 500 bộ bài có seed và thứ tự chọn. |
| Một ý định chỉ ghi một kết quả, lượt rút hằng ngày dùng lại kết quả đã lưu | Một phiên có một ID, và Cubit tra ID cũ trước khi ghi. Tra cứu ngày dùng bảng theo ngày đã lưu. Xóa lượt hằng ngày ghi lại ngày đã xóa và chặn rút lại trong ngày đó. Điều kiện là một tiến trình dùng một Cubit và thao tác lưu đã hoàn tất. |
| Callback cũ của lượt rút mất hiệu lực sau khi xào lại | Callback giữ tham chiếu phiên và đối chiếu với phiên đang hoạt động. Flutter hủy timer khi xào lại hoặc rời màn hình. |
| Chuyển dữ liệu chỉ áp dụng một lần | Bộ nhập kiểm tra ID lá, gộp bản ghi theo ID và ngày, xử lý ID cũ bị trùng và giữ ngày đã xóa. Bản ghi đã chuyển được xác nhận trong lần lưu Dart trước khi xóa bản sao cũ. Bài kiểm thử nạp lại bộ nhớ rồi kiểm tra các bản ghi và tình trạng xóa. |
| Bài dự phòng đúng cung, ngôn ngữ và ngày | Mỗi cung có danh sách bài xuất bản sắp theo ngày. Tìm kiếm nhị phân lấy phần tử cuối cùng có ngày nhỏ hơn hoặc bằng ngày yêu cầu. API Python và kiểm thử Dart so sánh với phép quét tuyến tính. Bài nháp, bài tương lai và bản trả sai cung hoặc sai ngôn ngữ bị loại. |
| So sánh hợp cung đối xứng | Tóm tắt dựa trên phép so sánh hai nguyên tố. Đổi thứ tự giữ nguyên quan hệ bằng nhau. Bài kiểm thử duyệt mọi cặp nguyên tố. |
| Chỉ gửi ảnh sau xác nhận, kết quả phụ thuộc phản hồi mô hình | Kiểm thử Flutter kiểm tra số yêu cầu trước khi gửi, gửi lại sau lỗi và hiển thị đúng kết quả. Kiểm thử API dùng HTTP loopback và phản hồi Ollama giả lập cho ảnh đọc được, ảnh cần chụp lại và lỗi mô hình. Chất lượng suy luận thật cần được đánh giá với mô hình đã cài. |

## Phản ví dụ lịch sử

Bản khởi điểm từng chấp nhận 31/02, làm rỗng sở thích qua tham chiếu list, mất onboarding sau khi khởi động lại, mở kết quả sau khi xào lại, trả cùng lá cho các vị trí khác nhau và cho phép xem kết quả chỉ tay khi chưa có ảnh. Bản WebView sau đó còn có lỗi ID trùng khi vượt giới hạn lịch sử, tra ngày UTC không trùng ngày ở Việt Nam và chỉ có sáu cung trên thanh chọn. Các quy tắc trên và các bài kiểm thử luồng Flutter bảo vệ phần chức năng còn áp dụng. Phạm vi này chứng minh các tính chất hữu hạn đã liệt kê. Các lỗi sau khi hệ điều hành tắt đột ngột giữa lúc ghi dữ liệu và hành vi nhà cung cấp bên ngoài cần kiểm chứng riêng.
