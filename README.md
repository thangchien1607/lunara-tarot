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

Địa chỉ trên dùng cho Android Emulator. Cấu hình URL HTTPS cho bản trên thiết bị và bản phát hành. App gọi `GET /v1/horoscopes/daily` bằng Dart. Máy chủ Python có thể gọi nguồn HTTPS tương thích qua `LUNARA_HOROSCOPE_UPSTREAM` khi dữ liệu hôm nay chưa có trong danh mục. Trò chuyện và xem chỉ tay vẫn chờ điều kiện phát hành gồm xác thực, hạn mức, dữ liệu thử nghiệm và kiểm tra nhà cung cấp.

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
