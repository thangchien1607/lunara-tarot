import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

import '../../../core/app/app_router.dart';
import '../../../shared/lunara/lunara_colors.dart';
import '../../../shared/lunara/lunara_glass.dart';
import '../../../shared/lunara/lunara_painters.dart';
import '../../../shared/lunara/lunara_typography.dart';
import '../../lunara_data/lunara_catalog.dart';
import '../tarot_navigation.dart';

/// 19 · Tarot · Kiểu trải bài · Lunara
@RoutePage()
class TarotSpreadsPage extends StatelessWidget {
  const TarotSpreadsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: LunaraColors.bgVoid,
      body: CosmicBackground(
        mood: CosmicMood.tarotDeep,
        child: SafeArea(
          bottom: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 112),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header + Thư viện 78 lá
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'LUNARA TAROT',
                          style: LunaraTypography.caption(
                            letterSpacing: 1.8,
                            color: LunaraColors.accentGold,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          'Tarot',
                          style: LunaraTypography.displayMedium(fontSize: 32),
                        ),
                      ],
                    ),
                    LiquidGlassChip(
                      label: 'Thư viện 78 lá',
                      selected: true,
                      onTap: () =>
                          context.router.push(const TarotLibraryRoute()),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Daily Tarot Hero Card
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
                            const LunaraBadge(
                              text: '1 lá · Cố định trong ngày',
                            ),
                            const SizedBox(height: 10),
                            Text(
                              'Lá bài hằng ngày',
                              style: LunaraTypography.displaySmall(
                                fontSize: 24,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Rút 1 lá để nhận thông điệp dẫn lối và năng lượng tâm thức hôm nay.',
                              style: LunaraTypography.body(fontSize: 13),
                            ),
                            const SizedBox(height: 14),
                            LiquidGlassPillButton(
                              label: 'Rút ngay',
                              height: 40,
                              fullWidth: false,
                              onPressed: () => openDailyTarot(context),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      const TarotCardVisual(
                        faceDown: true,
                        width: 92,
                        height: 140,
                        selected: true,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Các kiểu trải bài',
                      style: LunaraTypography.displaySmall(fontSize: 20),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                ...LunaraCatalog.tarotSpreads.map(
                  (spread) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: LiquidGlassCard(
                      borderRadius: 22,
                      padding: const EdgeInsets.all(16),
                      onTap: () => context.router.push(
                        TarotQuestionRoute(spreadId: spread.id),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: spread.accent.withValues(alpha: 0.16),
                              border: Border.all(
                                color: spread.accent.withValues(alpha: 0.40),
                              ),
                            ),
                            child: Icon(
                              spread.icon,
                              color: spread.accent,
                              size: 22,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    LunaraBadge(
                                      text: spread.badge,
                                      color: spread.accent,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        spread.title,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: LunaraTypography.title(
                                          fontSize: 15.5,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  spread.subtitle,
                                  style: LunaraTypography.caption(
                                    fontSize: 12.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Icon(
                            Icons.chevron_right_rounded,
                            color: LunaraColors.accentGold,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 6),
                Center(
                  child: Text(
                    'Hãy giữ tâm trí tĩnh lặng và hít thở sâu trước khi bắt đầu chọn bài.',
                    textAlign: TextAlign.center,
                    style: LunaraTypography.serifItalic(
                      fontSize: 14,
                      color: LunaraColors.textSecondary,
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
}
