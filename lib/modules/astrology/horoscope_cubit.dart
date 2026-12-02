import 'dart:convert';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rx_shared_preferences/rx_shared_preferences.dart';

import '../lunara_data/lunara_api.dart';
import '../lunara_data/lunara_content.dart';

class HoroscopeCubit extends Cubit<Map<(String, String), DailyHoroscope>> {
  HoroscopeCubit(this._api, this._index, this._prefs) : super(const {});

  final LunaraApi _api;
  final HoroscopeIndex _index;
  final SharedPreferences? _prefs;
  final _requested = <(String, String)>{};
  int _revision = 0;

  Future<void> request(String sign, String day) async {
    final key = (sign, day);
    if (!_requested.add(key)) return;
    final revision = _revision;
    var best = _index.latest(sign, day);
    final stored = _cached(sign);
    if (stored != null &&
        stored.date.compareTo(day) <= 0 &&
        (best == null || stored.date.compareTo(best.date) >= 0)) {
      best = stored;
    }
    if (best != null) emit({...state, key: best});
    final remote = await _api.horoscope(sign, day);
    if (isClosed ||
        revision != _revision ||
        remote == null ||
        (best != null && best.date.compareTo(remote.date) > 0)) {
      return;
    }
    emit({...state, key: remote});
    final latest = _cached(sign);
    if (latest == null || latest.date.compareTo(remote.date) <= 0) {
      await _prefs?.setString(
        'lunara_horoscope_$sign',
        jsonEncode(remote.toJson()),
      );
    }
  }

  DailyHoroscope? _cached(String sign) {
    try {
      final raw = _prefs?.getString('lunara_horoscope_$sign');
      if (raw == null) return null;
      final entry = DailyHoroscope.fromJson(jsonDecode(raw) as JsonObject);
      return entry.sign == sign ? entry : null;
    } on FormatException {
      return null;
    } on TypeError {
      return null;
    }
  }

  Future<void> clear() async {
    _revision++;
    _requested.clear();
    emit(const {});
    final prefs = _prefs;
    if (prefs == null) return;
    await Future.wait(
      zodiacIds.map((sign) => prefs.remove('lunara_horoscope_$sign')),
    );
  }

  @override
  Future<void> close() {
    _api.close();
    return super.close();
  }
}
