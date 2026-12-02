import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/app/app_router.dart';
import '../../../shared/lunara/glass_quality_cubit.dart';
import '../../../shared/lunara/lunara_colors.dart';
import '../../../shared/lunara/lunara_glass.dart';
import '../../../shared/lunara/lunara_typography.dart';
import '../../astrology/horoscope_cubit.dart';
import '../../lunara_data/lunara_catalog.dart';
import '../../lunara_data/lunara_clock.dart';
import '../../lunara_data/lunara_user_cubit.dart';

/// 10 · Tôi · Lunara
@RoutePage()
class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<LunaraUserCubit>().state;
    final zodiac = LunaraCatalog.zodiacById(user.zodiacId);
    final glassQuality = context.watch<GlassQualityCubit>().state;

    return Scaffold(
      backgroundColor: LunaraColors.bgVoid,
      body: CosmicBackground(
        child: SafeArea(
          bottom: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 112),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'TÀI KHOẢN & THIẾT LẬP',
                          style: LunaraTypography.caption(
                            letterSpacing: 1.8,
                            color: LunaraColors.accentGold,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          'Tôi',
                          style: LunaraTypography.displayMedium(fontSize: 30),
                        ),
                      ],
                    ),
                    LiquidGlassChip(
                      label: 'Sửa hồ sơ',
                      selected: true,
                      onTap: () =>
                          context.router.push(const ProfileBirthRoute()),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // User Profile & Astro Triad Card
                LiquidGlassCard(
                  borderRadius: 26,
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 58,
                            height: 58,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: const LinearGradient(
                                colors: [
                                  LunaraColors.accentViolet,
                                  LunaraColors.bgAurora,
                                ],
                              ),
                              border: Border.all(
                                color: LunaraColors.accentGold.withValues(
                                  alpha: 0.6,
                                ),
                                width: 1.5,
                              ),
                            ),
                            child: Center(
                              child: Text(
                                user.zodiacId.isEmpty ? '✦' : zodiac.symbol,
                                style: const TextStyle(fontSize: 28),
                              ),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 6,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    Text(
                                      user.name.isEmpty
                                          ? 'Hồ sơ của bạn'
                                          : user.name,
                                      style: LunaraTypography.displaySmall(
                                        fontSize: 24,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  [user.formattedBirthDate, user.birthPlace]
                                      .where((part) => part.isNotEmpty)
                                      .join(' · '),
                                  style: LunaraTypography.caption(
                                    fontSize: 12.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                Text(
                  'Lịch sử Tarot',
                  style: LunaraTypography.displaySmall(fontSize: 21),
                ),
                const SizedBox(height: 10),
                LiquidGlassCard(
                  borderRadius: 24,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  child: Column(
                    children: [
                      if (user.tarotHistory.isEmpty)
                        const Padding(
                          padding: EdgeInsets.all(12),
                          child: Text('Chưa có bài Tarot đã lưu.'),
                        ),
                      for (final reading in user.tarotHistory.take(4))
                        ListTile(
                          title: Text(reading.spreadTitle),
                          subtitle: Text(reading.localDate),
                          onTap: () => context.router.push(
                            TarotResultRoute(reading: reading),
                          ),
                          trailing: IconButton(
                            tooltip: 'Xóa bài Tarot',
                            icon: const Icon(Icons.delete_outline),
                            onPressed: () => _deleteReading(context, reading),
                          ),
                        ),
                      if (user.tarotHistory.length > 4)
                        TextButton(
                          onPressed: () => _showHistory(context),
                          child: const Text('Xem tất cả'),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Settings Section
                Text(
                  'Cài đặt',
                  style: LunaraTypography.displaySmall(fontSize: 21),
                ),
                const SizedBox(height: 10),
                LiquidGlassCard(
                  borderRadius: 24,
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _settingRow(
                        icon: Icons.language_rounded,
                        title: 'Ngôn ngữ',
                        trailing: Text(
                          'Tiếng Việt',
                          style: LunaraTypography.label(
                            color: LunaraColors.accentGold,
                          ),
                        ),
                      ),
                      const Divider(height: 22),
                      Row(
                        children: [
                          const Icon(
                            Icons.notifications_none_rounded,
                            color: LunaraColors.accentViolet,
                            size: 20,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Thông báo hằng ngày · 08:00',
                                  style: LunaraTypography.label(fontSize: 14),
                                ),
                                Text(
                                  'Thông điệp vũ trụ mỗi ban mai',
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
                            onChanged: (v) => context
                                .read<LunaraUserCubit>()
                                .setDailyReminder(v),
                          ),
                        ],
                      ),
                      const Divider(height: 22),
                      _settingRow(
                        icon: Icons.schedule,
                        title: 'Múi giờ',
                        onTap: () => _editTimeZone(context, user.timeZone),
                        trailing: Flexible(
                          child: Text(
                            user.timeZone,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                      const Divider(height: 22),
                      // Glass Quality 3-tier switcher: Full | Lite | Giảm
                      Text(
                        'Chế độ hiệu ứng kính',
                        style: LunaraTypography.label(fontSize: 14),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Tối ưu hiệu năng & độ mờ Liquid',
                        style: LunaraTypography.caption(fontSize: 11.5),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          _qualityButton(
                            context,
                            'Full',
                            GlassQuality.full,
                            glassQuality,
                          ),
                          const SizedBox(width: 8),
                          _qualityButton(
                            context,
                            'Lite',
                            GlassQuality.lite,
                            glassQuality,
                          ),
                          const SizedBox(width: 8),
                          _qualityButton(
                            context,
                            'Giảm',
                            GlassQuality.fallback,
                            glassQuality,
                          ),
                        ],
                      ),
                      const Divider(height: 22),
                      _settingRow(
                        icon: Icons.shield_outlined,
                        title: 'Quản lý & xóa dữ liệu',
                        onTap: () => _deleteAll(context),
                        trailing: const Icon(
                          Icons.chevron_right_rounded,
                          color: LunaraColors.textTertiary,
                        ),
                      ),
                      const Divider(height: 22),
                      _settingRow(
                        icon: Icons.help_outline_rounded,
                        title: 'Chính sách riêng tư & Liên hệ',
                        onTap: () =>
                            context.router.push(const PalmPrivacyRoute()),
                        trailing: const Icon(
                          Icons.chevron_right_rounded,
                          color: LunaraColors.textTertiary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Center(
                  child: Text(
                    'Lunara v2.4.0 · Soi sáng nội tâm của bạn',
                    style: LunaraTypography.caption(),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _editTimeZone(BuildContext context, String current) async {
    var draft = current;
    final selected = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Múi giờ'),
        content: TextFormField(
          initialValue: current,
          onChanged: (value) => draft = value,
          decoration: const InputDecoration(hintText: 'Asia/Ho_Chi_Minh'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Hủy'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, draft.trim()),
            child: const Text('Lưu'),
          ),
        ],
      ),
    );
    if (!context.mounted || selected == null) return;
    if (!LunaraClock.hasZone(selected)) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Múi giờ chưa hợp lệ.')));
      return;
    }
    context.read<LunaraUserCubit>().setTimeZone(selected);
  }

  Future<bool> _confirmDelete(BuildContext context, String title) async =>
      await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(title),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Hủy'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Xóa'),
            ),
          ],
        ),
      ) ==
      true;

  Future<void> _deleteReading(
    BuildContext context,
    TarotReadingRecord reading,
  ) async {
    if (await _confirmDelete(context, 'Xóa bài Tarot này?') &&
        context.mounted) {
      context.read<LunaraUserCubit>().deleteReading(reading);
    }
  }

  Future<void> _deleteAll(BuildContext context) async {
    if (!await _confirmDelete(
          context,
          'Xóa hồ sơ, tùy chọn và toàn bộ lịch sử trên thiết bị này?',
        ) ||
        !context.mounted) {
      return;
    }
    final user = context.read<LunaraUserCubit>();
    final horoscopes = context.read<HoroscopeCubit>();
    context.read<GlassQualityCubit>().setQuality(GlassQuality.full);
    await Future.wait([user.deleteAllUserData(), horoscopes.clear()]);
    if (context.mounted) {
      context.router.root.replaceAll([const OnboardingRoute()]);
    }
  }

  void _showHistory(BuildContext context) {
    final cubit = context.read<LunaraUserCubit>();
    showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      builder: (sheetContext) {
        return BlocBuilder<LunaraUserCubit, LunaraUserState>(
          bloc: cubit,
          builder: (_, state) {
            return ListView.builder(
              itemCount: state.tarotHistory.length,
              itemBuilder: (_, index) {
                final reading = state.tarotHistory[index];
                return ListTile(
                  title: Text(reading.spreadTitle),
                  subtitle: Text(reading.localDate),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    context.router.push(TarotResultRoute(reading: reading));
                  },
                  trailing: IconButton(
                    tooltip: 'Xóa bài Tarot',
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => _deleteReading(context, reading),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  Widget _settingRow({
    required IconData icon,
    required String title,
    required Widget trailing,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Row(
        children: [
          Icon(icon, color: LunaraColors.accentViolet, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(title, style: LunaraTypography.label(fontSize: 14)),
          ),
          trailing,
        ],
      ),
    );
  }

  Widget _qualityButton(
    BuildContext context,
    String label,
    GlassQuality target,
    GlassQuality current,
  ) {
    final active = target == current;
    return Expanded(
      child: GestureDetector(
        onTap: () => context.read<GlassQualityCubit>().setQuality(target),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            color: active
                ? LunaraColors.accentGold.withValues(alpha: 0.22)
                : Colors.white.withValues(alpha: 0.05),
            border: Border.all(
              color: active
                  ? LunaraColors.accentGold
                  : Colors.white.withValues(alpha: 0.14),
            ),
          ),
          child: Center(
            child: Text(
              label,
              style: LunaraTypography.label(
                fontSize: 13,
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
}
