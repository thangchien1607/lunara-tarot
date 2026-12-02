import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rx_shared_preferences/rx_shared_preferences.dart';
import 'package:uuid/uuid.dart';

import 'lunara_clock.dart';
import 'lunara_content.dart';
import 'lunara_user_state.dart';

export 'lunara_user_state.dart';

class LunaraUserCubit extends Cubit<LunaraUserState> {
  LunaraUserCubit({SharedPreferences? prefs})
    : _prefs = prefs,
      super(_read(prefs));

  static const _storageKey = 'lunara_user_state_v1';
  static const _legacyCoreKey = 'lunara_webview_core_v1';
  static const _legacyProfileKey = 'lunara_webview_bridge_state_v1';
  final SharedPreferences? _prefs;
  Future<void> _writes = Future.value();

  static JsonObject? _readObject(SharedPreferences? prefs, String key) {
    try {
      final raw = prefs?.getString(key);
      return raw == null ? null : jsonDecode(raw) as JsonObject;
    } on FormatException {
      return null;
    } on TypeError {
      return null;
    }
  }

  static LunaraUserState _read(SharedPreferences? prefs) {
    try {
      return LunaraUserState.fromJson(_readObject(prefs, _storageKey) ?? {});
    } on TypeError {
      return LunaraUserState();
    }
  }

  static Future<void> migrateLegacy(SharedPreferences prefs) async {
    final legacy = _readObject(prefs, _legacyCoreKey);
    final olderProfile = _readObject(prefs, _legacyProfileKey);
    if (legacy == null && olderProfile == null) return;
    if (_readObject(prefs, _storageKey)?['webMigrationDone'] != true) {
      final native = _read(prefs);
      final profile = legacy?['profile'] is JsonObject
          ? legacy!['profile'] as JsonObject
          : olderProfile ?? {};
      final settings = legacy?['settings'];
      final birth = profile['birth'] is JsonObject
          ? profile['birth'] as JsonObject
          : <String, dynamic>{};
      final date = parseLocalDate(
        profile['birthDate'] is String ? profile['birthDate'] as String : '',
      );
      final deleted = {...native.deletedDailyDates};
      final webDaily = <Object?>[];
      if (legacy?['dailyDraws'] case final JsonObject days) {
        final prefix = '${legacy?['identity'] ?? 'guest'}:';
        for (final day in days.entries) {
          if (!day.key.startsWith(prefix) || day.value is! JsonObject) continue;
          final key = day.key.substring(prefix.length);
          final value = day.value as JsonObject;
          if (parseLocalDate(key) == null) continue;
          if (value['deleted'] == true) {
            deleted.add(key);
          } else if (value['localDate'] == key && value['isDaily'] == true) {
            webDaily.add(value);
          }
        }
      }
      final legacyHistory = legacy?['tarotHistory'];
      final imported =
          readTarotHistory([
                if (legacyHistory is List) ...legacyHistory,
                ...webDaily,
                ...native.tarotHistory.map((record) => record.toJson()),
              ])
              .where(
                (reading) =>
                    !reading.isDaily || !deleted.contains(reading.localDate),
              )
              .toList()
            ..sort(
              (a, b) => (b.createdAt.isEmpty ? b.localDate : b.createdAt)
                  .compareTo(a.createdAt.isEmpty ? a.localDate : a.createdAt),
            );

      final interests = (profile['interests'] as List?)
          ?.whereType<int>()
          .where((index) => index >= 0 && index < interestOptions.length)
          .map((index) => interestOptions[index])
          .toList();
      final gender = profile['energyGender'];
      const genders = ['Nữ', 'Nam', 'Khác'];
      final useWebProfile =
          profile['onboardingDone'] == true || !native.onboardingDone;
      final merged = native.copyWith(
        name: useWebProfile && profile['name'] is String
            ? profile['name'] as String
            : null,
        birthDay: useWebProfile && date != null
            ? date.day.toString().padLeft(2, '0')
            : null,
        birthMonth: useWebProfile && date != null
            ? date.month.toString().padLeft(2, '0')
            : null,
        birthYear: useWebProfile && date != null ? date.year.toString() : null,
        birthTime: useWebProfile && birth['time'] is String
            ? birth['time'] as String
            : null,
        birthPlace: useWebProfile && birth['place'] is String
            ? birth['place'] as String
            : null,
        zodiacId: useWebProfile
            ? (zodiacIds.contains(profile['manualZodiacId'])
                  ? profile['manualZodiacId'] as String
                  : date == null
                  ? null
                  : computeZodiacId(date.day, date.month))
            : null,
        interests: useWebProfile && interests?.isNotEmpty == true
            ? interests
            : null,
        energyGender:
            useWebProfile &&
                gender is int &&
                gender >= 0 &&
                gender < genders.length
            ? genders[gender]
            : null,
        dailyReminder: useWebProfile && profile['dailyReminder'] is bool
            ? profile['dailyReminder'] as bool
            : null,
        autoDeletePalmPhoto:
            useWebProfile && profile['autoDeletePalmPhoto'] is bool
            ? profile['autoDeletePalmPhoto'] as bool
            : null,
        timeZone:
            useWebProfile &&
                profile['timeZone'] is String &&
                LunaraClock.hasZone(profile['timeZone'] as String)
            ? profile['timeZone'] as String
            : null,
        onboardingDone:
            native.onboardingDone || profile['onboardingDone'] == true,
        tarotHistory: imported,
        deletedDailyDates: deleted,
      );
      final oldQuality = settings is Map
          ? settings['quality']
          : profile['quality'];
      final quality = switch (oldQuality) {
        'Full' => 'full',
        'Lite' => 'lite',
        'Giảm' => 'fallback',
        _ => null,
      };
      if (quality != null && !prefs.containsKey('lunara_glass_quality')) {
        if (!await prefs.setString('lunara_glass_quality', quality)) return;
      }
      if (legacy?['horoscopeCache'] case final JsonObject cache) {
        for (final entry in cache.values.whereType<JsonObject>()) {
          try {
            final reading = DailyHoroscope.fromJson(entry);
            final key = 'lunara_horoscope_${reading.sign}';
            if (!prefs.containsKey(key) &&
                !await prefs.setString(key, jsonEncode(reading.toJson()))) {
              return;
            }
          } on FormatException {
            continue;
          }
        }
      }
      final saved = await prefs.setString(
        _storageKey,
        jsonEncode({...merged.toJson(), 'webMigrationDone': true}),
      );
      if (!saved) return;
    }
    await prefs.remove(_legacyCoreKey);
    await prefs.remove(_legacyProfileKey);
  }

