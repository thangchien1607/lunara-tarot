import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:rvc_mobile_application/modules/lunara_data/lunara_api.dart';

void main() {
  test(
    'the Dart client uses the Python route and rejects an unrelated or future reading',
    () async {
      for (final (sign, date, locale, allowed) in [
        ('leo', '2026-12-01', 'vi', true),
        ('leo', '2026-11-30', 'vi', true),
        ('leo', '2026-12-02', 'vi', false),
        ('pisces', '2026-12-01', 'vi', false),
        ('leo', '2026-12-01', 'en', false),
      ]) {
        final api = LunaraApi(
          baseUrl: 'https://lunara.example/mobile',
          client: MockClient((request) async {
            expect(request.url.path, '/mobile/v1/horoscopes/daily');
            expect(request.url.queryParameters, {
              'sign': 'leo',
              'date': '2026-12-01',
              'locale': 'vi',
            });
            return http.Response.bytes(
              utf8.encode(
                jsonEncode({
                  'requestedDate': '2026-12-01',
                  'entry': {
                    'sign': sign,
                    'date': date,
                    'locale': locale,
                    'publishState': 'published',
                    'message': 'Nội dung tiếng Việt',
                    'advice': 'Chiêm nghiệm',
                  },
                }),
              ),
              200,
            );
          }),
        );
        final result = await api.horoscope('leo', '2026-12-01');
        expect(result != null, allowed);
        if (allowed) expect(result!.message, 'Nội dung tiếng Việt');
        api.close();
      }
    },
  );

  test('an unavailable API resolves without a remote reading', () async {
    final client = MockClient(
      (_) async => http.Response('Service unavailable', 503),
    );
    final api = LunaraApi(baseUrl: 'https://lunara.example', client: client);
    expect(await api.horoscope('leo', '2026-12-01'), isNull);
    api.close();
  });
}
