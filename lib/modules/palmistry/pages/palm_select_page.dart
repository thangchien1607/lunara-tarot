import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

import '../../../core/app/app_router.dart';
import '../../../shared/lunara/lunara_colors.dart';
import '../../../shared/lunara/lunara_glass.dart';
import '../../../shared/lunara/lunara_typography.dart';

/// 12 · Chỉ tay · Chọn tay · Lunara
@RoutePage()
class PalmSelectPage extends StatefulWidget {
  const PalmSelectPage({super.key});

  @override
  State<PalmSelectPage> createState() => _PalmSelectPageState();
}

class _PalmSelectPageState extends State<PalmSelectPage> {
  String _selectedHand = 'Tay trái';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: LunaraColors.bgVoid,
      body: CosmicBackground(
        mood: CosmicMood.palmistryWarm,
        child: SafeArea(
          bottom: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 112),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const LunaraBadge(text: 'QUÉT AI · PALM 4.0'),
                        const SizedBox(height: 8),
                        Text(
                          'Chỉ tay',
                          style: LunaraTypography.displayMedium(fontSize: 32),
                        ),
                      ],
                    ),
                    GestureDetector(
                      onTap: () =>
                          context.router.push(const PalmPrivacyRoute()),
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withValues(alpha: 0.08),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.16),
                          ),
                        ),
                        child: const Icon(
                          Icons.shield_outlined,
                          color: LunaraColors.accentMint,
                          size: 20,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Chọn bàn tay bạn muốn đọc',
                  style: LunaraTypography.title(fontSize: 17),
                ),
                const SizedBox(height: 4),
                Text(
                  'Mỗi bàn tay kể một câu chuyện riêng về bản thân bạn.',
                  style: LunaraTypography.body(fontSize: 14),
                ),
                const SizedBox(height: 18),

                _handOptionCard(
                  side: 'Tay trái',
                  badge: 'Bẩm sinh & Tiềm năng',
                  description:
                      'Thường phản ánh nền tảng bẩm sinh, tính cách cốt lõi và tiềm năng bên trong bạn từ khi sinh ra.',
                  icon: Icons.back_hand_rounded,
                  accent: LunaraColors.accentGold,
                ),
                const SizedBox(height: 12),
                _handOptionCard(
                  side: 'Tay phải',
                  badge: 'Hiện tại & Tự định',
                  description:
                      'Thường thể hiện hiện tại, những lựa chọn và con đường bạn đang tự tạo nên qua trải nghiệm sống.',
                  icon: Icons.front_hand_rounded,
                  accent: LunaraColors.accentViolet,
                ),
                const SizedBox(height: 16),

                LiquidGlassCard(
                  borderRadius: 20,
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.auto_awesome_rounded,
                        color: LunaraColors.accentGold,
                        size: 18,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Lời khuyên từ Lunara: Người thuận tay nào thường mang năng lượng hành động rõ nét hơn ở tay đó. Bạn luôn có thể quét cả hai tay lần lượt.',
                          style: LunaraTypography.caption(
                            fontSize: 12.5,
                            color: LunaraColors.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                LiquidGlassPillButton(
                  label: 'Tiếp tục với $_selectedHand',
                  trailingIcon: Icons.arrow_forward_rounded,
                  onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Xem chỉ tay chưa mở trong bản này.'),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Center(
                  child: TextButton.icon(
                    onPressed: () =>
                        context.router.push(const PalmPrivacyRoute()),
                    icon: const Icon(
                      Icons.lock_outline_rounded,
                      size: 16,
                      color: LunaraColors.accentMint,
                    ),
                    label: Text(
                      'Dữ liệu ảnh bàn tay được bảo vệ thế nào?',
                      style: LunaraTypography.caption(
                        color: LunaraColors.accentMint,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _handOptionCard({
    required String side,
    required String badge,
    required String description,
    required IconData icon,
    required Color accent,
  }) {
    final selected = _selectedHand == side;
    return LiquidGlassCard(
      onTap: () => setState(() => _selectedHand = side),
      borderRadius: 24,
      padding: const EdgeInsets.all(18),
      goldAccent: selected,
      borderColor: selected ? accent : Colors.white.withValues(alpha: 0.14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: accent.withValues(alpha: 0.16),
              border: Border.all(color: accent.withValues(alpha: 0.45)),
            ),
            child: Icon(icon, color: accent, size: 26),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    LunaraBadge(text: badge, color: accent),
                    Icon(
                      selected
                          ? Icons.check_circle_rounded
                          : Icons.radio_button_unchecked_rounded,
                      color: selected ? accent : LunaraColors.textTertiary,
                      size: 20,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(side, style: LunaraTypography.displaySmall(fontSize: 22)),
                const SizedBox(height: 4),
                Text(description, style: LunaraTypography.body(fontSize: 13.5)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
