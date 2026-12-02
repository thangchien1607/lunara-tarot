import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

import '../../../core/app/app_router.dart';
import '../../../shared/lunara/lunara_colors.dart';
import '../../../shared/lunara/lunara_glass.dart';
import '../../../shared/lunara/lunara_typography.dart';
import '../../lunara_data/lunara_catalog.dart';

/// 23 · Tarot · Thư viện 78 lá · Lunara
@RoutePage()
class TarotLibraryScreen extends StatefulWidget {
  const TarotLibraryScreen({super.key});

  @override
  State<TarotLibraryScreen> createState() => _TarotLibraryScreenState();
}

class _TarotLibraryScreenState extends State<TarotLibraryScreen> {
  String _selectedSuit = 'all';
  String _query = '';

  static const _filters = [
    ('all', 'Tất cả (78)'),
    ('major', 'Ẩn chính (22)'),
    ('wands', 'Gậy (14)'),
    ('cups', 'Cốc (14)'),
    ('swords', 'Kiếm (14)'),
    ('pentacles', 'Tiền (14)'),
  ];

  @override
  Widget build(BuildContext context) {
    final cards = LunaraCatalog.searchTarot(_selectedSuit, _query);

    return Scaffold(
      backgroundColor: LunaraColors.bgVoid,
      body: CosmicBackground(
        mood: CosmicMood.tarotDeep,
        child: SafeArea(
          child: Column(
            children: [
              LunaraAppBar(
                title: 'Thư viện 78 lá',
                subtitle: 'Hành trình The Fool',
                trailing: LunaraBadge(text: '${cards.length} lá'),
              ),

              // Search bar
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: TextField(
                  onChanged: (v) => setState(() => _query = v),
                  style: LunaraTypography.label(),
                  decoration: InputDecoration(
                    hintText: 'Tìm tên lá bài (ví dụ: The Star, Ngôi Sao)...',
                    hintStyle: LunaraTypography.caption(fontSize: 13),
                    prefixIcon: const Icon(
                      Icons.search_rounded,
                      color: LunaraColors.textTertiary,
                    ),
                    filled: true,
                    fillColor: Colors.white.withValues(alpha: 0.07),
                    contentPadding: const EdgeInsets.symmetric(vertical: 10),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(999),
                      borderSide: BorderSide(
                        color: Colors.white.withValues(alpha: 0.14),
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(999),
                      borderSide: BorderSide(
                        color: Colors.white.withValues(alpha: 0.14),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Suit Filter Chips
              SizedBox(
                height: 36,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: _filters.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (context, i) {
                    final (key, label) = _filters[i];
                    return LiquidGlassChip(
                      label: label,
                      selected: _selectedSuit == key,
                      onTap: () => setState(() => _selectedSuit = key),
                    );
                  },
                ),
              ),
              const SizedBox(height: 12),

              // 3-Column Card Grid
              Expanded(
                child: GridView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 10,
                    childAspectRatio: 0.68,
                  ),
                  itemCount: cards.length,
                  itemBuilder: (context, index) {
                    final c = cards[index];
                    return LiquidGlassCard(
                      borderRadius: 18,
                      padding: const EdgeInsets.all(10),
                      goldAccent: c.suit == 'major',
                      onTap: () => context.router.push(
                        TarotResultRoute(
                          cardIndex: c.index,
                          spreadTitle: 'Thư viện 78 lá',
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                c.numeral,
                                style: LunaraTypography.caption(
                                  fontSize: 10.5,
                                  color: LunaraColors.accentGold,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                '✦',
                                style: TextStyle(
                                  fontSize: 10,
                                  color: LunaraColors.accentGold.withValues(
                                    alpha: 0.7,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          Text(
                            c.symbol,
                            style: const TextStyle(
                              fontSize: 28,
                              color: LunaraColors.accentGold,
                            ),
                          ),
                          Column(
                            children: [
                              Text(
                                c.nameEn,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.center,
                                style: LunaraTypography.label(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                c.nameVi,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.center,
                                style: LunaraTypography.caption(
                                  fontSize: 10,
                                  color: LunaraColors.accentGold,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
