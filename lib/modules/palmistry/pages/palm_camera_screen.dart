import 'dart:io';
import 'dart:ui' as ui;

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/app/app_router.dart';
import '../../../shared/lunara/lunara_glass.dart';
import '../../../shared/lunara/lunara_painters.dart';

@RoutePage()
class PalmCameraScreen extends StatefulWidget {
  const PalmCameraScreen({super.key, this.handSide = 'Tay trái'});
  final String handSide;

  @override
  State<PalmCameraScreen> createState() => _PalmCameraScreenState();
}

class _PalmCameraScreenState extends State<PalmCameraScreen> {
  final _picker = ImagePicker();
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    if (Platform.isAndroid) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _pick();
      });
    }
  }

  Future<void> _pick([ImageSource? source]) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      XFile? file;
      if (source == null) {
        final lost = await _picker.retrieveLostData();
        if (lost.exception != null) throw lost.exception!;
        file = lost.files?.firstOrNull;
      } else {
        file = await _picker.pickImage(
          source: source,
          maxWidth: 1024,
          maxHeight: 1024,
          imageQuality: 85,
          requestFullMetadata: false,
        );
      }
      if (file == null || !mounted) return;
      final png = await _prepareImage(file);
      if (mounted) {
        await context.router.push(
          PalmAnalyzingRoute(handSide: widget.handSide, image: png),
        );
      }
    } on PlatformException catch (error) {
      if (mounted) {
        setState(
          () => _error = error.code.contains('denied')
              ? 'Quyền truy cập đã bị từ chối. Bạn có thể mở Cài đặt hoặc chọn nguồn ảnh khác.'
              : 'Không mở được máy ảnh hoặc thư viện. Vui lòng thử lại.',
        );
      }
    } catch (_) {
      if (mounted) {
        setState(
          () => _error =
              'Không đọc được ảnh này. Hãy chọn một ảnh rõ hơn hoặc chụp lại.',
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<Uint8List> _prepareImage(XFile file) async {
    if (await file.length() > 12 * 1024 * 1024) throw const FormatException();
    final buffer = await ui.ImmutableBuffer.fromUint8List(
      await file.readAsBytes(),
    );
    final codec = await ui.instantiateImageCodecWithSize(
      buffer,
      getTargetSize: (width, height) {
        if (width <= 1024 && height <= 1024) return const ui.TargetImageSize();
        return width > height
            ? const ui.TargetImageSize(width: 1024)
            : const ui.TargetImageSize(height: 1024);
      },
    );
    try {
      final frame = await codec.getNextFrame();
      try {
        final png = await frame.image.toByteData(
          format: ui.ImageByteFormat.png,
        );
        if (png == null || png.lengthInBytes > 4 * 1024 * 1024) {
          throw const FormatException();
        }
        return png.buffer.asUint8List(png.offsetInBytes, png.lengthInBytes);
      } finally {
        frame.image.dispose();
      }
    } finally {
      codec.dispose();
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: CosmicBackground(
      mood: CosmicMood.palmistryWarm,
      child: SafeArea(
        child: Column(
          children: [
            LunaraAppBar(title: 'Ảnh lòng bàn tay', subtitle: widget.handSide),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  const Center(child: PalmOverlayWidget(size: 210)),
                  const SizedBox(height: 18),
                  if (_error != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: Text(_error!),
                    ),
                  LiquidGlassPillButton(
                    label: 'Chụp ảnh',
                    leadingIcon: Icons.camera_alt_outlined,
                    onPressed: _busy ? null : () => _pick(ImageSource.camera),
                  ),
                  const SizedBox(height: 10),
                  LiquidGlassPillButton(
                    label: 'Chọn từ thư viện',
                    primary: false,
                    leadingIcon: Icons.photo_outlined,
                    onPressed: _busy ? null : () => _pick(ImageSource.gallery),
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
