import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/app/app_router.dart';
import '../../../shared/lunara/lunara_colors.dart';
import '../../../shared/lunara/lunara_glass.dart';
import '../../../shared/lunara/lunara_painters.dart';
import '../../../shared/lunara/lunara_typography.dart';

/// 14 · Chỉ tay · Camera · Lunara
@RoutePage()
class PalmCameraScreen extends StatefulWidget {
  final String handSide;
  const PalmCameraScreen({super.key, this.handSide = 'Tay trái'});

  @override
  State<PalmCameraScreen> createState() => _PalmCameraScreenState();
}

class _PalmCameraScreenState extends State<PalmCameraScreen> {
  final ImagePicker _picker = ImagePicker();
  bool _flashOn = false;
  bool _picking = false;

  Future<void> _capture(ImageSource source) async {
    if (_picking) return;
    setState(() => _picking = true);
    try {
      final file = await _picker.pickImage(
        source: source,
        maxWidth: 1600,
        imageQuality: 85,
      );
      if (!mounted) return;
      if (file == null || file.path.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Vui lòng chọn hoặc chụp ảnh lòng bàn tay.')),
        );
        return;
      }
      context.router.push(
        PalmAnalyzingRoute(handSide: widget.handSide, imagePath: file.path),
      );
    } catch (_) {
      if (mounted) {
        context.router.push(PalmErrorRoute(handSide: widget.handSide));
      }
    } finally {
      if (mounted) setState(() => _picking = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: LunaraColors.bgVoid,
      body: CosmicBackground(
        mood: CosmicMood.palmistryWarm,
        child: SafeArea(
          child: Column(
            children: [
              LunaraAppBar(
                title: '${widget.handSide} · Sẵn sàng',
                subtitle: 'CHỤP RÕ LÒNG BÀN TAY',
                trailing: IconButton(
                  onPressed: () => setState(() => _flashOn = !_flashOn),
                  icon: Icon(
                    _flashOn ? Icons.flash_on_rounded : Icons.flash_off_rounded,
                    color: _flashOn
                        ? LunaraColors.accentGold
                        : LunaraColors.textSecondary,
                  ),
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: LunaraBadge(
                  text: '✨ Giữ yên · Ánh sáng đều — Sẵn sàng chụp',
                  color: LunaraColors.accentMint,
                ),
              ),
              const SizedBox(height: 14),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: LiquidGlassCard(
                    borderRadius: 32,
                    padding: const EdgeInsets.all(16),
                    borderColor: LunaraColors.accentGold.withValues(alpha: 0.45),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        const PalmOverlayWidget(size: 250, scanProgress: 0.45),
                        Positioned(
                          bottom: 8,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _stepChip('Chưa thấy', false),
                              const Text(' → ', style: TextStyle(color: Colors.white54)),
                              _stepChip('Đang căn', false),
                              const Text(' → ', style: TextStyle(color: Colors.white54)),
                              _stepChip('Đạt chuẩn', true),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 28),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _sideAction(
                      icon: Icons.photo_library_outlined,
                      label: 'Thư viện',
                      onTap: () => _capture(ImageSource.gallery),
                    ),
                    GestureDetector(
                      onTap: () => _capture(ImageSource.camera),
                      child: Container(
                        width: 78,
                        height: 78,
                        padding: const EdgeInsets.all(5),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: LunaraColors.accentGold, width: 2.5),
                          boxShadow: [
                            BoxShadow(
                              color: LunaraColors.accentGold.withValues(alpha: 0.35),
                              blurRadius: 24,
                            ),
                          ],
                        ),
                        child: Container(
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(
                              colors: [
                                LunaraColors.accentGoldLight,
                                LunaraColors.accentGold,
                              ],
                            ),
                          ),
                          child: const Icon(
                            Icons.camera_alt_rounded,
                            color: LunaraColors.textOnGold,
                            size: 30,
                          ),
                        ),
                      ),
                    ),
                    _sideAction(
                      icon: Icons.wb_sunny_outlined,
                      label: 'Trợ giúp',
                      onTap: () => context.router.push(
                        PalmErrorRoute(handSide: widget.handSide),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Hình ảnh được xử lý an toàn & không lưu tự động khi bật xóa',
                style: LunaraTypography.caption(),
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }

  Widget _stepChip(String text, bool active) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        color: active
            ? LunaraColors.accentMint.withValues(alpha: 0.22)
            : Colors.white.withValues(alpha: 0.06),
        border: Border.all(
          color: active ? LunaraColors.accentMint : Colors.white.withValues(alpha: 0.14),
        ),
      ),
      child: Text(
        text,
        style: LunaraTypography.caption(
          fontSize: 11,
          color: active ? LunaraColors.accentMint : LunaraColors.textTertiary,
          fontWeight: active ? FontWeight.w600 : FontWeight.w400,
        ),
      ),
    );
  }

  Widget _sideAction({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withValues(alpha: 0.08),
              border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
            ),
            child: Icon(icon, color: LunaraColors.textPrimary, size: 22),
          ),
          const SizedBox(height: 6),
          Text(label, style: LunaraTypography.caption(fontSize: 11)),
        ],
      ),
    );
  }
}