  void _emitPersisted(LunaraUserState next) {
    if (next == state) return;
    emit(next);
    final prefs = _prefs;
    if (prefs == null) return;
    _writes = _writes
        .then<void>((_) async {
          if (!await prefs.setString(
            _storageKey,
            jsonEncode({...next.toJson(), 'webMigrationDone': true}),
          )) {
            debugPrint('Lunara could not persist user state');
          }
        })
        .catchError(
          (Object _) => debugPrint('Lunara could not persist user state'),
        );
  }

  @override
  Future<void> close() async {
    await _writes;
    await super.close();
  }

  static bool isValidCalendarDate(int year, int month, int day) =>
      isCalendarDate(year, month, day);

  bool updateBirthProfile({
    String? name,
    String? day,
    String? month,
    String? year,
    String? birthTime,
    bool? unknownBirthTime,
    String? birthPlace,
  }) {
    final nextDay = day ?? state.birthDay;
    final nextMonth = month ?? state.birthMonth;
    final nextYear = year ?? state.birthYear;
    final blank = nextDay.isEmpty && nextMonth.isEmpty && nextYear.isEmpty;
    final date = parseLocalDate(
      '$nextYear-${nextMonth.padLeft(2, '0')}-${nextDay.padLeft(2, '0')}',
    );
    if (!blank && date == null) return false;
    final changedDate =
        nextDay != state.birthDay ||
        nextMonth != state.birthMonth ||
        nextYear != state.birthYear;
    _emitPersisted(
      state.copyWith(
        name: name,
        birthDay: date == null ? '' : nextDay.padLeft(2, '0'),
        birthMonth: date == null ? '' : nextMonth.padLeft(2, '0'),
        birthYear: nextYear,
        birthTime: birthTime,
        unknownBirthTime: unknownBirthTime,
        birthPlace: birthPlace,
        zodiacId: changedDate && date != null
            ? computeZodiacId(date.day, date.month)
            : null,
      ),
    );
    return true;
  }

