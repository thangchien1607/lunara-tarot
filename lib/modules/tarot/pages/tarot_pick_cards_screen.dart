import 'dart:async';
import 'dart:math';

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

import '../../../core/app/app_router.dart';
import '../../../shared/lunara/lunara_colors.dart';
import '../../../shared/lunara/lunara_glass.dart';
import '../../../shared/lunara/lunara_painters.dart';
import '../../../shared/lunara/lunara_typography.dart';
import '../../lunara_data/lunara_catalog.dart';
import '../../lunara_data/lunara_user_cubit.dart';
import '../tarot_draw_session.dart';

/// 21 · Tarot · Chọn bài · Lunara
@RoutePage()
class TarotPickCardsScreen extends StatefulWidget {
  final String spreadId;
  final String? dailyDate;
  final String question;
  const TarotPickCardsScreen({
    super.key,
    this.spreadId = 'love_3',
    this.dailyDate,
    this.question = '',
  });

  @override
  State<TarotPickCardsScreen> createState() => _TarotPickCardsScreenState();
}

class _TarotPickCardsScreenState extends State<TarotPickCardsScreen> {
  late TarotDrawSession _draw;
  late String _intentId;
  Timer? _completeTimer;

  TarotSpreadData get _spread => LunaraCatalog.tarotSpreads.firstWhere(
    (s) => s.id == widget.spreadId,
    orElse: () => LunaraCatalog.tarotSpreads[1],
  );

  @override
  void initState() {
    super.initState();
    _resetDraw();
  }

  @override
  void dispose() {
    _completeTimer?.cancel();
    super.dispose();
  }

  void _resetDraw() {
    _draw = TarotDrawSession(_spread.cardCount, Random());
    _intentId = const Uuid().v4();
  }

  void _pickDeckCard(int deckPosition) {
    if (!_draw.select(deckPosition)) return;
    setState(() {});
    if (_draw.isComplete) {
      final draw = _draw;
      _completeTimer?.cancel();
      _completeTimer = Timer(const Duration(milliseconds: 450), () {
        if (!mounted ||
            !identical(draw, _draw) ||
            ModalRoute.of(context)?.isCurrent != true) {
          return;
        }
        final cubit = context.read<LunaraUserCubit>();
        try {
          final reading = cubit.recordTarotReading(
            spreadId: _spread.id,
            spreadTitle: widget.dailyDate == null
                ? '${_spread.badge} · ${_spread.title}'
                : 'Lá bài hôm nay',
            cardIndices: draw.finish(),
            slotLabels: _spread.slotLabels,
            localDate: widget.dailyDate ?? cubit.today(),
            isDaily: widget.dailyDate != null,
            question: widget.question,
            intentId: _intentId,
            contentVersion: LunaraCatalog.version,
          );
          context.router.replace(TarotResultRoute(reading: reading));
        } on StateError {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Lượt rút này đã bị xóa.')),
          );
          context.router.maybePop();
        }
      });
    }
  }

  void _shuffle() {
    _completeTimer?.cancel();
    setState(_resetDraw);
  }

  @override
  Widget build(BuildContext context) {
    final spread = _spread;

    return Scaffold(
      backgroundColor: LunaraColors.bgVoid,
      body: CosmicBackground(
        mood: CosmicMood.tarotDeep,
        child: SafeArea(
          child: Column(
            children: [
              LunaraAppBar(
                title: '${spread.badge} ● ${spread.title}',
                subtitle: 'Chọn bài theo trực giác',
                trailing: LiquidGlassChip(
                  label: 'Xào lại',
                  selected: true,
                  onTap: _shuffle,
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 6,
                ),
                child: Column(
                  children: [
                    Text(
                      'Tập trung vào câu hỏi của bạn',
                      textAlign: TextAlign.center,
                      style: LunaraTypography.displaySmall(fontSize: 24),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Vuốt nhẹ dải bài và chạm chọn ${spread.cardCount} lá theo trực giác tĩnh lặng.',
                      textAlign: TextAlign.center,
                      style: LunaraTypography.body(fontSize: 13.5),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(spread.cardCount, (i) {
                    final filled = i < _draw.selectedCount;
                    final isCurrent = i == _draw.selectedCount;
                    return Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 5),
                        child: Column(
                          children: [
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 240),
                              height: 120,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(18),
                                color: filled
                                    ? LunaraColors.accentGold.withValues(
                                        alpha: 0.16,
                                      )
                                    : Colors.white.withValues(alpha: 0.05),
                                border: Border.all(
                                  color: filled || isCurrent
                                      ? LunaraColors.accentGold
                                      : Colors.white.withValues(alpha: 0.16),
                                  width: isCurrent ? 1.5 : 1,
                                ),
                              ),
                              child: Center(
                                child: filled
                                    ? const Icon(
                                        Icons.check_circle_rounded,
                                        color: LunaraColors.accentGold,
                                        size: 28,
                                      )
                                    : Text(
                                        '${i + 1}',
                                        style: LunaraTypography.displaySmall(
                                          color: isCurrent
                                              ? LunaraColors.accentGold
                                              : LunaraColors.textTertiary,
                                        ),
                                      ),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              spread.slotLabels[i],
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                              style: LunaraTypography.caption(
                                fontSize: 11,
                                color: filled || isCurrent
                                    ? LunaraColors.accentGold
                                    : LunaraColors.textTertiary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                ),
              ),
              const Spacer(),
              SizedBox(
                height: 250,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  itemCount: 14,
                  itemBuilder: (context, index) {
                    final picked = _draw.isSelected(index);
                    return Semantics(
                      key: ValueKey('tarot-card-$index'),
                      label: 'Lá bài ${index + 1}',
                      selected: picked,
                      button: true,
                      child: GestureDetector(
                        onTap: () => _pickDeckCard(index),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          margin: EdgeInsets.only(
                            right: 12,
                            top: picked ? 0 : 22,
                            bottom: picked ? 22 : 0,
                          ),
                          child: Opacity(
                            opacity: picked ? 0.35 : 1.0,
                            child: TarotCardVisual(
                              faceDown: true,
                              width: 136,
                              height: 210,
                              selected: picked,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Đã chọn ${_draw.selectedCount}/${spread.cardCount} lá · Chạm vào lá bài bạn thấy thu hút',
                style: LunaraTypography.caption(color: LunaraColors.accentGold),
              ),
              const SizedBox(height: 22),
            ],
          ),
        ),
      ),
    );
  }
}
