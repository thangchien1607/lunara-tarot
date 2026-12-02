import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

import '../../../shared/lunara/lunara_glass.dart';
import '../../../shared/lunara/lunara_typography.dart';

@RoutePage()
class PalmAnalyzingScreen extends StatelessWidget {
  const PalmAnalyzingScreen({
    super.key,
    this.handSide = 'Tay trái',
    this.imagePath,
  });

  final String handSide;
  final String? imagePath;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: CosmicBackground(
      child: SafeArea(
        child: Column(
          children: [
            const LunaraAppBar(title: 'Xem chỉ tay'),
            Expanded(
              child: Center(
                child: Text(
                  imagePath?.trim().isNotEmpty == true
                      ? 'Dịch vụ phân tích chưa mở. Ảnh của bạn chưa được gửi.'
                      : 'Chưa có ảnh bàn tay.',
                  textAlign: TextAlign.center,
                  style: LunaraTypography.body(),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
