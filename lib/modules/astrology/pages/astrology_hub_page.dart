import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/app/app_router.dart';
import '../../../shared/lunara/lunara_colors.dart';
import '../../../shared/lunara/lunara_glass.dart';
import '../../../shared/lunara/lunara_painters.dart';
import '../../../shared/lunara/lunara_typography.dart';
import '../../lunara_data/lunara_catalog.dart';
import '../../lunara_data/lunara_user_cubit.dart';
import '../daily_horoscope_text.dart';

/// 24 · Cung hoàng đạo | 27 · Chòm sao | 28 · Lá số sinh
@RoutePage()
class AstrologyHubPage extends StatefulWidget {
  const AstrologyHubPage({super.key});

  @override
  State<AstrologyHubPage> createState() => _AstrologyHubPageState();
}

class _AstrologyHubPageState extends State<AstrologyHubPage> {
  int _section = 0;
  String? _selectedZodiacId;
  int _constellationIndex = 0;
  bool _arEnabled = false;

  @override
  Widget build(BuildContext context) {
    final user = context.watch<LunaraUserCubit>().state;
    final zodiac = LunaraCatalog.zodiacById(_selectedZodiacId ?? user.zodiacId);
    final mood = switch (_section) {
      1 => CosmicMood.constellationNight,
      _ => CosmicMood.zodiacElement,
    };

    return Scaffold(
      backgroundColor: LunaraColors.bgVoid,
      body: CosmicBackground(
        mood: mood,
        customOrbColor: _section == 0
            ? LunaraColors.elementColor(zodiac.element)
            : null,
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              // Header + 3-Segment Switcher
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'LUNARA ASTROLOGY',
                              style: LunaraTypography.caption(
                                letterSpacing: 1.8,
                                color: LunaraColors.accentGold,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              'Cung & Sao',
                              style: LunaraTypography.displayMedium(
                                fontSize: 30,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    LiquidGlassCard(
                      borderRadius: 999,
                      padding: const EdgeInsets.all(4),
                      child: Row(
                        children: [
                          _segTab('Cung hoàng đạo', 0),
                          _segTab('Chòm sao', 1),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 112),
                  child: switch (_section) {
                    1 => _buildConstellations27(context),
                    _ => _buildZodiac24(context, zodiac, user),
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _segTab(String label, int index) {
    final active = _section == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _section = index),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            color: active
                ? LunaraColors.accentGold.withValues(alpha: 0.22)
                : Colors.transparent,
            border: active
                ? Border.all(
                    color: LunaraColors.accentGold.withValues(alpha: 0.55),
                  )
                : null,
          ),
          child: Center(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: LunaraTypography.caption(
                fontSize: 12,
                color: active
                    ? LunaraColors.accentGold
                    : LunaraColors.textSecondary,
                fontWeight: active ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Screen 24 · Cung hoàng đạo
  Widget _buildZodiac24(
    BuildContext context,
    ZodiacSignData zodiac,
    LunaraUserState user,
  ) {
    final elemColor = LunaraColors.elementColor(zodiac.element);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'CHỌN CUNG KHÁM PHÁ',
              style: LunaraTypography.caption(letterSpacing: 1.2),
            ),
            Text(
              user.zodiacId.isEmpty
                  ? 'Chọn cung của bạn'
                  : 'Cung của bạn: ${LunaraCatalog.zodiacById(user.zodiacId).nameVi}',
              style: LunaraTypography.caption(color: LunaraColors.accentGold),
            ),
          ],
        ),
        const SizedBox(height: 10),

        // 12-Sign horizontal selector
        SizedBox(
          height: 72,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: LunaraCatalog.zodiacSigns.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, i) {
              final z = LunaraCatalog.zodiacSigns[i];
              final selected = z.id == zodiac.id;
              return GestureDetector(
                onTap: () => setState(() => _selectedZodiacId = z.id),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: 72,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    color: selected
                        ? elemColor.withValues(alpha: 0.22)
                        : Colors.white.withValues(alpha: 0.06),
                    border: Border.all(
                      color: selected
                          ? elemColor
                          : Colors.white.withValues(alpha: 0.14),
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(z.symbol, style: const TextStyle(fontSize: 22)),
                      const SizedBox(height: 4),
                      Text(
                        z.nameVi,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: LunaraTypography.caption(
                          fontSize: 10.5,
                          color: selected
                              ? LunaraColors.textPrimary
                              : LunaraColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 14),

        // Main Zodiac Daily Card
        LiquidGlassCard(
          borderRadius: 26,
          padding: const EdgeInsets.all(20),
          tintColor: elemColor,
          borderColor: elemColor.withValues(alpha: 0.45),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          zodiac.nameVi,
                          style: LunaraTypography.displayMedium(fontSize: 28),
                        ),
                        Text(
                          '${zodiac.dateRange} · Nguyên tố ${zodiac.element} · ${zodiac.ruler}',
                          style: LunaraTypography.caption(color: elemColor),
                        ),
                      ],
                    ),
                  ),
                  Text(zodiac.symbol, style: const TextStyle(fontSize: 38)),
                ],
              ),
              const SizedBox(height: 14),
              DailyHoroscopeText(sign: zodiac.id, timeZone: user.timeZone),
              if (user.zodiacId != zodiac.id) ...[
                const SizedBox(height: 12),
                LiquidGlassPillButton(
                  label: 'Dùng cung này cho trang Hôm nay',
                  primary: false,
                  onPressed: () => context
                      .read<LunaraUserCubit>()
                      .setManualZodiac(zodiac.id),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Quick Links to Screen 25 (Hợp cung) & Screen 26 (Tìm hiểu cung)
        Row(
          children: [
            Expanded(
              child: LiquidGlassCard(
                borderRadius: 20,
                padding: const EdgeInsets.all(16),
                goldAccent: true,
                onTap: () =>
                    context.router.push(const ZodiacCompatibilityRoute()),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.join_inner_rounded,
                      color: LunaraColors.accentGold,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Hợp cung',
                      style: LunaraTypography.title(fontSize: 15),
                    ),
                    Text(
                      'Khám phá cách hai cung kết nối',
                      style: LunaraTypography.caption(fontSize: 11.5),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: LiquidGlassCard(
                borderRadius: 20,
                padding: const EdgeInsets.all(16),
                onTap: () =>
                    context.router.push(ZodiacDetailRoute(zodiacId: zodiac.id)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.menu_book_rounded,
                      color: LunaraColors.accentViolet,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Tìm hiểu cung',
                      style: LunaraTypography.title(fontSize: 15),
                    ),
                    Text(
                      'Thần thoại & tính cách',
                      style: LunaraTypography.caption(fontSize: 11.5),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const LunaraDisclaimer(),
      ],
    );
  }

  /// Screen 27 · Chòm sao
  Widget _buildConstellations27(BuildContext context) {
    final c = LunaraCatalog.constellations[_constellationIndex];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const LunaraBadge(
              text: '🌙 Trăng khuyết · 68% · Hà Nội 21:00',
              color: LunaraColors.accentCyan,
            ),
            LiquidGlassChip(
              label: _arEnabled ? 'AR Đang bật' : 'Hướng lên trời AR',
              selected: _arEnabled,
              accentColor: LunaraColors.accentGold,
              onTap: () => setState(() => _arEnabled = !_arEnabled),
            ),
          ],
        ),
        const SizedBox(height: 14),

        const ConstellationMapWidget(height: 246),
        const SizedBox(height: 14),

        // Quick constellation switcher
        SizedBox(
          height: 36,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: LunaraCatalog.constellations.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, i) {
              final item = LunaraCatalog.constellations[i];
              return LiquidGlassChip(
                label: item.nameVi.replaceFirst('Chòm sao ', ''),
                selected: _constellationIndex == i,
                accentColor: LunaraColors.accentCyan,
                onTap: () => setState(() => _constellationIndex = i),
              );
            },
          ),
        ),
        const SizedBox(height: 14),

        LiquidGlassCard(
          borderRadius: 26,
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    c.nameVi,
                    style: LunaraTypography.displaySmall(fontSize: 24),
                  ),
                  const LunaraBadge(
                    text: 'Đang chọn',
                    color: LunaraColors.accentCyan,
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                c.subtitle,
                style: LunaraTypography.serifItalic(
                  fontSize: 14.5,
                  color: LunaraColors.accentGold,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(child: Text('Sao sáng nhất · ${c.brightestStar}')),
                  const SizedBox(width: 10),
                  Expanded(child: Text('Dễ quan sát · ${c.bestSeason}')),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                c.description,
                style: LunaraTypography.body(
                  fontSize: 14,
                  color: LunaraColors.textPrimary,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: LiquidGlassPillButton(
                      label: 'Danh sách 88 chòm sao',
                      primary: false,
                      height: 44,
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Danh mục 88 chòm sao quốc tế (IAU) ✦',
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  LiquidGlassPillButton(
                    label: 'Hỏi AI',
                    height: 44,
                    fullWidth: false,
                    onPressed: () => context.router.push(
                      ChatAiRoute(
                        initialTopic:
                            'Kể cho mình nghe thần thoại về ${c.nameVi} nhé?',
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
