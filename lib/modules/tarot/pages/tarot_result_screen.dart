import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

import '../../../core/app/app_router.dart';
import '../../../shared/lunara/lunara_colors.dart';
import '../../../shared/lunara/lunara_glass.dart';
import '../../../shared/lunara/lunara_painters.dart';
import '../../../shared/lunara/lunara_typography.dart';
import '../../lunara_data/lunara_catalog.dart';
import '../../lunara_data/lunara_user_state.dart';

/// 22 · Tarot · Kết quả · Lunara
@RoutePage()
class TarotResultScreen extends StatefulWidget {
  final int cardIndex;
  final String spreadTitle;
  final List<int>? cardIndices;
  final List<String>? slotLabels;
  final TarotReadingRecord? reading;

  const TarotResultScreen({
    super.key,
    this.cardIndex = 17,
    this.spreadTitle = 'Lá bài hôm nay',
    this.cardIndices,
    this.slotLabels,
    this.reading,
  });

  @override
  State<TarotResultScreen> createState() => _TarotResultScreenState();
}

class _TarotResultScreenState extends State<TarotResultScreen> {
  int _activeSlot = 0;

  @override
  Widget build(BuildContext context) {
    final indices =
        widget.reading?.cardIndices ??
        ((widget.cardIndices != null && widget.cardIndices!.isNotEmpty)
            ? widget.cardIndices!
            : [widget.cardIndex]);
    final safeSlot = _activeSlot.clamp(0, indices.length - 1);
    final selectedIdx = indices[safeSlot].clamp(
      0,
      LunaraCatalog.all78TarotCards.length - 1,
    );
    final reading = widget.reading;
    final card = reading == null
        ? LunaraCatalog.all78TarotCards[selectedIdx]
        : LunaraCatalog.tarotById(reading.cardIds[safeSlot])!;
    final labels = reading?.slotLabels ?? widget.slotLabels;

    return Scaffold(
      backgroundColor: LunaraColors.bgVoid,
      body: CosmicBackground(
        mood: CosmicMood.tarotDeep,
        child: SafeArea(
          child: Column(
            children: [
              LunaraAppBar(
                title: reading?.spreadTitle ?? widget.spreadTitle,
                subtitle: reading?.localDate ?? 'Lá xuôi (Upright)',
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 28),
                  child: Column(
                    children: [
                      if (indices.length > 1) ...[
                        SizedBox(
                          height: 36,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: indices.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(width: 8),
                            itemBuilder: (context, i) {
                              final label =
                                  (labels != null && i < labels.length)
                                  ? labels[i]
                                  : 'Lá ${i + 1}';
                              return LiquidGlassChip(
                                label: label,
                                selected: i == safeSlot,
                                onTap: () => setState(() => _activeSlot = i),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 14),
                      ],
                      TarotCardVisual(
                        numeral: card.numeral,
                        titleEn: card.nameEn,
                        titleVi: card.nameVi,
                        symbol: card.symbol,
                        width: 190,
                        height: 286,
                        selected: true,
                      ),
                      const SizedBox(height: 18),
                      const LunaraBadge(
                        text: 'Lá xuôi (Upright)',
                        color: LunaraColors.accentMint,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        '${card.nameEn} · ${card.nameVi}',
                        textAlign: TextAlign.center,
                        style: LunaraTypography.displayMedium(fontSize: 28),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Lá bài thứ ${card.index} · ${card.suitVi}',
                        style: LunaraTypography.caption(
                          color: LunaraColors.accentViolet,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        alignment: WrapAlignment.center,
                        children: card.keywords
                            .map(
                              (k) => LiquidGlassChip(
                                label: k,
                                selected: true,
                                accentColor: LunaraColors.accentGold,
                              ),
                            )
                            .toList(),
                      ),
                      const SizedBox(height: 18),
                      LiquidGlassCard(
                        borderRadius: 26,
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '✦ Thông điệp dành cho bạn',
                              style: LunaraTypography.title(
                                fontSize: 16,
                                color: LunaraColors.accentGold,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              card.message,
                              style: LunaraTypography.body(
                                fontSize: 14.5,
                                color: LunaraColors.textPrimary,
                              ),
                            ),
                            const Divider(height: 24),
                            Text(
                              'Lời khuyên hôm nay',
                              style: LunaraTypography.label(
                                color: LunaraColors.accentCyan,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              card.advice,
                              style: LunaraTypography.body(fontSize: 14),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      if (reading != null) ...[
                        if (reading.question.isNotEmpty)
                          Text(
                            reading.question,
                            style: LunaraTypography.body(),
                          ),
                        const SizedBox(height: 8),
                        const LunaraBadge(text: 'Đã lưu vào lịch sử'),
                      ],
                      const SizedBox(height: 12),
                      LiquidGlassPillButton(
                        label: 'Hỏi AI thêm',
                        leadingIcon: Icons.auto_awesome_rounded,
                        onPressed: () => context.router.push(
                          ChatAiRoute(
                            initialTopic: 'Lá ${card.nameEn} (${card.nameVi})',
                          ),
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
}
