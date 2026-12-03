# Lunara

Ứng dụng Flutter cho iOS và Android. Màn hình và nghiệp vụ trên thiết bị viết bằng Dart. Bản HTML trong [tài liệu thiết kế](docs/Lunara%20-%20Liquid%20Glass%20UI%20%28Full%2001-28%29.html) dùng để đối chiếu UI.

## Chạy app

```sh
flutter pub get
flutter pub run build_runner build --delete-conflicting-outputs
flutter run
```

Onboarding, hồ sơ, thư viện Tarot, lịch sử và dữ liệu tử vi có sẵn hoạt động ngoại tuyến. App đọc ngày theo múi giờ người dùng chọn. Tử vi dự phòng hiển thị ngày gốc của bài.

## Chạy API Python

```sh
python -m backend.lunara_api
flutter run --dart-define=LUNARA_API_URL=http://10.0.2.2:8000
```

Địa chỉ trên dùng cho Android Emulator. App gọi `GET /v1/horoscopes/daily` bằng Dart. Máy chủ Python có thể gọi nguồn HTTPS tương thích qua `LUNARA_HOROSCOPE_UPSTREAM` khi dữ liệu hôm nay chưa có trong danh mục.

## Thử xem chỉ tay và trò chuyện AI

Các bài kiểm thử dùng phản hồi mô hình giả lập và chạy được khi chưa cài Ollama. Để thử suy luận thật sau này, chạy Ollama trên cùng máy với API Python, nạp một mô hình có khả năng đọc ảnh và đặt tên mô hình trước khi khởi động API. Ví dụ trên PowerShell khi đã có `gemma3:4b`:

```powershell
$env:LUNARA_OLLAMA_MODEL = 'gemma3:4b'
python -m backend.lunara_api
```

Bản debug tự kết nối API tại cổng 8000 qua `10.0.2.2` trên Android Emulator và `127.0.0.1` trên iOS Simulator. Có thể đặt URL khác bằng `LUNARA_API_URL`. Máy chủ thử nghiệm có bật AI chỉ lắng nghe trên `127.0.0.1`, gọi Ollama tại cổng 11434 và xử lý tối đa hai lượt AI cùng lúc. Việc phát hành qua Internet cần thêm xác thực người dùng, hạn mức theo tài khoản và HTTPS.

Trong tab **Chỉ tay**, chọn bàn tay, chụp hoặc chọn ảnh, xem lại rồi bấm **Gửi ảnh để AI đọc**. `POST /v1/palm/readings` nhận ảnh PNG thu nhỏ và bên tay. Kết quả gồm quan sát và diễn giải cho các đường thấy được. API trả 422 khi cần chụp lại, 429 khi đang bận và 503 khi chưa cấu hình hoặc không thể gọi mô hình. Trong **Chat AI**, người dùng gửi câu hỏi và tối đa bốn lượt hỏi đáp trước đó. Ảnh và nội dung hội thoại chỉ được xử lý trong bộ nhớ của API.

## Kiểm chứng

```sh
flutter analyze
flutter test
flutter build apk --debug
python -m unittest backend.test_lunara_api
python tool/publish_horoscopes.py --check-only
dart tool/benchmark.dart
```

Để xác minh lịch biên tập, dùng `python tool/publish_horoscopes.py --check-only --start-date 2026-12-01 --days 18 --require-review`. `--generate-drafts <file>` tạo bản nháp ở tệp riêng. `--editorial-input <file>` nhập danh sách JSON bài tử vi tiếng Việt và cần `reviewId` cho bài xuất bản.

Xem [báo cáo triển khai](docs/lunara-implementation.md) và [kiểm chứng bất biến](docs/invariants.md).
