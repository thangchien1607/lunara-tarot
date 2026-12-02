import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/app/app_router.dart';
import '../../../shared/lunara/lunara_colors.dart';
import '../../../shared/lunara/lunara_glass.dart';
import '../../../shared/lunara/lunara_painters.dart';
import '../../../shared/lunara/lunara_typography.dart';
import '../../lunara_data/lunara_user_cubit.dart';

/// 01 · Splash · Lunara
@RoutePage()
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _floatCtrl;
  Timer? _navTimer;

  @override
  void initState() {
    super.initState();
    _floatCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat(reverse: true);

    _navTimer = Timer(const Duration(milliseconds: 2200), _goNext);
  }

  void _goNext() {
    if (!mounted) return;
    final done = context.read<LunaraUserCubit>().state.onboardingDone;
    context.router.replace(done ? const MainRoute() : const OnboardingRoute());
  }

  @override
  void dispose() {
    _navTimer?.cancel();
    _floatCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: LunaraColors.bgVoid,
      body: GestureDetector(
        onTap: _goNext,
        child: CosmicBackground(
          child: SafeArea(
            child: Column(
              children: [
                const Spacer(),
                AnimatedBuilder(
                  animation: _floatCtrl,
                  builder: (context, child) {
                    return Transform.translate(
                      offset: Offset(0, -6 * _floatCtrl.value),
                      child: child,
                    );
                  },
                  child: const LunaraCrescentEmblem(size: 164),
                ),
                const SizedBox(height: 28),
                const LunaraBadge(text: 'LUNARA ASTROLOGY'),
                const SizedBox(height: 12),
                ShaderMask(
                  shaderCallback: (bounds) => const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.white,
                      Color(0xFFFAF7FF),
                      Color(0xFFD8CBFF),
                    ],
                  ).createShader(bounds),
                  child: Text(
                    'Lunara',
                    style: LunaraTypography.displayLarge(
                      fontSize: 48,
                      letterSpacing: 3.0,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Chỉ tay · Tarot · Cung hoàng đạo · Chòm sao',
                  textAlign: TextAlign.center,
                  style: LunaraTypography.body(
                    fontSize: 13.5,
                    color: LunaraColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 24,
                      height: 1,
                      color: LunaraColors.accentGold.withValues(alpha: 0.45),
                    ),
                    const SizedBox(width: 10),
                    Flexible(
                      child: Text(
                        'như một nghi thức nhỏ mỗi ngày',
                        textAlign: TextAlign.center,
                        style: LunaraTypography.serifItalic(
                          fontSize: 13.5,
                          color: LunaraColors.accentGold.withValues(
                            alpha: 0.85,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Container(
                      width: 24,
                      height: 1,
                      color: LunaraColors.accentGold.withValues(alpha: 0.45),
                    ),
                  ],
                ),
                const Spacer(),
                // Moon-phase sequence breathing indicator
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _moonDot(0.35, 9),
                    const SizedBox(width: 12),
                    _moonDot(0.60, 10),
                    const SizedBox(width: 12),
                    Container(
                      width: 14,
                      height: 14,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: const Color(0xFFFDF4D8),
                        boxShadow: [
                          BoxShadow(
                            color: LunaraColors.accentGold.withValues(
                              alpha: 0.85,
                            ),
                            blurRadius: 12,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    _moonDot(0.60, 10),
                    const SizedBox(width: 12),
                    _moonDot(0.35, 9),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  'Đang đánh thức bầu trời của bạn…',
                  style: LunaraTypography.caption(
                    fontSize: 12.5,
                    color: LunaraColors.textTertiary,
                  ),
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _moonDot(double alpha, double size) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withValues(alpha: alpha),
      ),
    );
  }
}
