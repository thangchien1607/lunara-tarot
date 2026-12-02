import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/app/app_router.dart';
import '../../../shared/lunara/lunara_colors.dart';
import '../../../shared/lunara/lunara_glass.dart';
import '../../../shared/lunara/lunara_typography.dart';
import '../../lunara_data/lunara_catalog.dart';
import '../../lunara_data/lunara_user_cubit.dart';

/// 05 · Hồ sơ · Ngày sinh · Lunara
@RoutePage()
class ProfileBirthScreen extends StatefulWidget {
  const ProfileBirthScreen({super.key});

  @override
  State<ProfileBirthScreen> createState() => _ProfileBirthScreenState();
}

class _ProfileBirthScreenState extends State<ProfileBirthScreen> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _dayCtrl;
  late final TextEditingController _monthCtrl;
  late final TextEditingController _yearCtrl;
  late final TextEditingController _timeCtrl;
  late final TextEditingController _placeCtrl;
  bool _invalidDate = false;

  @override
  void initState() {
    super.initState();
    final u = context.read<LunaraUserCubit>().state;
    _nameCtrl = TextEditingController(text: u.name);
    _dayCtrl = TextEditingController(text: u.birthDay);
    _monthCtrl = TextEditingController(text: u.birthMonth);
    _yearCtrl = TextEditingController(text: u.birthYear);
    _timeCtrl = TextEditingController(text: u.birthTime);
    _placeCtrl = TextEditingController(text: u.birthPlace);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _dayCtrl.dispose();
    _monthCtrl.dispose();
    _yearCtrl.dispose();
    _timeCtrl.dispose();
    _placeCtrl.dispose();
    super.dispose();
  }

  bool _save() {
    final valid = context.read<LunaraUserCubit>().updateBirthProfile(
      name: _nameCtrl.text.trim(),
      day: _dayCtrl.text.trim(),
      month: _monthCtrl.text.trim(),
      year: _yearCtrl.text.trim(),
      birthTime: _timeCtrl.text.trim(),
      birthPlace: _placeCtrl.text.trim(),
    );
    if (_invalidDate != !valid) setState(() => _invalidDate = !valid);
    return valid;
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<LunaraUserCubit>().state;
    final day = int.tryParse(_dayCtrl.text);
    final month = int.tryParse(_monthCtrl.text);
    final year = int.tryParse(_yearCtrl.text);
    final sign =
        day != null &&
            month != null &&
            year != null &&
            LunaraUserCubit.isValidCalendarDate(year, month, day)
        ? LunaraUserCubit.computeZodiacId(day, month)
        : user.zodiacId;
    final zodiac = LunaraCatalog.zodiacById(sign);

    return Scaffold(
      backgroundColor: LunaraColors.bgVoid,
      body: CosmicBackground(
        child: SafeArea(
          child: Column(
            children: [
              // Step header
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const LunaraBadge(text: 'Bước 1/2'),
                    TextButton(
                      onPressed: () {
                        if (user.onboardingDone) {
                          context.router.maybePop();
                        } else {
                          context.read<LunaraUserCubit>().completeOnboarding();
                          context.router.replaceAll([const MainRoute()]);
                        }
                      },
                      child: Text(
                        'Bỏ qua',
                        style: LunaraTypography.label(
                          color: LunaraColors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(18, 6, 18, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'HỒ SƠ TINH TÚ',
                        style: LunaraTypography.caption(
                          letterSpacing: 2.0,
                          color: LunaraColors.accentGold,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Cho Lunara biết về bạn',
                        style: LunaraTypography.displayMedium(fontSize: 30),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Dùng để tính chính xác cung hoàng đạo và lá số của riêng bạn.',
                        style: LunaraTypography.body(fontSize: 14),
                      ),
                      const SizedBox(height: 20),

                      // Name field
                      LiquidGlassCard(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Tên gọi của bạn',
                              style: LunaraTypography.label(
                                fontSize: 13,
                                color: LunaraColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 8),
                            _glassTextField(
                              controller: _nameCtrl,
                              hint: 'Nhập tên của bạn',
                              onChanged: (_) =>
                                  setState(() => _invalidDate = false),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),

                      // Birth date + auto-detected zodiac
                      LiquidGlassCard(
                        padding: const EdgeInsets.all(16),
                        goldAccent: true,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Ngày sinh *',
                                  style: LunaraTypography.label(
                                    fontSize: 13,
                                    color: LunaraColors.textPrimary,
                                  ),
                                ),
                                Text(
                                  'Dương lịch',
                                  style: LunaraTypography.caption(
                                    color: LunaraColors.accentGold,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                Expanded(
                                  child: _glassTextField(
                                    controller: _dayCtrl,
                                    hint: '08',
                                    textAlign: TextAlign.center,
                                    keyboardType: TextInputType.number,
                                    onChanged: (_) =>
                                        setState(() => _invalidDate = false),
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                  ),
                                  child: Text(
                                    '/',
                                    style: LunaraTypography.title(),
                                  ),
                                ),
                                Expanded(
                                  child: _glassTextField(
                                    controller: _monthCtrl,
                                    hint: '03',
                                    textAlign: TextAlign.center,
                                    keyboardType: TextInputType.number,
                                    onChanged: (_) =>
                                        setState(() => _invalidDate = false),
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                  ),
                                  child: Text(
                                    '/',
                                    style: LunaraTypography.title(),
                                  ),
                                ),
                                Expanded(
                                  flex: 2,
                                  child: _glassTextField(
                                    controller: _yearCtrl,
                                    hint: '1999',
                                    textAlign: TextAlign.center,
                                    keyboardType: TextInputType.number,
                                    onChanged: (_) =>
                                        setState(() => _invalidDate = false),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            if (_invalidDate) ...[
                              Text(
                                'Ngày sinh không hợp lệ (vui lòng kiểm tra lại ngày/tháng).',
                                style: LunaraTypography.caption(
                                  color: LunaraColors.accentRose,
                                ),
                              ),
                              const SizedBox(height: 8),
                            ],
                            // Live zodiac detection pill
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(16),
                                color: LunaraColors.accentViolet.withValues(
                                  alpha: 0.14,
                                ),
                                border: Border.all(
                                  color: LunaraColors.accentViolet.withValues(
                                    alpha: 0.35,
                                  ),
                                ),
                              ),
                              child: Row(
                                children: [
                                  Text(
                                    sign.isEmpty ? '✦' : zodiac.symbol,
                                    style: const TextStyle(fontSize: 22),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          sign.isEmpty
                                              ? 'Chưa chọn cung'
                                              : '${zodiac.nameVi} • ${zodiac.dateRange}',
                                          style: LunaraTypography.label(
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        Text(
                                          sign.isEmpty
                                              ? 'Bạn có thể chọn cung sau'
                                              : 'Nguyên tố ${zodiac.element}',
                                          style: LunaraTypography.caption(
                                            color: LunaraColors.elementColor(
                                              zodiac.element,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),

                      // Optional birth time & place
                      LiquidGlassCard(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Giờ sinh (tùy chọn)',
                                  style: LunaraTypography.label(fontSize: 13),
                                ),
                                Text(
                                  'Để tính Cung Mọc',
                                  style: LunaraTypography.caption(
                                    color: LunaraColors.accentViolet,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            if (!user.unknownBirthTime)
                              _glassTextField(
                                controller: _timeCtrl,
                                hint: '21:15 · Tối',
                                onChanged: (_) =>
                                    setState(() => _invalidDate = false),
                              ),
                            CheckboxListTile(
                              contentPadding: EdgeInsets.zero,
                              dense: true,
                              activeColor: LunaraColors.accentGold,
                              checkColor: LunaraColors.textOnGold,
                              value: user.unknownBirthTime,
                              onChanged: (v) {
                                context
                                    .read<LunaraUserCubit>()
                                    .updateBirthProfile(
                                      unknownBirthTime: v ?? false,
                                    );
                              },
                              title: Text(
                                'Tôi không biết giờ sinh',
                                style: LunaraTypography.caption(
                                  fontSize: 13,
                                  color: LunaraColors.textSecondary,
                                ),
                              ),
                              controlAffinity: ListTileControlAffinity.leading,
                            ),
                            const Divider(height: 16),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Nơi sinh (tùy chọn)',
                                  style: LunaraTypography.label(fontSize: 13),
                                ),
                                Text(
                                  'Múi giờ & Tọa độ',
                                  style: LunaraTypography.caption(),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            _glassTextField(
                              controller: _placeCtrl,
                              hint: 'TP. Hồ Chí Minh',
                              onChanged: (_) =>
                                  setState(() => _invalidDate = false),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 22),

                      LiquidGlassPillButton(
                        label: user.onboardingDone ? 'Lưu hồ sơ' : 'Tiếp tục',
                        trailingIcon: Icons.arrow_forward_rounded,
                        onPressed: () {
                          if (!_save()) return;
                          if (user.onboardingDone) {
                            context.router.maybePop();
                          } else {
                            context.router.push(const ProfileInterestsRoute());
                          }
                        },
                      ),
                      const SizedBox(height: 12),
                      Center(
                        child: Text(
                          'Bạn có thể chỉnh sửa thông tin này bất cứ lúc nào trong mục Tôi.',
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

  Widget _glassTextField({
    required TextEditingController controller,
    required String hint,
    TextAlign textAlign = TextAlign.start,
    TextInputType? keyboardType,
    ValueChanged<String>? onChanged,
  }) {
    return TextField(
      controller: controller,
      textAlign: textAlign,
      keyboardType: keyboardType,
      onChanged: onChanged,
      style: LunaraTypography.label(fontSize: 15),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: LunaraTypography.body(
          fontSize: 14,
          color: LunaraColors.textTertiary,
        ),
        filled: true,
        fillColor: Colors.white.withValues(alpha: 0.06),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 12,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.14)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.14)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: LunaraColors.accentGold),
        ),
      ),
    );
  }
}
