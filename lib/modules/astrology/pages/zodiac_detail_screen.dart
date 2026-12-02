import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

import '../../../core/app/app_router.dart';
import '../../../shared/lunara/lunara_colors.dart';
import '../../../shared/lunara/lunara_glass.dart';
import '../../../shared/lunara/lunara_typography.dart';
import '../../lunara_data/lunara_catalog.dart';

/// 26 · Cung & Sao · Tìm hiểu cung · Lunara
@RoutePage()
class ZodiacDetailScreen extends StatelessWidget {
  final String zodiacId;
  const ZodiacDetailScreen({super.key, this.zodiacId = 'pisces'});

  @override
  Widget build(BuildContext context) {
    final z = LunaraCatalog.zodiacById(zodiacId);
    final elemColor = LunaraColors.elementColor(z.element);

    return Scaffold(
      backgroundColor: LunaraColors.bgVoid,
      body: CosmicBackground(
        mood: CosmicMood.zodiacElement,
        customOrbColor: elemColor,
        child: SafeArea(
          child: Column(
            children: [
              const LunaraAppBar(
                title: 'Tìm hiểu cung',
                subtitle: 'LUNARA ASTROLOGY',
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 28),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Hero Sign Card
                      LiquidGlassCard(
                        borderRadius: 28,
                        padding: const EdgeInsets.all(22),
                        tintColor: elemColor,
                        borderColor: elemColor.withValues(alpha: 0.5),
                        child: Column(
                          children: [
                            Text(
                              z.symbol,
                              style: const TextStyle(fontSize: 52),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              z.nameVi,
                              style: LunaraTypography.displayLarge(
                                fontSize: 34,
                              ),
                            ),
                            Text(
                              '${z.nameEn} • ${z.dateRange}',
                              style: LunaraTypography.caption(
                                color: LunaraColors.accentGold,
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              '"${z.tagline}"',
                              textAlign: TextAlign.center,
                              style: LunaraTypography.serifItalic(
                                fontSize: 16,
                                color: LunaraColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 16),
                            GridView.count(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              crossAxisCount: 2,
                              mainAxisSpacing: 8,
                              crossAxisSpacing: 8,
                              childAspectRatio: 2.35,
                              children: [
                                _infoBox('Nguyên tố', z.element),
                                _infoBox('Chủ quản', z.ruler),
                                _infoBox('Phẩm chất', z.quality),
                                _infoBox('Màu sắc hợp', z.luckyColor),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),

                      // Mythology Card
                      LiquidGlassCard(
                        borderRadius: 24,
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Nguồn gốc & Thần thoại',
                              style: LunaraTypography.displaySmall(
                                fontSize: 21,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              z.mythology,
                              style: LunaraTypography.body(
                                fontSize: 14,
                                color: LunaraColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),

                      // Personality Traits
                      LiquidGlassCard(
                        borderRadius: 24,
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Tính cách nổi bật',
                              style: LunaraTypography.displaySmall(
                                fontSize: 21,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: z.traits
                                  .map(
                                    (t) => LiquidGlassChip(
                                      label: t,
                                      selected: true,
                                      accentColor: elemColor,
                                    ),
                                  )
                                  .toList(),
                            ),
                            const SizedBox(height: 14),
                            Text(
                              'Điểm mạnh',
                              style: LunaraTypography.label(
                                color: LunaraColors.accentMint,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              z.strengths,
                              style: LunaraTypography.body(fontSize: 13.5),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'Cần lưu ý',
                              style: LunaraTypography.label(
                                color: LunaraColors.accentGold,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              z.cautions,
                              style: LunaraTypography.body(fontSize: 13.5),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),

                      // Most compatible signs
                      LiquidGlassCard(
                        borderRadius: 24,
                        padding: const EdgeInsets.all(18),
                        onTap: () => context.router.push(
                          const ZodiacCompatibilityRoute(),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Cung hòa hợp nhất',
                                  style: LunaraTypography.title(fontSize: 16),
                                ),
                                Text(
                                  'Xem hợp cung →',
                                  style: LunaraTypography.caption(
                                    color: LunaraColors.accentGold,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children:
                                  LunaraCatalog.zodiacSigns
                                      .where((other) => other.id != z.id)
                                      .map((other) {
                                        final same = other.element == z.element;
                                        final idxA = LunaraCatalog.zodiacSigns
                                            .indexOf(z);
                                        final idxB = LunaraCatalog.zodiacSigns
                                            .indexOf(other);
                                        final score = same
                                            ? 88
                                            : 79 + ((idxA + idxB) % 14);
                                        return (
                                          other,
                                          score,
                                          same ? 'Đồng điệu' : 'Bổ trợ',
                                        );
                                      })
                                      .toList()
                                      .take(3)
                                      .expand(
                                        (item) => [
                                          _matchPill(
                                            '${item.$1.symbol} ${item.$1.nameVi}',
                                            '${item.$2}% ${item.$3}',
                                          ),
                                          const SizedBox(width: 8),
                                        ],
                                      )
                                      .toList()
                                    ..removeLast(),
                            ),
                          ],
                        ),
                      ),
                      const LunaraDisclaimer(),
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

  Widget _infoBox(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        color: Colors.white.withValues(alpha: 0.06),
        border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(label, style: LunaraTypography.caption(fontSize: 10.5)),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: LunaraTypography.label(
              fontSize: 12.5,
              color: LunaraColors.accentGold,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _matchPill(String sign, String score) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          color: Colors.white.withValues(alpha: 0.06),
          border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
        ),
        child: Column(
          children: [
            Text(
              sign,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: LunaraTypography.label(fontSize: 12),
            ),
            const SizedBox(height: 2),
            Text(
              score,
              style: LunaraTypography.caption(
                fontSize: 10.5,
                color: LunaraColors.accentGold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
