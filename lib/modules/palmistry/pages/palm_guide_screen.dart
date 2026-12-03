import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

import '../../../core/app/app_router.dart';
import '../../../shared/lunara/lunara_colors.dart';
import '../../../shared/lunara/lunara_glass.dart';
import '../../../shared/lunara/lunara_typography.dart';

/// 13 · Chỉ tay · Hướng dẫn · Lunara
@RoutePage()
class PalmGuideScreen extends StatelessWidget {
  final String handSide;
  const PalmGuideScreen({super.key, this.handSide = 'Tay trái'});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: LunaraColors.bgVoid,
      body: CosmicBackground(
        mood: CosmicMood.palmistryWarm,
        child: SafeArea(
          child: Column(
            children: [
              LunaraAppBar(
                title: 'Hướng dẫn chụp',
                subtitle: handSide,
                trailing: LunaraBadge(text: handSide),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Chụp rõ lòng bàn tay từ cổ tay đến đầu ngón. Bạn sẽ được xem lại ảnh trước khi gửi.',
                        style: LunaraTypography.body(fontSize: 14),
                      ),
                      const SizedBox(height: 16),

                      // Do vs Don't cards
                      Row(
                        children: [
                          Expanded(
                            child: LiquidGlassCard(
                              borderRadius: 20,
                              padding: const EdgeInsets.all(14),
                              borderColor:
                                  LunaraColors.accentMint.withValues(alpha: 0.45),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Row(
                                    children: [
                                      Icon(
                                        Icons.check_circle_rounded,
                                        color: LunaraColors.accentMint,
                                        size: 18,
                                      ),
                                      SizedBox(width: 6),
                                      Text(
                                        'Nên chụp',
                                        style: TextStyle(
                                          color: LunaraColors.accentMint,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    'Bàn tay mở thẳng, rõ nét, đủ ánh sáng',
                                    style: LunaraTypography.caption(
                                      fontSize: 12.5,
                                      color: LunaraColors.textPrimary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: LiquidGlassCard(
                              borderRadius: 20,
                              padding: const EdgeInsets.all(14),
                              borderColor:
                                  LunaraColors.accentRose.withValues(alpha: 0.45),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Row(
                                    children: [
                                      Icon(
                                        Icons.error_rounded,
                                        color: LunaraColors.accentRose,
                                        size: 18,
                                      ),
                                      SizedBox(width: 6),
                                      Text(
                                        'Tránh',
                                        style: TextStyle(
                                          color: LunaraColors.accentRose,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    'Bị nghiêng, bóng đổ hoặc quá tối',
                                    style: LunaraTypography.caption(
                                      fontSize: 12.5,
                                      color: LunaraColors.textPrimary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),

                      // 3 Simple Steps
                      LiquidGlassCard(
                        borderRadius: 24,
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  '3 Bước Đơn Giản',
                                  style: LunaraTypography.title(fontSize: 16),
                                ),
                                const LunaraBadge(
                                  text: 'Mất ~5 giây',
                                  color: LunaraColors.accentCyan,
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            _stepRow(
                              '1',
                              'Mở rộng lòng bàn tay',
                              'Giữ bàn tay thẳng đứng, các ngón hơi khép nhẹ tự nhiên đối diện trực tiếp camera.',
                            ),
                            const SizedBox(height: 12),
                            _stepRow(
                              '2',
                              'Ánh sáng đều và rõ',
                              'Chụp nơi có ánh sáng tự nhiên hoặc đèn bàn, tránh bóng đổ che khuất vân tay.',
                            ),
                            const SizedBox(height: 12),
                            _stepRow(
                              '3',
                              'Giữ yên trong 2 giây',
                              'Chạm lấy nét vào giữa lòng bàn tay rồi bấm chụp.',
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),

                      LiquidGlassCard(
                        borderRadius: 18,
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.lock_rounded,
                              color: LunaraColors.accentMint,
                              size: 18,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'Chỉ gửi ảnh bàn tay của bạn. Tránh để khuôn mặt hoặc thông tin cá nhân lọt vào khung hình.',
                                style: LunaraTypography.caption(
                                  color: LunaraColors.textSecondary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),

                      LiquidGlassPillButton(
                        label: 'Chụp hoặc chọn ảnh',
                        leadingIcon: Icons.camera_alt_rounded,
                        onPressed: () => context.router.push(
                          PalmCameraRoute(handSide: handSide),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _stepRow(String num, String title, String desc) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: LunaraColors.accentGold.withValues(alpha: 0.2),
            border: Border.all(
              color: LunaraColors.accentGold.withValues(alpha: 0.6),
            ),
          ),
          child: Center(
            child: Text(
              num,
              style: LunaraTypography.label(
                color: LunaraColors.accentGold,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: LunaraTypography.label(fontWeight: FontWeight.w600)),
              const SizedBox(height: 2),
              Text(desc, style: LunaraTypography.caption(fontSize: 12.5)),
            ],
          ),
        ),
      ],
    );
  }
}
