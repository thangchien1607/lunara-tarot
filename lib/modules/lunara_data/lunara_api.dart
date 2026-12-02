import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'lunara_content.dart';

class LunaraApi {
  LunaraApi({
    String baseUrl = const String.fromEnvironment('LUNARA_API_URL'),
    http.Client? client,
  }) : _baseUrl = _parseBaseUrl(baseUrl),
       _client = client;

  final Uri? _baseUrl;
  http.Client? _client;

  static Uri? _parseBaseUrl(String value) {
    final uri = Uri.tryParse(value);
    if (uri == null ||
        !uri.hasAuthority ||
        uri.userInfo.isNotEmpty ||
        uri.hasQuery ||
        uri.hasFragment) {
      return null;
    }
    if (uri.scheme == 'https') return uri;
    const release = bool.fromEnvironment('dart.vm.product');
    const localHosts = ['localhost', '127.0.0.1', '10.0.2.2', '::1'];
    return !release && uri.scheme == 'http' && localHosts.contains(uri.host)
        ? uri
        : null;
  }

  Future<DailyHoroscope?> horoscope(String sign, String day) async {
    final base = _baseUrl;
    if (base == null) return null;
    final path = [
      ...base.pathSegments.where((segment) => segment.isNotEmpty),
      'v1',
      'horoscopes',
      'daily',
    ];
    final uri = base.replace(
      pathSegments: path,
      queryParameters: {'sign': sign, 'date': day, 'locale': 'vi'},
    );
    try {
      final client = _client ??= http.Client();
      final response = await client
          .get(uri, headers: {'Accept': 'application/json'})
          .timeout(const Duration(seconds: 5));
      if (response.statusCode != 200 || response.bodyBytes.length > 32_768) {
        return null;
      }
      final json = jsonDecode(utf8.decode(response.bodyBytes)) as JsonObject;
      if (json['requestedDate'] != day || json['entry'] is! JsonObject) {
        return null;
      }
      final reading = DailyHoroscope.fromJson(json['entry'] as JsonObject);
      return reading.sign == sign && reading.date.compareTo(day) <= 0
          ? reading
          : null;
    } on TimeoutException {
      return null;
    } on http.ClientException {
      return null;
    } on FormatException {
      return null;
    } on TypeError {
      return null;
    }
  }

  void close() => _client?.close();
}
