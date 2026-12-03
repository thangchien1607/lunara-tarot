import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

import '../../../core/app/app_router.dart';
import '../../../shared/lunara/lunara_colors.dart';
import '../../../shared/lunara/lunara_glass.dart';
import '../../../shared/lunara/lunara_painters.dart';
import '../../../shared/lunara/lunara_typography.dart';

/// 02 · Giới thiệu 1 | 03 · Giới thiệu 2 | 04 · Giới thiệu 3
@RoutePage()
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _page = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _next() {
    if (_page < 2) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutCubic,
      );
    } else {
      context.router.replace(const ProfileBirthRoute());
    }
  }

  void _skip() {
    context.router.replace(const ProfileBirthRoute());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: LunaraColors.bgVoid,
      body: CosmicBackground(
        mood: _page == 1
            ? CosmicMood.palmistryWarm
            : CosmicMood.defaultCosmic,
        child: SafeArea(
          child: Column(
            children: [
              // Top bar: brand watermark + frosted "Bỏ qua"
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 7,
                          height: 7,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: LunaraColors.accentGold,
                            boxShadow: [
                              BoxShadow(
                                color: LunaraColors.accentGold,
                                blurRadius: 8,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'LUNARA',
                          style: LunaraTypography.displaySmall(
                            fontSize: 15,
                            color: LunaraColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    GestureDetector(
                      onTap: _skip,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(999),
                          color: Colors.white.withValues(alpha: 0.07),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.14),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Bỏ qua',
                              style: LunaraTypography.caption(
                                fontSize: 12.5,
                                color: LunaraColors.textSecondary,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(width: 4),
                            const Icon(
                              Icons.chevron_right_rounded,
                              size: 16,
                              color: LunaraColors.textTertiary,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // 3 Onboarding Pages (02, 03, 04)
              Expanded(
                child: PageView(
                  controller: _pageController,
                  onPageChanged: (i) => setState(() => _page = i),
                  children: [
                    _buildSlide1Tarot(),
                    _buildSlide2Palmistry(),
                    _buildSlide3Privacy(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Screen 02 · Giới thiệu 1
  Widget _buildSlide1Tarot() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
      child: Column(
        children: [
          Expanded(
            child: Center(
              child: Transform.rotate(
                angle: 0.05,
                child: const TarotCardVisual(
                  numeral: 'XVII',
                  titleEn: 'The Star',
                  titleVi: 'Ngôi Sao Hy Vọng',
                  width: 184,
                  height: 274,
                  selected: true,
                ),
              ),
            ),
          ),
          _buildBottomGlassCard(
            badge: 'Khởi đầu an yên',
            title: 'Mỗi ngày một thông điệp dành cho bạn',
            body:
                'Rút một lá Tarot buổi sáng, đọc năng lượng cung hoàng đạo và lắng nghe những gợi mở dịu dàng cho ngày mới.',
            ctaLabel: 'Tiếp tục',
          ),
        ],
      ),
    );
  }

  /// Screen 03 · Giới thiệu 2
  Widget _buildSlide2Palmistry() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
      child: Column(
        children: [
          Expanded(
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const LunaraBadge(
                    text: 'XEM CHỈ TAY',
                    color: LunaraColors.accentCyan,
                  ),
                  const SizedBox(height: 12),
                  const PalmOverlayWidget(
                    size: 210,
                    scanProgress: 0.52,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Tâm  •  Trí  •  Sinh  •  Vận mệnh',
                    style: LunaraTypography.caption(
                      color: LunaraColors.accentGold,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
          _buildBottomGlassCard(
            badge: 'Thuật xem tay cao cấp',
            title: 'Đọc những đường trên lòng bàn tay',
            body:
                'AI nhận diện tinh tế Tâm đạo, Trí đạo, Sinh đạo và Vận mệnh đạo chỉ qua một lần quét nhẹ nhàng.',
            ctaLabel: 'Tiếp tục',
          ),
        ],
      ),
    );
  }

  /// Screen 04 · Giới thiệu 3
  Widget _buildSlide3Privacy() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
      child: Column(
        children: [
          Expanded(
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const LunaraBadge(
                    text: 'QUYỀN RIÊNG TƯ',
                    color: LunaraColors.accentMint,
                  ),
                  const SizedBox(height: 22),
                  Container(
                    width: 156,
                    height: 156,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          LunaraColors.accentMint.withValues(alpha: 0.22),
                          LunaraColors.accentViolet.withValues(alpha: 0.14),
                          Colors.transparent,
                        ],
                      ),
                      border: Border.all(
                        color: LunaraColors.accentMint.withValues(alpha: 0.40),
                      ),
                    ),
                    child: const Icon(
                      Icons.verified_user_rounded,
                      size: 68,
                      color: LunaraColors.accentGold,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Wrap(
                    spacing: 10,
                    runSpacing: 8,
                    alignment: WrapAlignment.center,
                    children: const [
                      LiquidGlassChip(
                        label: 'Xem lại trước khi gửi',
                        selected: true,
                        accentColor: LunaraColors.accentMint,
                      ),
                      LiquidGlassChip(
                        label: '✨ Chỉ để giải trí',
                        selected: true,
                        accentColor: LunaraColors.accentGold,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          _buildBottomGlassCard(
            badge: 'Bảo mật & Minh bạch',
            title: 'Riêng tư và nhẹ nhàng',
            body:
                'Bạn chọn ảnh gửi cho máy chủ AI. Kết quả xem tay chỉ hiển thị trong phiên này và mang tính giải trí, chiêm nghiệm.',
            ctaLabel: 'Bắt đầu hành trình',
          ),
        ],
      ),
    );
  }

  Widget _buildBottomGlassCard({
    required String badge,
    required String title,
    required String body,
    required String ctaLabel,
  }) {
    return LiquidGlassCard(
      borderRadius: 28,
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          LunaraBadge(text: badge),
          const SizedBox(height: 14),
          Text(title, style: LunaraTypography.displayMedium(fontSize: 27)),
          const SizedBox(height: 10),
          Text(body, style: LunaraTypography.body(fontSize: 14)),
          const SizedBox(height: 18),
          // 3 Progress dots
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(3, (index) {
              final active = index == _page;
              return AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                margin: const EdgeInsets.symmetric(horizontal: 4),
                width: active ? 26 : 8,
                height: 8,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(999),
                  color: active
                      ? LunaraColors.accentGold
                      : Colors.white.withValues(alpha: 0.22),
                  boxShadow: active
                      ? [
                          BoxShadow(
                            color: LunaraColors.accentGold.withValues(alpha: 0.75),
                            blurRadius: 10,
                          ),
                        ]
                      : null,
                ),
              );
            }),
          ),
          const SizedBox(height: 18),
          LiquidGlassPillButton(
            label: ctaLabel,
            trailingIcon: Icons.arrow_forward_rounded,
            onPressed: _next,
          ),
        ],
      ),
    );
  }
}
