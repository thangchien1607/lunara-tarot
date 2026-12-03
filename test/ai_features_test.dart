import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:rvc_mobile_application/modules/astrology/constellation_directory.dart';
import 'package:rvc_mobile_application/modules/astrology/moon_phase.dart';
import 'package:rvc_mobile_application/modules/chat/pages/chat_ai_screen.dart';
import 'package:rvc_mobile_application/modules/lunara_data/lunara_api.dart';
import 'package:rvc_mobile_application/modules/palmistry/pages/palm_analyzing_screen.dart';
import 'package:rvc_mobile_application/shared/lunara/glass_quality_cubit.dart';

void main() {
  Widget screen(LunaraApi api, Widget child) => RepositoryProvider.value(
    value: api,
    child: BlocProvider(create: (_) => GlassQualityCubit(),
      child: MaterialApp(home: TickerMode(enabled: false, child: child))),
  );

  testWidgets('palm photo requires consent and can retry a failed request', (
    tester,
  ) async {
    final image = base64Decode(
      'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+j2ZkAAAAASUVORK5CYII=',
    );
    var attempts = 0;
    final api = LunaraApi(
      baseUrl: 'https://test.invalid',
      client: MockClient((request) async {
        final body = jsonDecode(request.body);
        expect(request.url.path, '/v1/palm/readings');
        expect(body['hand'], 'right');
        expect(base64Decode(body['image']), image);
        if (++attempts == 1) return http.Response('{}', 503);
        return http.Response.bytes(
          utf8.encode(
            jsonEncode({
              'hand': 'right',
              'lines': {
                'heart': {
                  'observation': 'Nếp gấp cong.',
                  'reflection': 'Lắng nghe người khác.',
                },
              },
            }),
          ),
          200,
        );
      }),
    );
    addTearDown(api.close);
    await tester.pumpWidget(
      screen(api, PalmAnalyzingScreen(handSide: 'Tay phải', image: image)),
    );
    expect(attempts, 0);
    await tester.tap(find.text('Gửi ảnh để AI đọc'));
    await tester.pumpAndSettle();
    expect(find.textContaining('kiểm tra mô hình'), findsOneWidget);
    await tester.tap(find.text('Thử gửi lại'));
    await tester.pumpAndSettle();
    expect(find.text('Kết quả chỉ tay'), findsOneWidget);
    expect(find.text('Nếp gấp cong.'), findsOneWidget);
    expect(find.text('Lắng nghe người khác.'), findsOneWidget);
    expect(attempts, 2);
  });

  testWidgets(
    'chat retries the original draft and sends context for a follow-up',
    (tester) async {
      var calls = 0;
      final api = LunaraApi(
        baseUrl: 'https://test.invalid',
        client: MockClient((request) async {
          final turns = jsonDecode(request.body)['messages'] as List;
          expect(turns.first['content'], 'Lá The Star');
          if (++calls == 1) throw http.ClientException('offline');
          if (calls == 3) {
            expect(turns.map((m) => m['role']), ['user', 'assistant', 'user']);
            expect(turns.last['content'], 'Giải thích thêm');
          }
          return http.Response('{"reply":"The Star"}', 200);
        }),
      );
      addTearDown(api.close);
      await tester.pumpWidget(
        screen(api, const ChatAiScreen(initialTopic: 'Lá The Star')),
      );
      final send = find.byTooltip('Gửi tin nhắn');
      await tester.tap(send);
      await tester.pumpAndSettle();
      expect(find.text('Lá The Star'), findsOneWidget);
      await tester.tap(send);
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'Giải thích thêm');
      await tester.tap(send);
      await tester.pumpAndSettle();
      expect(calls, 3);
    },
  );

  test('moon phases wrap by lunation and report illumination', () {
    final epoch = DateTime.utc(2000, 1, 6, 18, 14);
    expect(moonPhase(epoch).illumination, 0);
    expect(moonPhase(epoch.add(const Duration(days: 15))).name, 'Trăng tròn');
    expect(
      moonPhase(epoch.subtract(const Duration(days: 1))).age,
      greaterThan(28),
    );
    expect(constellationNames.toSet(), hasLength(88));
  });

  testWidgets(
    'constellation search matches Vietnamese names and opens articles',
    (tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: ConstellationDirectory())),
      );
      await tester.enterText(find.byType(TextField), 'thiên hậu');
      await tester.pump();
      await tester.tap(find.text('Cassiopeia'));
      await tester.pumpAndSettle();
      expect(find.textContaining('chữ W'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'zzzz');
      await tester.pump();
      expect(find.text('Không tìm thấy chòm sao.'), findsOneWidget);
    },
  );
}
