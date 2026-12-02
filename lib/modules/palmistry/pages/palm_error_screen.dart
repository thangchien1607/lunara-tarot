import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

import '../../../core/app/app_router.dart';
import '../../../shared/lunara/lunara_colors.dart';
import '../../../shared/lunara/lunara_glass.dart';
import '../../../shared/lunara/lunara_typography.dart';

/// 17 · Chỉ tay · Lỗi ảnh · Lunara
@RoutePage()
class PalmErrorScreen extends StatelessWidget {
  final String handSide;
  const PalmErrorScreen({super.key, this.handSide = 'Tay trái'});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: LunaraColors.bgVoid,
      body: CosmicBackground(
        mood: CosmicMood.palmistryWarm,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 24),
            child: Column(
              children: [
                const LunaraAppBar(
                  title: 'Lunara AI · Chỉ tay',
                  subtitle: 'Cần điều chỉnh ánh sáng',
                ),
                const Spacer(),
                Container(
                  width: 94,
                  height: 94,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: LunaraColors.accentGold.withValues(alpha: 0.14),
                    border: Border.all(
                      color: LunaraColors.accentGold.withValues(alpha: 0.45),
                    ),
                  ),
                  child: const Icon(
                    Icons.wb_twilight_rounded,
                    size: 46,
                    color: LunaraColors.accentGold,
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'Ánh sáng hơi tối một chút',
                  textAlign: TextAlign.center,
                  style: LunaraTypography.displayMedium(fontSize: 28),
                ),
                const SizedBox(height: 8),
                Text(
                  'Lunara chưa nhìn rõ các đường mảnh trên lòng bàn tay bạn. Mình thử chụp lại ở nơi sáng hơn một chút nhé.',
                  textAlign: TextAlign.center,
                  style: LunaraTypography.body(fontSize: 14),
                ),
                const SizedBox(height: 22),
                LiquidGlassCard(
                  borderRadius: 24,
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    children: [
                      _tipRow('☀️', 'Di chuyển gần nguồn sáng tự nhiên hoặc bật đèn flash'),
                      const Divider(height: 20),
                      _tipRow('✋', 'Mở thẳng lòng bàn tay, cách camera khoảng 15–20 cm'),
                      const Divider(height: 20),
                      _tipRow('✨', 'Giữ tay yên nhẹ nhàng trong 2 giây'),
                    ],
                  ),
                ),
                const Spacer(),
                LiquidGlassPillButton(
                  label: 'Chụp lại ngay',
                  leadingIcon: Icons.camera_alt_rounded,
                  onPressed: () => context.router.replace(
                    PalmCameraRoute(handSide: handSide),
                  ),
                ),
                const SizedBox(height: 10),
                LiquidGlassPillButton(
                  label: 'Chọn ảnh khác từ thư viện',
                  primary: false,
                  leadingIcon: Icons.photo_library_outlined,
                  onPressed: () => context.router.replace(
                    PalmCameraRoute(handSide: handSide),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Hình ảnh được bảo mật & xử lý an toàn trên thiết bị',
                  style: LunaraTypography.caption(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _tipRow(String emoji, String text) {
    return Row(
      children: [
        Text(emoji, style: const TextStyle(fontSize: 20)),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: LunaraTypography.label(fontSize: 13.5),
          ),
        ),
      ],
    );
  }
}
