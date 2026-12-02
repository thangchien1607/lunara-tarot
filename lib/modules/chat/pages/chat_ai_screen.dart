import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

import '../../../shared/lunara/lunara_colors.dart';
import '../../../shared/lunara/lunara_glass.dart';
import '../../../shared/lunara/lunara_typography.dart';

@RoutePage()
class ChatAiScreen extends StatelessWidget {
  const ChatAiScreen({super.key, this.initialTopic});

  final String? initialTopic;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: LunaraColors.bgVoid,
    body: CosmicBackground(
      child: SafeArea(
        child: Column(
          children: [
            const LunaraAppBar(title: 'Trò chuyện', subtitle: 'Lunara AI'),
            Expanded(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: LiquidGlassCard(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Trò chuyện đang tạm đóng',
                          style: LunaraTypography.title(),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Bạn có thể xem lại các trải bài đã lưu trong hồ sơ.',
                          textAlign: TextAlign.center,
                          style: LunaraTypography.body(),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
