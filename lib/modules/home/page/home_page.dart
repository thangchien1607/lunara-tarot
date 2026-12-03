import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/app/app_router.dart';
import '../../../shared/lunara/glass_quality_cubit.dart';
import '../../../shared/lunara/lunara_colors.dart';
import '../../../shared/lunara/lunara_glass.dart';
import '../../../shared/lunara/lunara_painters.dart';
import '../../../shared/lunara/lunara_typography.dart';
import '../../astrology/daily_horoscope_text.dart';
import '../../astrology/moon_phase.dart';
import '../../tarot/tarot_navigation.dart';
import '../../lunara_data/lunara_catalog.dart';
import '../../lunara_data/lunara_user_cubit.dart';

/// 07 · Hôm nay (Full) & 08 · Hôm nay (Fallback)
@RoutePage()
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<LunaraUserCubit>().state;
    final zodiac = LunaraCatalog.zodiacById(user.zodiacId);
    final phase = moonPhase(DateTime.now());
    final today = context.read<LunaraUserCubit>().today();
    final glassQuality = context.watch<GlassQualityCubit>().state;
    final isFallback = glassQuality == GlassQuality.fallback;

    return Scaffold(
      backgroundColor: LunaraColors.bgVoid,
      body: CosmicBackground(
        child: SafeArea(
          bottom: false,
          child: Stack(
            children: [
              SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 112),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Screen 08 Fallback banner when Fallback / A11Y mode is active
                    if (isFallback) ...[
                      LiquidGlassCard(
                        borderRadius: 16,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        borderColor: LunaraColors.accentCyan.withValues(
                          alpha: 0.5,
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.accessibility_new_rounded,
                              color: LunaraColors.accentCyan,
                              size: 18,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Chế độ Fallback • Không blur / Giảm độ trong suốt',
                                style: LunaraTypography.caption(
                                  color: LunaraColors.textPrimary,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                            GestureDetector(
                              onTap: () => context
                                  .read<GlassQualityCubit>()
                                  .setQuality(GlassQuality.full),
                              child: const LunaraBadge(
                                text: 'A11Y',
                                color: LunaraColors.accentCyan,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                    ],

                    // Header greeting + quick Chat AI & Glass mode toggle
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                user.name.isEmpty
                                    ? 'Chào bạn'
                                    : 'Chào bạn, ${user.name}',
                                style: LunaraTypography.displayMedium(
                                  fontSize: 28,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                user.zodiacId.isEmpty
                                    ? today
                                    : '$today · ${zodiac.nameVi} ${zodiac.symbol}',
                                style: LunaraTypography.caption(
                                  fontSize: 13,
                                  color: LunaraColors.accentGold,
                                ),
                              ),
                            ],
                          ),
                        ),
                        // Quick Full/Fallback preview pill (lets user inspect Screen 07 vs 08)
                        GestureDetector(
                          onTap: () => context
                              .read<GlassQualityCubit>()
                              .toggleFallback(),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(14),
                              color: Colors.white.withValues(alpha: 0.08),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.14),
                              ),
                            ),
                            child: Icon(
                              isFallback
                                  ? Icons.blur_off_rounded
                                  : Icons.blur_on_rounded,
                              size: 19,
                              color: isFallback
                                  ? LunaraColors.accentCyan
                                  : LunaraColors.accentGold,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        GestureDetector(
                          onTap: () => context.router.push(ChatAiRoute()),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(14),
                              gradient: LinearGradient(
                                colors: [
                                  LunaraColors.accentViolet.withValues(
                                    alpha: 0.32,
                                  ),
                                  LunaraColors.accentGold.withValues(
                                    alpha: 0.18,
                                  ),
                                ],
                              ),
                              border: Border.all(
                                color: LunaraColors.accentViolet.withValues(
                                  alpha: 0.5,
                                ),
                              ),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.auto_awesome_rounded,
                                  size: 16,
                                  color: LunaraColors.accentGold,
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  'Chat AI',
                                  style: LunaraTypography.caption(
                                    color: LunaraColors.textPrimary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),

                    // Hero Card: Nghi thức mỗi ngày · Lá bài hôm nay
                    LiquidGlassCard(
                      goldAccent: true,
                      borderRadius: 28,
                      padding: const EdgeInsets.all(20),
                      onTap: () => openDailyTarot(context),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const LunaraBadge(text: 'NGHI THỨC MỖI NGÀY'),
                                const SizedBox(height: 12),
                                Text(
                                  'Lá bài hôm nay',
                                  style: LunaraTypography.displaySmall(
                                    fontSize: 24,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  'Chạm để rút thông điệp cố định dành riêng cho bạn.',
                                  style: LunaraTypography.body(fontSize: 13),
                                ),
                                const SizedBox(height: 16),
                                LiquidGlassPillButton(
                                  label: 'Rút bài ngay',
                                  height: 42,
                                  fullWidth: false,
                                  trailingIcon: Icons.auto_awesome_rounded,
                                  onPressed: () => openDailyTarot(context),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          const TarotCardVisual(
                            faceDown: true,
                            width: 96,
                            height: 146,
                            selected: true,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Zodiac Energy Today Card
                    LiquidGlassCard(
                      borderRadius: 26,
                      padding: const EdgeInsets.all(18),
                      onTap: () => context.tabsRouter.setActiveIndex(3),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 42,
                                height: 42,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: LunaraColors.accentViolet.withValues(
                                    alpha: 0.2,
                                  ),
                                  border: Border.all(
                                    color: LunaraColors.accentViolet.withValues(
                                      alpha: 0.45,
                                    ),
                                  ),
                                ),
                                child: Center(
                                  child: Text(
                                    zodiac.symbol,
                                    style: const TextStyle(fontSize: 20),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      user.zodiacId.isEmpty
                                          ? 'Chọn cung hoàng đạo'
                                          : 'Cung ${zodiac.nameVi}',
                                      style: LunaraTypography.title(
                                        fontSize: 16,
                                      ),
                                    ),
                                    Text(
                                      'Tử vi hằng ngày',
                                      style: LunaraTypography.caption(
                                        color: LunaraColors.accentViolet,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(
                                Icons.arrow_outward_rounded,
                                color: LunaraColors.textTertiary,
                                size: 18,
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          DailyHoroscopeText(
                            sign: user.zodiacId,
                            timeZone: user.timeZone,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Two Quick Action Cards: Xem chỉ tay & Pha Mặt Trăng
                    Row(
                      children: [
                        Expanded(
                          child: LiquidGlassCard(
                            borderRadius: 22,
                            padding: const EdgeInsets.all(16),
                            tintColor: LunaraColors.accentGold,
                            onTap: () => context.tabsRouter.setActiveIndex(2),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: const [
                                    Icon(
                                      Icons.back_hand_rounded,
                                      color: LunaraColors.accentGold,
                                      size: 24,
                                    ),
                                    Icon(
                                      Icons.north_east_rounded,
                                      color: LunaraColors.textTertiary,
                                      size: 16,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 14),
                                Text(
                                  'Xem chỉ tay',
                                  style: LunaraTypography.title(fontSize: 15.5),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Quét AI 4 đường chính',
                                  style: LunaraTypography.caption(
                                    fontSize: 11.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: LiquidGlassCard(
                            borderRadius: 22,
                            padding: const EdgeInsets.all(16),
                            tintColor: LunaraColors.accentViolet,
                            onTap: () => showMoonPhase(context, DateTime.now()),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: const [
                                    Icon(
                                      Icons.nightlight_round,
                                      color: LunaraColors.accentViolet,
                                      size: 24,
                                    ),
                                    Icon(
                                      Icons.north_east_rounded,
                                      color: LunaraColors.textTertiary,
                                      size: 16,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 14),
                                Text(
                                  'Pha Mặt Trăng',
                                  style: LunaraTypography.title(fontSize: 15.5),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${phase.name} · ≈ ${phase.illumination}%',
                                  style: LunaraTypography.caption(
                                    fontSize: 11.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 22),

                    // Section: Dành cho bạn
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Dành cho bạn',
                          style: LunaraTypography.displaySmall(fontSize: 22),
                        ),
                        Text(
                          'Khám phá thêm →',
                          style: LunaraTypography.caption(
                            color: LunaraColors.accentGold,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    _suggestionRowCard(
                      tag: 'Gợi ý Tarot',
                      title: 'Hôm nay bạn hợp rút bài về Tình yêu & Gắn kết',
                      cta: 'Rút 3 lá trải bài',
                      accent: LunaraColors.accentRose,
                      icon: Icons.favorite_rounded,
                      onTap: () => context.router.push(
                        TarotQuestionRoute(spreadId: 'love_3'),
                      ),
                    ),
                    const SizedBox(height: 10),
                    _suggestionRowCard(
                      tag: 'Hợp Cung',
                      title: 'Xem độ hòa hợp chi tiết giữa Song Ngư × Cự Giải',
                      cta: 'So sánh hai cung',
                      accent: LunaraColors.accentCyan,
                      icon: Icons.join_inner_rounded,
                      onTap: () =>
                          context.router.push(const ZodiacCompatibilityRoute()),
                    ),
                    const SizedBox(height: 10),
                    _suggestionRowCard(
                      tag: 'Chiêm tinh',
                      title: 'Khám phá cung ${zodiac.nameVi} của bạn',
                      cta: 'Xem chi tiết cung',
                      accent: LunaraColors.accentGold,
                      icon: Icons.hub_rounded,
                      onTap: () => context.router.push(ZodiacDetailRoute(zodiacId: zodiac.id)),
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

  Widget _suggestionRowCard({
    required String tag,
    required String title,
    required String cta,
    required Color accent,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return LiquidGlassCard(
      borderRadius: 22,
      padding: const EdgeInsets.all(16),
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: accent.withValues(alpha: 0.16),
              border: Border.all(color: accent.withValues(alpha: 0.35)),
            ),
            child: Icon(icon, color: accent, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tag.toUpperCase(),
                  style: LunaraTypography.caption(
                    fontSize: 10,
                    color: accent,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1.0,
                  ),
                ),
                const SizedBox(height: 3),
                Text(title, style: LunaraTypography.label(fontSize: 13.5)),
                const SizedBox(height: 4),
                Text(
                  '$cta  →',
                  style: LunaraTypography.caption(
                    color: LunaraColors.accentGold,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
