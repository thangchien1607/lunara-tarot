import 'dart:convert';
import 'dart:io';

import 'package:rvc_mobile_application/modules/lunara_data/lunara_content.dart';

int run(int count, DailyHoroscope? Function(int) lookup) {
  var sum = 0;
  for (var index = 0; index < count; index++) {
    sum += lookup(index)?.date.codeUnitAt(9) ?? 0;
  }
  return sum;
}

double median(List<int> samples) {
  samples.sort();
  return samples[samples.length ~/ 2] / 1000;
}

void main() {
  final start = DateTime.utc(2005);
  final values = <String, JsonObject>{};
  for (var offset = 0; offset < 3650; offset += 2) {
    final date = localDateKey(start.add(Duration(days: offset)));
    values[date] = {
      'leo': {
        'sign': 'leo',
        'date': date,
        'locale': 'vi',
        'publishState': 'published',
        'message': 'Nội dung mẫu để đo cách tra cứu',
        'advice': '',
      },
    };
  }
  final index = HoroscopeIndex(values);
  final days = List.generate(
    5000,
    (i) => localDateKey(start.add(Duration(days: ((i * 53) % 1825) * 2 + 1))),
  );
  DailyHoroscope? scan(int index) {
    final date = days[index];
    JsonObject? latest;
    for (final entry in values.entries) {
      if (entry.key.compareTo(date) <= 0 &&
          (latest == null ||
              entry.key.compareTo(latest['date'] as String) > 0)) {
        latest = entry.value['leo'] as JsonObject;
      }
    }
    return latest == null ? null : DailyHoroscope.fromJson(latest);
  }

  DailyHoroscope? lookup(int query) => index.latest('leo', days[query]);
  for (var i = 0; i < days.length; i++) {
    if (scan(i)?.date != lookup(i)?.date) {
      throw StateError('Lookup mismatch at ${days[i]}');
    }
  }
  final baseline = <int>[];
  final optimized = <int>[];
  for (var sample = 0; sample < 7; sample++) {
    final watch = Stopwatch()..start();
    final old = run(days.length, scan);
    baseline.add(watch.elapsedMicroseconds);
    watch.reset();
    final now = run(days.length, lookup);
    optimized.add(watch.elapsedMicroseconds);
    if (old != now) throw StateError('Checksums differ');
  }
  final before = median(baseline);
  final after = median(optimized);
  stdout.writeln(
    const JsonEncoder.withIndent('  ').convert({
      'fallbackLookups': days.length,
      'publishedDays': values.length,
      'linearScanMs': before,
      'indexedMs': after,
      'speedup': before / after,
      'catalogBytes': File(catalogAsset).lengthSync(),
    }),
  );
}