  void setManualZodiac(String sign) {
    if (zodiacIds.contains(sign)) {
      _emitPersisted(state.copyWith(zodiacId: sign));
    }
  }

  void setTimeZone(String zone) {
    if (LunaraClock.hasZone(zone)) {
      _emitPersisted(state.copyWith(timeZone: zone));
    }
  }

  String today([DateTime? now]) => LunaraClock.day(state.timeZone, now);

  void toggleInterest(String item) {
    final next = {...state.interests};
    if (!next.add(item) && next.length > 1) next.remove(item);
    _emitPersisted(state.copyWith(interests: next.toList()));
  }

  void setEnergyGender(String gender) =>
      _emitPersisted(state.copyWith(energyGender: gender));
  void setDailyReminder(bool value) =>
      _emitPersisted(state.copyWith(dailyReminder: value));
  void setAutoDeletePalmPhoto(bool value) =>
      _emitPersisted(state.copyWith(autoDeletePalmPhoto: value));
  void completeOnboarding() =>
      _emitPersisted(state.copyWith(onboardingDone: true));

  TarotReadingRecord? dailyReadingFor(String localDate) =>
      state.dailyReadings[localDate];

  TarotReadingRecord recordTarotReading({
    required String spreadId,
    required String spreadTitle,
    required List<int> cardIndices,
    required List<String> slotLabels,
    required String localDate,
    bool isDaily = false,
    String question = '',
    String? intentId,
    String contentVersion = '1.0.0',
  }) {
    if (isDaily) {
      final existing = dailyReadingFor(localDate);
      if (existing != null) return existing;
      if (state.deletedDailyDates.contains(localDate)) {
        throw StateError('Daily draw has been deleted');
      }
    }
    final id = 'tr_${localDate}_${intentId ?? const Uuid().v4()}';
    for (final reading in state.tarotHistory) {
      if (reading.id == id) return reading;
    }
    final reading = TarotReadingRecord(
      id: id,
      spreadId: spreadId,
      spreadTitle: spreadTitle,
      cardIndices: cardIndices,
      slotLabels: slotLabels,
      localDate: localDate,
      isDaily: isDaily,
      question: question,
      createdAt: DateTime.now().toUtc().toIso8601String(),
      contentVersion: contentVersion,
    );
    var recent = 0;
    final history = [
      reading,
      ...state.tarotHistory,
    ].where((entry) => entry.isDaily || ++recent <= 100).toList();
    _emitPersisted(state.copyWith(tarotHistory: history));
    return reading;
  }

  void deleteReading(TarotReadingRecord reading) {
    _emitPersisted(
      state.copyWith(
        tarotHistory: state.tarotHistory
            .where((entry) => entry.id != reading.id)
            .toList(),
        deletedDailyDates: {
          ...state.deletedDailyDates,
          if (reading.isDaily) reading.localDate,
        },
      ),
    );
  }

  Future<void> deleteAllUserData() async {
    _emitPersisted(LunaraUserState());
    await _writes;
    await _prefs?.remove(_legacyCoreKey);
    await _prefs?.remove(_legacyProfileKey);
  }

  static String computeZodiacId(int day, int month) {
    const lastDays = [19, 18, 20, 19, 20, 20, 22, 22, 22, 22, 21, 21];
    if (month < 1 || month > 12 || day < 1 || day > 31) return 'pisces';
    return zodiacIds[(month - (day <= lastDays[month - 1] ? 1 : 0)) % 12];
  }
}
