import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

import '../../../shared/lunara/lunara_glass.dart';
import '../../../shared/lunara/lunara_typography.dart';

@RoutePage()
class PalmPrivacyScreen extends StatelessWidget {
  const PalmPrivacyScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    body: CosmicBackground(
      child: SafeArea(
        child: Column(
          children: [
            const LunaraAppBar(
              title: 'Quyền riêng tư',
              subtitle: 'Ảnh bàn tay',
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  for (final (title, detail) in const [
                    (
                      'Trước khi gửi',
                      'Bạn chọn ảnh và xem lại trước khi đồng ý gửi. Lunara tạo bản sao thu nhỏ từ điểm ảnh để bỏ thông tin vị trí và các thông tin đính kèm.',
                    ),
                    (
                      'Khi AI đọc ảnh',
                      'Máy chủ Lunara chuyển ảnh cho mô hình Ollama chạy trên cùng máy chủ. API xử lý trong bộ nhớ và không ghi ảnh hay nội dung yêu cầu vào nhật ký.',
                    ),
                    (
                      'Sau khi xem',
                      'Ứng dụng chỉ hiển thị kết quả trong phiên này. Ảnh gốc trong thư viện vẫn do bạn quản lý. Máy ảnh và hệ điều hành có thể giữ bản chụp hoặc bản tạm.',
                    ),
                  ])
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: LiquidGlassCard(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(title, style: LunaraTypography.title()),
                            const SizedBox(height: 6),
                            Text(detail),
                          ],
                        ),
                      ),
                    ),
                  LiquidGlassPillButton(
                    label: 'Tôi hiểu',
                    onPressed: () => context.router.maybePop(),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
