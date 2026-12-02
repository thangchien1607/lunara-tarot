import 'package:equatable/equatable.dart';

import 'lunara_clock.dart';
import 'lunara_content.dart';

class TarotReadingRecord extends Equatable {
  TarotReadingRecord({
    required this.id,
    required this.spreadId,
    required this.spreadTitle,
    required List<int> cardIndices,
    required List<String> slotLabels,
    required this.localDate,
    this.isDaily = false,
    this.question = '',
    this.createdAt = '',
    this.contentVersion = '1.0.0',
  }) : cardIndices = List.unmodifiable(cardIndices),
       cardIds = List.unmodifiable(cardIndices.map(tarotCardId)),
       slotLabels = List.unmodifiable(slotLabels) {
    if (id.isEmpty ||
        parseLocalDate(localDate) == null ||
        cardIndices.isEmpty ||
        cardIndices.length != cardIndices.toSet().length ||
        cardIndices.length != slotLabels.length ||
        (isDaily && cardIndices.length != 1)) {
      throw const FormatException('Invalid Tarot reading');
    }
  }

  factory TarotReadingRecord.fromJson(JsonObject json) {
    final slots = (json['slots'] as List?)?.cast<JsonObject>();
    final indices =
        slots?.map((slot) => slot['cardIndex'] as int).toList() ??
        (json['cardIndices'] as List).cast<int>();
    final ids =
        slots?.map((slot) => slot['cardId']).toList() ??
        json['cardIds'] as List?;
    if (ids != null &&
        (indices.length != ids.length ||
            !indices.indexed.every(
              (entry) => tarotCardId(entry.$2) == ids[entry.$1],
            ))) {
      throw const FormatException('Tarot card IDs do not match their indices');
    }
    return TarotReadingRecord(
      id: json['id'],
      spreadId: json['spreadId'],
      spreadTitle: json['spreadTitle'],
      cardIndices: indices,
      slotLabels:
          slots?.map((slot) => slot['slotLabel'] as String).toList() ??
          (json['slotLabels'] as List).cast<String>(),
      localDate: json['localDate'],
      isDaily: json['isDaily'] == true,
      question: json['question'] as String? ?? '',
      createdAt: json['createdAt'] as String? ?? '',
      contentVersion: json['contentVersion'] as String? ?? '1.0.0',
    );
  }

  final String id,
      spreadId,
      spreadTitle,
      localDate,
      question,
      createdAt,
      contentVersion;
  final List<int> cardIndices;
  final List<String> cardIds, slotLabels;
  final bool isDaily;

  JsonObject toJson() => {
    'id': id,
    'spreadId': spreadId,
    'spreadTitle': spreadTitle,
    'localDate': localDate,
    'cardIndices': cardIndices,
    'cardIds': cardIds,
    'slotLabels': slotLabels,
    'isDaily': isDaily,
    'question': question,
    'createdAt': createdAt,
    'contentVersion': contentVersion,
  };

  @override
  List<Object?> get props => [
    id,
    spreadId,
    spreadTitle,
    localDate,
    cardIndices,
    slotLabels,
    isDaily,
    question,
    createdAt,
    contentVersion,
  ];
}

const interestOptions = ['Tình yêu', 'Sự nghiệp', 'Tiền bạc', 'Sức khỏe'];

class LunaraUserState extends Equatable {
  LunaraUserState({
    this.name = '',
    this.birthDay = '',
    this.birthMonth = '',
    this.birthYear = '',
    this.birthTime = '',
    this.unknownBirthTime = false,
    this.birthPlace = '',
    this.zodiacId = '',
    this.energyGender = 'Nữ',
    this.dailyReminder = true,
    this.reminderTime = '08:00',
    this.autoDeletePalmPhoto = true,
    this.onboardingDone = false,
    this.timeZone = LunaraClock.defaultZone,
    List<String> interests = const ['Tình yêu', 'Sự nghiệp'],
    List<TarotReadingRecord> tarotHistory = const [],
    Set<String> deletedDailyDates = const {},
  }) : interests = List.unmodifiable(interests.toSet()),
       tarotHistory = List.unmodifiable(tarotHistory),
       deletedDailyDates = Set.unmodifiable(deletedDailyDates),
       dailyReadings = Map.unmodifiable({
         for (final reading in tarotHistory.reversed)
           if (reading.isDaily &&
               !deletedDailyDates.contains(reading.localDate))
             reading.localDate: reading,
       });

