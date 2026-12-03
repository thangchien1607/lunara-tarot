import 'dart:typed_data';

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../shared/lunara/lunara_glass.dart';
import '../../../shared/lunara/lunara_typography.dart';
import '../../lunara_data/lunara_api.dart';

@RoutePage()
class PalmAnalyzingScreen extends StatefulWidget {
  const PalmAnalyzingScreen({
    super.key,
    this.handSide = 'Tay trái',
    this.image,
  });
  final String handSide;
  final Uint8List? image;

  @override
  State<PalmAnalyzingScreen> createState() => _PalmAnalyzingScreenState();
}

class _PalmAnalyzingScreenState extends State<PalmAnalyzingScreen> {
  Map<String, PalmLine>? _reading;
  AiFailure? _failure;
  bool _busy = false;

  Future<void> _send() async {
    final image = widget.image;
    if (image == null || _busy) return;
    setState(() {
      _busy = true;
      _failure = null;
    });
    try {
      final result = await context.read<LunaraApi>().readPalm(
        widget.handSide == 'Tay phải' ? 'right' : 'left',
        image,
      );
      if (mounted) setState(() => _reading = result);
    } on AiFailure catch (error) {
      if (mounted) setState(() => _failure = error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final image = widget.image;
    final reading = _reading;
    return Scaffold(
      body: CosmicBackground(
        mood: CosmicMood.palmistryWarm,
        child: SafeArea(
          child: Column(
            children: [
              LunaraAppBar(
                title: reading == null ? 'Xem lại ảnh' : 'Kết quả chỉ tay',
                subtitle: widget.handSide,
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    if (image == null) const Text('Chưa có ảnh bàn tay.'),
                    if (image != null && reading == null) ...[
                      Image.memory(
                        image,
                        height: 230,
                        fit: BoxFit.contain,
                        errorBuilder: (_, _, _) =>
                            const Text('Không hiển thị được ảnh.'),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Khi bạn bấm gửi, máy chủ Lunara sẽ xử lý ảnh bằng AI để mô tả các đường nhìn thấy trên lòng bàn tay.',
                      ),
                      const SizedBox(height: 12),
                      if (_busy)
                        const Center(
                          child: CircularProgressIndicator(
                            semanticsLabel: 'Đang đọc ảnh',
                          ),
                        ),
                      if (_failure != null)
                        Text(
                          _failure!.message,
                          semanticsLabel: _failure!.message,
                        ),
                      if (!_busy && _failure?.retake != true)
                        LiquidGlassPillButton(
                          label: _failure == null
                              ? 'Gửi ảnh để AI đọc'
                              : 'Thử gửi lại',
                          onPressed: _send,
                        ),
                    ],
                    if (reading != null) ...[
                      for (final entry in palmLineNames.entries)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: LiquidGlassCard(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  entry.value,
                                  style: LunaraTypography.title(),
                                ),
                                if (reading[entry.key] case final line?) ...[
                                  Text(line.observation),
                                  const SizedBox(height: 8),
                                  Text(
                                    'Gợi ý chiêm nghiệm',
                                    style: LunaraTypography.caption(),
                                  ),
                                  Text(line.reflection),
                                ] else
                                  const Text('Ảnh chưa thể hiện rõ đường này.'),
                              ],
                            ),
                          ),
                        ),
                      const LunaraDisclaimer(),
                    ],
                    if (!_busy)
                      LiquidGlassPillButton(
                        label: 'Chọn ảnh khác',
                        primary: false,
                        onPressed: () => context.router.maybePop(),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
