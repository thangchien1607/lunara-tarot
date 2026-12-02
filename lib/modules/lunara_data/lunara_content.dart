typedef JsonObject = Map<String, dynamic>;

const catalogAsset = 'assets/data/catalog.json';
const zodiacIds = [
  'capricorn',
  'aquarius',
  'pisces',
  'aries',
  'taurus',
  'gemini',
  'cancer',
  'leo',
  'virgo',
  'libra',
  'scorpio',
  'sagittarius',
];

bool isCalendarDate(int year, int month, int day) =>
    year >= 1900 &&
    year <= 2100 &&
    month >= 1 &&
    month <= 12 &&
    day >= 1 &&
    day <= DateTime.utc(year, month + 1, 0).day;

DateTime? parseLocalDate(String value) {
  if (!RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(value)) return null;
  final parts = value.split('-').map(int.parse).toList();
  return isCalendarDate(parts[0], parts[1], parts[2])
      ? DateTime.utc(parts[0], parts[1], parts[2])
      : null;
}

String localDateKey(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-'
    '${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

String tarotCardId(int index) {
  RangeError.checkValueInInterval(index, 0, 77, 'index');
  if (index < 22) return 'major_${index.toString().padLeft(2, '0')}';
  const suits = ['wands', 'cups', 'swords', 'pentacles'];
  final offset = index - 22;
  return '${suits[offset ~/ 14]}_${(offset % 14 + 1).toString().padLeft(2, '0')}';
}

String compatibilitySummary(String firstElement, String secondElement) =>
    firstElement == secondElement
    ? 'Hai cung chung nguyên tố. Hãy trò chuyện về những giá trị cả hai cùng trân trọng.'
    : 'Hai cung khác nguyên tố. Hãy chia sẻ cách mỗi người muốn được lắng nghe.';

class DailyHoroscope {
  const DailyHoroscope._(
    this.sign,
    this.date,
    this.locale,
    this.message,
    this.advice,
  );

  factory DailyHoroscope.fromJson(JsonObject json) {
    final sign = json['sign'];
    final date = json['date'];
    final locale = json['locale'];
    final message = json['message'];
    final advice = json['advice'];
    if (!zodiacIds.contains(sign) ||
        date is! String ||
        parseLocalDate(date) == null ||
        locale != 'vi' ||
        json['publishState'] != 'published' ||
        message is! String ||
        message.trim().isEmpty ||
        advice is! String) {
      throw const FormatException('Invalid published horoscope');
    }
    return DailyHoroscope._(
      sign as String,
      date,
      locale as String,
      message,
      advice,
    );
  }

  final String sign;
  final String date;
  final String locale;
  final String message;
  final String advice;

  JsonObject toJson() => {
    'sign': sign,
    'date': date,
    'locale': locale,
    'publishState': 'published',
    'message': message,
    'advice': advice,
  };
}

class HoroscopeIndex {
  HoroscopeIndex(JsonObject byDate) {
    for (final day in byDate.entries) {
      for (final entry in (day.value as JsonObject).entries) {
        final json = entry.value as JsonObject;
        if (json['publishState'] != 'published') continue;
        final reading = DailyHoroscope.fromJson(json);
        if (day.key != reading.date || entry.key != reading.sign) {
          throw const FormatException(
            'Horoscope index does not match its entry',
          );
        }
        (_bySign[reading.sign] ??= []).add(reading);
      }
    }
    for (final readings in _bySign.values) {
      readings.sort((left, right) => left.date.compareTo(right.date));
    }
  }

  final _bySign = <String, List<DailyHoroscope>>{};

  DailyHoroscope? latest(String sign, String date) {
    final readings = _bySign[sign];
    if (readings == null) return null;
    var low = 0;
    var high = readings.length;
    while (low < high) {
      final middle = (low + high) ~/ 2;
      if (readings[middle].date.compareTo(date) <= 0) {
        low = middle + 1;
      } else {
        high = middle;
      }
    }
    return low == 0 ? null : readings[low - 1];
  }
}
