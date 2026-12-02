import 'dart:convert';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:rvc_mobile_application/modules/lunara_data/lunara_clock.dart';
import 'package:rvc_mobile_application/modules/lunara_data/lunara_content.dart';
import 'package:rvc_mobile_application/modules/lunara_data/lunara_user_cubit.dart';
import 'package:rvc_mobile_application/modules/tarot/tarot_draw_session.dart';
import 'package:rx_shared_preferences/rx_shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('calendar boundaries agree with Gregorian normalization', () {
    for (var year = 1900; year <= 2100; year++) {
      for (var month = 1; month <= 12; month++) {
        for (var day = 1; day <= 31; day++) {
          expect(
            LunaraUserCubit.isValidCalendarDate(year, month, day),
            DateTime.utc(year, month, day).month == month,
            reason: '$year-$month-$day',
          );
        }
      }
    }
  });

  test('profile and daily draw survive restart and bounded history', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    var cubit = LunaraUserCubit(prefs: prefs);
    expect(cubit.updateBirthProfile(day: '31', month: '02'), isFalse);
    cubit.completeOnboarding();
    expect(() => cubit.state.interests.clear(), throwsUnsupportedError);

    const date = '2026-12-01';
    final records = <String>{};
    final daily = cubit.recordTarotReading(
      spreadId: 'yes_no',
      spreadTitle: 'Lá bài hôm nay',
      cardIndices: [5],
      slotLabels: ['Thông điệp'],
      localDate: date,
      isDaily: true,
    );
    records.add(daily.id);
    for (var index = 0; index < 120; index++) {
      if (index % 20 == 0) {
        await cubit.close();
        cubit = LunaraUserCubit(prefs: prefs);
      }
      final next = cubit.recordTarotReading(
        spreadId: 'yes_no',
        spreadTitle: 'Có / Không',
        cardIndices: [index % 78],
        slotLabels: ['Thông điệp'],
        localDate: date,
      );
      expect(records.add(next.id), isTrue);
    }
    expect(cubit.state.onboardingDone, isTrue);
    expect(cubit.dailyReadingFor(date)?.id, daily.id);
    expect(cubit.state.tarotHistory.length, 101);
    await cubit.close();
  });

  test(
    'zodiac cutoffs partition every leap-year date and both zone dates roll over',
    () {
      const cutoffs = [19, 18, 20, 19, 20, 20, 22, 22, 22, 22, 21, 21];
      for (var offset = 0; offset < 366; offset++) {
        final date = DateTime.utc(2000, 1, 1 + offset);
        final previous = date.month - 1;
        final expected = date.day > cutoffs[previous]
            ? (previous + 1) % 12
            : previous;
        expect(
          LunaraUserCubit.computeZodiacId(date.day, date.month),
          zodiacIds[expected],
        );
      }
      final rollover = DateTime.utc(2026, 12, 1, 17);
      expect(LunaraClock.day('Asia/Ho_Chi_Minh', rollover), '2026-12-02');
      expect(LunaraClock.day('America/Los_Angeles', rollover), '2026-12-01');
    },
  );

  test(
    'positions determine distinct cards in selection order for seeded decks',
    () {
      for (var seed = 0; seed < 500; seed++) {
        final session = TarotDrawSession(3, Random(seed));
        final oracle = List.generate(78, (index) => index)
          ..shuffle(Random(seed));
        final positions = List.generate(78, (index) => index)
          ..shuffle(Random(seed + 1));
        expect(session.select(-1), isFalse);
        expect(session.select(78), isFalse);
        expect(session.finish, throwsStateError);
        for (final position in positions.take(3)) {
          expect(session.select(position), isTrue);
          expect(session.select(position), isFalse);
        }
        expect(
          session.finish(),
          positions.take(3).map((index) => oracle[index]).toList(),
        );
        expect(session.finish().toSet().length, 3);
        expect(session.select(positions[3]), isFalse);
      }
    },
  );

  test(
    'migration imports a bridge snapshot once, preserves both histories and respects deleted days',
    () async {
      const day = '2026-12-01';
      final web = {
        'id': 'legacy',
        'spreadId': 'yes_no',
        'spreadTitle': 'Lá bài hôm nay',
        'localDate': day,
        'isDaily': true,
        'question': 'Câu hỏi đã lưu',
        'contentVersion': '1.0.0',
        'slots': [
          {'cardIndex': 17, 'cardId': 'major_17', 'slotLabel': 'Thông điệp'},
        ],
      };
      SharedPreferences.setMockInitialValues({
        'lunara_user_state_v1': jsonEncode({
          'tarotHistory': [
            {
              'id': 'older',
              'spreadId': 'yes_no',
              'spreadTitle': 'Trải bài cũ',
              'localDate': day,
              'cardIndices': [2],
              'slotLabels': ['Thông điệp'],
            },
          ],
        }),
        'lunara_webview_core_v1': jsonEncode({
          'identity': 'guest',
          'profile': {
            'name': 'An',
            'onboardingDone': true,
            'birthDate': '2000-02-29',
            'manualZodiacId': 'leo',
            'interests': [0, 2, 2],
            'timeZone': 'America/Los_Angeles',
          },
          'settings': {'quality': 'Giảm'},
          'tarotHistory': [
            web,
            {'id': 'corrupt'},
          ],
          'dailyDraws': {
            'guest:$day': web,
            'guest:2026-12-02': {'deleted': true},
          },
        }),
      });
      final prefs = await SharedPreferences.getInstance();
      await LunaraUserCubit.migrateLegacy(prefs);
      await LunaraUserCubit.migrateLegacy(prefs);
      final cubit = LunaraUserCubit(prefs: prefs);
      expect(cubit.state.name, 'An');
      expect(cubit.state.zodiacId, 'leo');
      expect(cubit.state.formattedBirthDate, '29/02/2000');
      expect(cubit.state.interests, ['Tình yêu', 'Tiền bạc']);
      expect(cubit.state.timeZone, 'America/Los_Angeles');
      expect(prefs.getString('lunara_glass_quality'), 'fallback');
      expect(prefs.containsKey('lunara_webview_core_v1'), isFalse);
      expect(cubit.state.tarotHistory, hasLength(2));
      final migrated = cubit.dailyReadingFor(day)!;
      expect(migrated.cardIds, ['major_17']);
      expect(migrated.question, 'Câu hỏi đã lưu');
      expect(cubit.state.deletedDailyDates, contains('2026-12-02'));
      expect(
        cubit.recordTarotReading(
          spreadId: 'yes_no',
          spreadTitle: 'Khác',
          cardIndices: [0],
          slotLabels: ['Thông điệp'],
          localDate: day,
          isDaily: true,
        ),
        same(migrated),
      );
      cubit.deleteReading(migrated);
      expect(cubit.dailyReadingFor(day), isNull);
      expect(cubit.state.tarotHistory, hasLength(1));
      await cubit.close();
      final restarted = LunaraUserCubit(prefs: prefs);
      expect(
        restarted.state.deletedDailyDates,
        containsAll([day, '2026-12-02']),
      );
      await restarted.deleteAllUserData();
      expect(restarted.state.tarotHistory, isEmpty);
      await restarted.close();
    },
  );

  test('older readings with colliding IDs remain distinguishable', () {
    final base = {
      'id': 'old',
      'spreadId': 'yes_no',
      'spreadTitle': 'Cũ',
      'localDate': '2026-12-01',
      'cardIndices': [0],
      'slotLabels': ['Thông điệp'],
    };
    final rows = readTarotHistory([
      base,
      {
        ...base,
        'cardIndices': [1],
      },
      base,
    ]);
    expect(rows.map((row) => row.id), ['old', 'old_legacy_1']);
    expect(rows.map((row) => row.cardIds.single), ['major_00', 'major_01']);
  });

  test(
    'a completed intent is idempotent and separate intents keep independent readings',
    () async {
      final cubit = LunaraUserCubit();
      TarotReadingRecord record(String intent) => cubit.recordTarotReading(
        spreadId: 'love_3',
        spreadTitle: 'Tình yêu',
        cardIndices: [22, 17, 3],
        slotLabels: ['1', '2', '3'],
        localDate: '2026-12-01',
        intentId: intent,
      );
      final first = record('a');
      expect(record('a'), same(first));
      expect(record('b').id, isNot(first.id));
      expect(cubit.state.dailyReadings, isEmpty);
      expect(cubit.state.tarotHistory, hasLength(2));
      await cubit.close();
    },
  );

  test(
    'fallback reads the latest eligible copy, and compatibility is symmetric',
    () {
      JsonObject reading(
        String day, {
        String status = 'published',
        String sign = 'leo',
      }) => {
        'sign': sign,
        'date': day,
        'locale': 'vi',
        'publishState': status,
        'message': 'Mẫu',
        'advice': '',
      };
      final index = HoroscopeIndex({
        '2026-12-01': {'leo': reading('2026-12-01')},
        '2026-12-02': {'leo': reading('2026-12-02', status: 'draft')},
        '2026-12-03': {
          'leo': reading('2026-12-03'),
          'cancer': reading('2026-12-03', sign: 'cancer'),
        },
      });
      expect(index.latest('leo', '2026-12-02')?.date, '2026-12-01');
      expect(index.latest('leo', '2026-11-30'), isNull);
      expect(index.latest('cancer', '2026-12-02'), isNull);
      const elements = ['Lửa', 'Đất', 'Khí', 'Nước'];
      for (final first in elements) {
        for (final second in elements) {
          expect(
            compatibilitySummary(first, second),
            compatibilitySummary(second, first),
          );
        }
      }
    },
  );
}
