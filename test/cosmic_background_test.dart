import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rvc_mobile_application/shared/lunara/glass_quality_cubit.dart';
import 'package:rvc_mobile_application/shared/lunara/lunara_glass.dart';

void main() {
  testWidgets('the idle background settles at every glass quality', (
    tester,
  ) async {
    final quality = GlassQualityCubit();
    addTearDown(quality.close);
    await tester.pumpWidget(
      BlocProvider.value(
        value: quality,
        child: const Directionality(
          textDirection: TextDirection.ltr,
          child: CosmicBackground(child: SizedBox()),
        ),
      ),
    );
    for (final mode in GlassQuality.values) {
      quality.setQuality(mode);
      await tester.pump();
      await tester.pump();
      expect(tester.binding.hasScheduledFrame, isFalse, reason: mode.name);
    }
  });
}
