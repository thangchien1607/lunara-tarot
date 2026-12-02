import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

import '../../../core/app/app_router.dart';
import '../../../shared/lunara/lunara_colors.dart';
import '../../../shared/lunara/lunara_glass.dart';
import '../../../shared/lunara/lunara_typography.dart';
import '../../lunara_data/lunara_catalog.dart';

/// 20 · Tarot · Câu hỏi · Lunara
@RoutePage()
class TarotQuestionScreen extends StatefulWidget {
  final String spreadId;
  const TarotQuestionScreen({super.key, this.spreadId = 'love_3'});

  @override
  State<TarotQuestionScreen> createState() => _TarotQuestionScreenState();
}

class _TarotQuestionScreenState extends State<TarotQuestionScreen> {
  final _ctrl = TextEditingController();

  static const _suggestions = [
    '💭 Người ấy đang cảm thấy thế nào về mình?',
    '⏳ Mình nên chủ động hay chờ đợi?',
    '🕊️ Điều gì giúp mối quan hệ này bình yên hơn?',
    '✨ Cơ hội tình cảm sắp tới có gì đáng chú ý?',
  ];

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final spread = LunaraCatalog.tarotSpreads.firstWhere(
      (s) => s.id == widget.spreadId,
      orElse: () => LunaraCatalog.tarotSpreads[1],
    );

    return Scaffold(
      backgroundColor: LunaraColors.bgVoid,
      body: CosmicBackground(
        mood: CosmicMood.tarotDeep,
        child: SafeArea(
          child: Column(
            children: [
              LunaraAppBar(
                title: spread.title,
                subtitle: '${spread.badge} • Đặt ý niệm',
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(18, 6, 18, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Bạn đang mang câu hỏi nào trong lòng?',
                        style: LunaraTypography.displayMedium(fontSize: 28),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Hít thở chậm một nhịp và viết điều bạn muốn lắng nghe gợi mở.',
                        style: LunaraTypography.body(fontSize: 14),
                      ),
                      const SizedBox(height: 18),

                      LiquidGlassCard(
                        borderRadius: 24,
                        padding: const EdgeInsets.all(16),
                        goldAccent: true,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Ý niệm của bạn',
                                  style: LunaraTypography.label(
                                    color: LunaraColors.accentGold,
                                  ),
                                ),
                                GestureDetector(
                                  onTap: () => setState(() => _ctrl.clear()),
                                  child: Text(
                                    'Xoá',
                                    style: LunaraTypography.caption(
                                      color: LunaraColors.textSecondary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            TextField(
                              controller: _ctrl,
                              maxLines: 4,
                              maxLength: 200,
                              onChanged: (_) => setState(() {}),
                              style: LunaraTypography.body(
                                fontSize: 14.5,
                                color: LunaraColors.textPrimary,
                              ),
                              decoration: InputDecoration(
                                hintText: 'Nhập điều bạn đang trăn trở...',
                                hintStyle: LunaraTypography.caption(),
                                border: InputBorder.none,
                                counterStyle: LunaraTypography.caption(),
                              ),
                            ),
                            const Divider(height: 12),
                            Row(
                              children: [
                                const Icon(
                                  Icons.auto_awesome_rounded,
                                  size: 15,
                                  color: LunaraColors.accentViolet,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  'Câu hỏi được lưu cùng trải bài',
                                  style: LunaraTypography.caption(
                                    color: LunaraColors.accentViolet,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Hoặc chọn gợi ý nhanh',
                            style: LunaraTypography.title(fontSize: 15.5),
                          ),
                          Text(
                            'Chủ đề ${spread.title}',
                            style: LunaraTypography.caption(
                              color: LunaraColors.accentGold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),

                      ..._suggestions.map(
                        (q) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: LiquidGlassCard(
                            borderRadius: 18,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                            onTap: () => setState(() {
                              _ctrl.text = q.substring(q.indexOf(' ') + 1);
                            }),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    q,
                                    style: LunaraTypography.label(
                                      fontSize: 13.5,
                                    ),
                                  ),
                                ),
                                const Icon(
                                  Icons.add_circle_outline_rounded,
                                  size: 18,
                                  color: LunaraColors.accentGold,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),

                      LiquidGlassPillButton(
                        label: 'Bắt đầu trải bài',
                        trailingIcon: Icons.auto_awesome_rounded,
                        onPressed: () {
                          final question = _ctrl.text.trim();
                          if (spread.questionRequired && question.isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Hãy nhập câu hỏi trước khi trải bài.',
                                ),
                              ),
                            );
                            return;
                          }
                          context.router.push(
                            TarotPickCardsRoute(
                              spreadId: spread.id,
                              question: question,
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 10),
                      Center(
                        child: Text(
                          'Bạn có thể bỏ qua câu hỏi nếu chỉ muốn rút bài theo trực giác.',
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
