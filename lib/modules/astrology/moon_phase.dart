import 'dart:math' as math;
import 'package:flutter/material.dart';

// Mean synodic cycle, measured from the new moon of 6 January 2000.
({String name, int illumination, double age}) moonPhase(DateTime instant) {
  const cycle = 29.53059;
  final elapsed = instant.toUtc().difference(DateTime.utc(2000, 1, 6, 18, 14));
  final age = (elapsed.inMilliseconds / Duration.millisecondsPerDay) % cycle;
  final fraction = age / cycle;
  const names = [
    'Trăng mới',
    'Trăng lưỡi liềm đầu tháng',
    'Thượng huyền',
    'Trăng khuyết đầu tháng',
    'Trăng tròn',
    'Trăng khuyết cuối tháng',
    'Hạ huyền',
    'Trăng lưỡi liềm cuối tháng',
  ];
  return (
    name: names[(fraction * 8).round() % 8],
    illumination: (50 * (1 - math.cos(2 * math.pi * fraction))).round(),
    age: age,
  );
}

void showMoonPhase(BuildContext context, DateTime instant) {
  final phase = moonPhase(instant);
  showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (_) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(phase.name, style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 12),
            Text(
              'Phần đĩa trăng được chiếu sáng ước tính ${phase.illumination}%.',
            ),
            Text(
              'Khoảng ${phase.age.toStringAsFixed(1)} ngày kể từ kỳ trăng mới, tính theo chu kỳ trung bình.',
            ),
          ],
        ),
      ),
    ),
  );
}