  factory LunaraUserState.fromJson(JsonObject json) {
    final day = json['birthDay'] as String? ?? '';
    final month = json['birthMonth'] as String? ?? '';
    final year = json['birthYear'] as String? ?? '';
    final date = parseLocalDate(
      '$year-${month.padLeft(2, '0')}-${day.padLeft(2, '0')}',
    );
    final sign = json['zodiacId'];
    final zone = json['timeZone'] as String? ?? LunaraClock.defaultZone;
    final interests = (json['interests'] as List?)
        ?.whereType<String>()
        .toList();
    final history = readTarotHistory((json['tarotHistory'] as List?) ?? []);
    return LunaraUserState(
      name: json['name'] as String? ?? '',
      birthDay: date == null ? '' : day.padLeft(2, '0'),
      birthMonth: date == null ? '' : month.padLeft(2, '0'),
      birthYear: date == null ? '' : year,
      birthTime: json['birthTime'] as String? ?? '',
      unknownBirthTime: json['unknownBirthTime'] == true,
      birthPlace: json['birthPlace'] as String? ?? '',
      zodiacId: zodiacIds.contains(sign) ? sign as String : '',
      interests: interests?.isNotEmpty == true
          ? interests!
          : const ['Tình yêu', 'Sự nghiệp'],
      energyGender: json['energyGender'] as String? ?? 'Nữ',
      dailyReminder: json['dailyReminder'] != false,
      reminderTime: json['reminderTime'] as String? ?? '08:00',
      autoDeletePalmPhoto: json['autoDeletePalmPhoto'] != false,
      onboardingDone: json['onboardingDone'] == true,
      timeZone: LunaraClock.hasZone(zone) ? zone : LunaraClock.defaultZone,
      tarotHistory: history,
      deletedDailyDates: ((json['deletedDailyDates'] as List?) ?? [])
          .whereType<String>()
          .where((value) => parseLocalDate(value) != null)
          .toSet(),
    );
  }

  final String name,
      birthDay,
      birthMonth,
      birthYear,
      birthTime,
      birthPlace,
      zodiacId;
  final String energyGender, reminderTime, timeZone;
  final bool unknownBirthTime,
      dailyReminder,
      autoDeletePalmPhoto,
      onboardingDone;
  final List<String> interests;
  final List<TarotReadingRecord> tarotHistory;
  final Map<String, TarotReadingRecord> dailyReadings;
  final Set<String> deletedDailyDates;

  String get formattedBirthDate =>
      birthYear.isEmpty ? '' : '$birthDay/$birthMonth/$birthYear';

  LunaraUserState copyWith({
    String? name,
    String? birthDay,
    String? birthMonth,
    String? birthYear,
    String? birthTime,
    bool? unknownBirthTime,
    String? birthPlace,
    String? zodiacId,
    List<String>? interests,
    String? energyGender,
    bool? dailyReminder,
    bool? autoDeletePalmPhoto,
    bool? onboardingDone,
    String? timeZone,
    List<TarotReadingRecord>? tarotHistory,
    Set<String>? deletedDailyDates,
  }) => LunaraUserState(
    name: name ?? this.name,
    birthDay: birthDay ?? this.birthDay,
    birthMonth: birthMonth ?? this.birthMonth,
    birthYear: birthYear ?? this.birthYear,
    birthTime: birthTime ?? this.birthTime,
    unknownBirthTime: unknownBirthTime ?? this.unknownBirthTime,
    birthPlace: birthPlace ?? this.birthPlace,
    zodiacId: zodiacId ?? this.zodiacId,
    interests: interests ?? this.interests,
    energyGender: energyGender ?? this.energyGender,
    dailyReminder: dailyReminder ?? this.dailyReminder,
    reminderTime: reminderTime,
    autoDeletePalmPhoto: autoDeletePalmPhoto ?? this.autoDeletePalmPhoto,
    onboardingDone: onboardingDone ?? this.onboardingDone,
    timeZone: timeZone ?? this.timeZone,
    tarotHistory: tarotHistory ?? this.tarotHistory,
    deletedDailyDates: deletedDailyDates ?? this.deletedDailyDates,
  );

  JsonObject toJson() => {
    'name': name,
    'birthDay': birthDay,
    'birthMonth': birthMonth,
    'birthYear': birthYear,
    'birthTime': birthTime,
    'unknownBirthTime': unknownBirthTime,
    'birthPlace': birthPlace,
    'zodiacId': zodiacId,
    'interests': interests,
    'energyGender': energyGender,
    'dailyReminder': dailyReminder,
    'reminderTime': reminderTime,
    'autoDeletePalmPhoto': autoDeletePalmPhoto,
    'onboardingDone': onboardingDone,
    'timeZone': timeZone,
    'tarotHistory': tarotHistory.map((reading) => reading.toJson()).toList(),
    'deletedDailyDates': deletedDailyDates.toList(),
  };

  @override
  List<Object?> get props => [
    name,
    birthDay,
    birthMonth,
    birthYear,
    birthTime,
    unknownBirthTime,
    birthPlace,
    zodiacId,
    interests,
    energyGender,
    dailyReminder,
    reminderTime,
    autoDeletePalmPhoto,
    onboardingDone,
    timeZone,
    tarotHistory,
    deletedDailyDates,
  ];
}

List<TarotReadingRecord> readTarotHistory(Iterable<Object?> values) {
  final readings = <TarotReadingRecord>[];
  final seen = <TarotReadingRecord>{};
  final ids = <String>{};
  final days = <String>{};
  for (final value in values.whereType<JsonObject>()) {
    try {
      var reading = TarotReadingRecord.fromJson(value);
      if (!seen.add(reading) ||
          (reading.isDaily && !days.add(reading.localDate))) {
        continue;
      }
      if (!ids.add(reading.id)) {
        var suffix = 1;
        while (!ids.add('${reading.id}_legacy_$suffix')) {
          suffix++;
        }
        reading = TarotReadingRecord.fromJson({
          ...value,
          'id': '${reading.id}_legacy_$suffix',
        });
      }
      readings.add(reading);
    } on FormatException {
      continue;
    } on TypeError {
      continue;
    } on RangeError {
      continue;
    }
  }
  return readings;
}
