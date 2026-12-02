import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rvc_mobile_application/app.dart';
import 'package:rvc_mobile_application/modules/lunara_data/lunara_catalog.dart';
import 'package:rvc_mobile_application/modules/lunara_data/lunara_content.dart';
import 'package:rx_shared_preferences/rx_shared_preferences.dart';

void main() {
  testWidgets(
    'Flutter app reopens a daily draw and saves a manually selected sign',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(390, 844);
      addTearDown(() {
        tester.view.resetDevicePixelRatio();
        tester.view.resetPhysicalSize();
      });
      final font = FontLoader('Roboto')
        ..addFont(rootBundle.load('assets/fonts/Roboto/Roboto-Regular.ttf'));
      await tester.runAsync(font.load);
      final raw = await tester.runAsync(
        () => rootBundle.loadString(catalogAsset),
      );
      LunaraCatalog.load(jsonDecode(raw!) as JsonObject);
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      Future<void> transitions() async {
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 750));
        await tester.pump();
      }

      Future<void> waitFor(Finder finder) async {
        for (var tick = 0; tick < 35 && finder.evaluate().isEmpty; tick++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
        expect(finder, findsWidgets);
      }

      await tester.pumpWidget(App(prefs: prefs));
      await waitFor(find.text('Bỏ qua'));
      await transitions();
      await tester.tap(find.text('Bỏ qua').first);
      await transitions();
      await tester.tap(find.text('Bỏ qua').first);
      await transitions();
      await tester.tap(find.text('Rút bài ngay'));
      await transitions();
      expect(find.textContaining('Đã chọn 0/1'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('tarot-card-0')));
      await tester.pump(const Duration(milliseconds: 500));
      await transitions();
      expect(find.text('Đã lưu vào lịch sử'), findsOneWidget);
      expect(tester.takeException(), isNull);

      final saved =
          jsonDecode(prefs.getString('lunara_user_state_v1')!) as JsonObject;
      final history = saved['tarotHistory'] as List;
      final stored = history.single as JsonObject;
      final card = LunaraCatalog.tarotById(
        (stored['cardIds'] as List).single as String,
      )!;
      expect(find.text('${card.nameEn} · ${card.nameVi}'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
      await tester.pumpWidget(App(prefs: prefs));
      await waitFor(find.text('Rút bài ngay'));
      await transitions();
      await tester.tap(find.text('Rút bài ngay'));
      await transitions();
      expect(find.text('${card.nameEn} · ${card.nameVi}'), findsOneWidget);
      final savedAgain =
          jsonDecode(prefs.getString('lunara_user_state_v1')!) as JsonObject;
      expect(savedAgain['tarotHistory'], history);

      await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded));
      await transitions();
      await tester.tap(find.text('Cung & Sao').last);
      await transitions();
      await tester.tap(find.text('Ma Kết').first);
      await transitions();
      final saveSign = find.text('Dùng cung này cho trang Hôm nay');
      await tester.ensureVisible(saveSign);
      await tester.tap(saveSign);
      await transitions();
      final savedSign =
          jsonDecode(prefs.getString('lunara_user_state_v1')!) as JsonObject;
      expect(savedSign['zodiacId'], 'capricorn');
      await tester.tap(find.text('Hôm nay').last);
      await transitions();
      expect(find.text('Cung Ma Kết'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.android,
      TargetPlatform.iOS,
    }),
  );
}
