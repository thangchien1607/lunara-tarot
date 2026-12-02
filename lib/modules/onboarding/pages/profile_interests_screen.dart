import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/app/app_router.dart';
import '../../../shared/lunara/lunara_colors.dart';
import '../../../shared/lunara/lunara_glass.dart';
import '../../../shared/lunara/lunara_typography.dart';
import '../../lunara_data/lunara_user_cubit.dart';

/// 06 · Hồ sơ · Quan tâm & quyền · Lunara
@RoutePage()
class ProfileInterestsScreen extends StatelessWidget {
  const ProfileInterestsScreen({super.key});

  static const _interestItems = [
    (
      'Tình yêu',
      'Cảm xúc & gắn kết',
      Icons.favorite_rounded,
      LunaraColors.accentRose,
    ),
    (
      'Sự nghiệp',
      'Định hướng & bứt phá',
      Icons.auto_awesome_rounded,
      LunaraColors.accentCyan,
    ),
    (
      'Tiền bạc',
      'Tài chính & thịnh vượng',
      Icons.toll_rounded,
      LunaraColors.accentGold,
    ),
    (
      'Sức khỏe',
      'Thân - Tâm - Trí an yên',
      Icons.spa_rounded,
      LunaraColors.accentMint,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final user = context.watch<LunaraUserCubit>().state;
    final cubit = context.read<LunaraUserCubit>();

    return Scaffold(
      backgroundColor: LunaraColors.bgVoid,
      body: CosmicBackground(
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        IconButton(
                          onPressed: () => context.router.maybePop(),
                          icon: const Icon(
                            Icons.arrow_back_ios_new_rounded,
                            size: 18,
                            color: LunaraColors.textPrimary,
                          ),
                        ),
                        const LunaraBadge(text: 'Bước 2/2'),
                      ],
                    ),
                    TextButton(
                      onPressed: () {
                        cubit.completeOnboarding();
                        context.router.replaceAll([const MainRoute()]);
                      },
                      child: Text(
                        'Bỏ qua',
                        style: LunaraTypography.label(
                          color: LunaraColors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(18, 6, 18, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '✦ CÁ NHÂN HOÁ TRẢI NGHIỆM',
                        style: LunaraTypography.caption(
                          letterSpacing: 1.8,
                          color: LunaraColors.accentGold,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Điều bạn đang quan tâm?',
                        style: LunaraTypography.displayMedium(fontSize: 30),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Chọn nhiều mục để Lunara gợi ý thông điệp phù hợp mỗi ngày.',
                        style: LunaraTypography.body(fontSize: 14),
                      ),
                      const SizedBox(height: 18),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Mối quan tâm chính',
                            style: LunaraTypography.title(fontSize: 15.5),
                          ),
                          LunaraBadge(
                            text: 'Chọn ${user.interests.length}',
                            color: LunaraColors.accentViolet,
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      GridView.count(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        crossAxisCount: 2,
                        mainAxisSpacing: 12,
                        crossAxisSpacing: 12,
                        childAspectRatio: 1.22,
                        children: _interestItems.map((item) {
                          final (title, subtitle, icon, accent) = item;
                          final selected = user.interests.contains(title);
                          return LiquidGlassCard(
                            onTap: () => cubit.toggleInterest(title),
                            borderRadius: 22,
                            padding: const EdgeInsets.all(14),
                            tintColor: selected ? accent : null,
                            borderColor: selected
                                ? accent.withValues(alpha: 0.7)
                                : Colors.white.withValues(alpha: 0.14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Container(
                                      width: 36,
                                      height: 36,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: accent.withValues(alpha: 0.18),
                                      ),
                                      child: Icon(
                                        icon,
                                        color: accent,
                                        size: 19,
                                      ),
                                    ),
                                    Icon(
                                      selected
                                          ? Icons.check_circle_rounded
                                          : Icons
                                                .radio_button_unchecked_rounded,
                                      size: 20,
                                      color: selected
                                          ? accent
                                          : LunaraColors.textTertiary,
                                    ),
                                  ],
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      title,
                                      style: LunaraTypography.label(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      subtitle,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: LunaraTypography.caption(
                                        fontSize: 11,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 18),

                      // Energy Gender
                      LiquidGlassCard(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Giới tính năng lượng',
                                  style: LunaraTypography.label(fontSize: 14),
                                ),
                                Text(
                                  'Tùy chọn',
                                  style: LunaraTypography.caption(),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: ['Nữ', 'Nam', 'Khác'].map((g) {
                                final active = user.energyGender == g;
                                return Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 4,
                                    ),
                                    child: LiquidGlassChip(
                                      label: g,
                                      selected: active,
                                      onTap: () => cubit.setEnergyGender(g),
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),

                      // Daily reminder toggle
                      LiquidGlassCard(
                        padding: const EdgeInsets.all(16),
                        goldAccent: user.dailyReminder,
                        child: Row(
                          children: [
                            Container(
                              width: 42,
                              height: 42,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: LunaraColors.accentGold.withValues(
                                  alpha: 0.16,
                                ),
                              ),
                              child: const Icon(
                                Icons.notifications_active_rounded,
                                color: LunaraColors.accentGold,
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Text(
                                        'Nhắc nhẹ mỗi ngày',
                                        style: LunaraTypography.label(
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        '08:00 sáng',
                                        style: LunaraTypography.caption(
                                          color: LunaraColors.accentGold,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Nhận 1 thông điệp Tarot hoặc cung hoàng đạo dịu dàng mỗi sáng (tối đa 1 lần/ngày).',
                                    style: LunaraTypography.caption(
                                      fontSize: 11.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Switch(
                              value: user.dailyReminder,
                              activeThumbColor: LunaraColors.accentGold,
                              onChanged: cubit.setDailyReminder,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 22),

                      LiquidGlassPillButton(
                        label: 'Hoàn tất & khám phá',
                        trailingIcon: Icons.auto_awesome_rounded,
                        onPressed: () {
                          cubit.completeOnboarding();
                          context.router.replaceAll([const MainRoute()]);
                        },
                      ),
                      const SizedBox(height: 12),
                      Center(
                        child: Text(
                          'Bạn có thể thay đổi các thiết lập này bất kỳ lúc nào trong cài đặt.',
                          textAlign: TextAlign.center,
                          style: LunaraTypography.caption(),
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
}
