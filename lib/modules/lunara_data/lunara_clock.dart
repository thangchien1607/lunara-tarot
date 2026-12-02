import 'package:timezone/data/latest.dart' as zones;
import 'package:timezone/timezone.dart' as tz;

import 'lunara_content.dart';

class LunaraClock {
  static const defaultZone = 'Asia/Ho_Chi_Minh';
  static final bool _ready = _initialize();

  static bool _initialize() {
    zones.initializeTimeZones();
    return true;
  }

  static bool hasZone(String name) =>
      _ready && tz.timeZoneDatabase.locations.containsKey(name);

  static String day(String zone, [DateTime? now]) {
    final location = tz.getLocation(hasZone(zone) ? zone : defaultZone);
    return localDateKey(tz.TZDateTime.from(now ?? DateTime.now(), location));
  }
}
