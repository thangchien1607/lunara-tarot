import 'dart:ui';

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../common/constants/constants.dart';
import '../../../core/app/app_router.dart';
import '../../../shared/lunara/glass_quality_cubit.dart';
import '../../../shared/lunara/lunara_colors.dart';
import '../../../shared/lunara/lunara_typography.dart';

/// Main 5-tab shell with Floating Liquid Glass Bottom Navigation Bar:
/// Hôm nay · Tarot · Chỉ tay · Cung & Sao · Tôi
@RoutePage()
class MainScreen extends StatelessWidget {
  const MainScreen({super.key});

  static const _tabs = [
    (AppConstants.titleHome, Icons.wb_twilight_rounded),
    (AppConstants.titleTarot, Icons.style_rounded),
    (AppConstants.titlePalmistry, Icons.back_hand_rounded),
    (AppConstants.titleAstrology, Icons.auto_awesome_rounded),
    (AppConstants.titleProfile, Icons.person_outline_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    final keyboardVisible = MediaQuery.viewInsetsOf(context).bottom > 0;
    return AutoTabsScaffold(
      extendBody: true,
      backgroundColor: LunaraColors.bgVoid,
      routes: const [
        HomeRoute(),
        TarotSpreadsRoute(),
        PalmSelectRoute(),
        AstrologyHubRoute(),
        ProfileRoute(),
      ],
      bottomNavigationBuilder: (_, tabsRouter) => keyboardVisible
          ? const SizedBox.shrink()
          : _LiquidGlassBottomNav(tabsRouter: tabsRouter),
    );
  }
}

class _LiquidGlassBottomNav extends StatelessWidget {
  final TabsRouter tabsRouter;
  const _LiquidGlassBottomNav({required this.tabsRouter});

  @override
  Widget build(BuildContext context) {
    final quality = context.watch<GlassQualityCubit>().state;
    final isFallback = quality == GlassQuality.fallback;
    final blur = switch (quality) {
      GlassQuality.full => 28.0,
      GlassQuality.lite => 14.0,
      GlassQuality.fallback => 0.0,
    };

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(30),
          child: blur > 0
              ? BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
                  child: _buildBar(isFallback),
                )
              : _buildBar(isFallback),
        ),
      ),
    );
  }

  Widget _buildBar(bool isFallback) {
    return Container(
      height: 68,
      padding: const EdgeInsets.symmetric(horizontal: 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        color: isFallback
            ? const Color(0xF017122B)
            : LunaraColors.bgMidnight.withValues(alpha: 0.72),
        border: Border.all(
          color: Colors.white.withValues(alpha: isFallback ? 0.22 : 0.16),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.50),
            blurRadius: 28,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(MainScreen._tabs.length, (index) {
          final (label, icon) = MainScreen._tabs[index];
          final active = tabsRouter.activeIndex == index;

          return Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => tabsRouter.setActiveIndex(index),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 2),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(22),
                  color: active
                      ? LunaraColors.accentGold.withValues(alpha: 0.16)
                      : Colors.transparent,
                  border: active
                      ? Border.all(
                          color: LunaraColors.accentGold.withValues(alpha: 0.35),
                        )
                      : null,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      icon,
                      size: 21,
                      color: active
                          ? LunaraColors.accentGold
                          : LunaraColors.textTertiary,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: LunaraTypography.caption(
                        fontSize: 10.5,
                        fontWeight: active ? FontWeight.w600 : FontWeight.w400,
                        color: active
                            ? LunaraColors.accentGold
                            : LunaraColors.textTertiary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}
