import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kDebugMode;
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

  factory LunaraApi.forAi() {
    const configured = String.fromEnvironment('LUNARA_API_URL');
    if (configured.isNotEmpty || !kDebugMode) return LunaraApi();
    final host = defaultTargetPlatform == TargetPlatform.android
        ? '10.0.2.2'
        : '127.0.0.1';
    return LunaraApi(baseUrl: 'http://$host:8000');
  }

  Future<JsonObject> _postAi(String path, JsonObject body) async {
    final base = _baseUrl;
    if (base == null) {
      throw const AiFailure('Bản ứng dụng này chưa cấu hình máy chủ AI.');
    }
    final uri = base.replace(
      pathSegments: [
        ...base.pathSegments.where((part) => part.isNotEmpty),
        ...path.split('/'),
      ],
    );
    final client = _client ??= http.Client();
    try {
      final response = await client
          .post(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: utf8.encode(jsonEncode(body)),
          )
          .timeout(const Duration(seconds: 130));
      if (response.bodyBytes.length > 65536) throw const FormatException();
      if (response.statusCode == 429) {
        throw const AiFailure('Máy chủ đang bận. Vui lòng thử lại sau.');
      }
      if (response.statusCode == 503) {
        throw const AiFailure(
          'Máy chủ chưa sẵn sàng. Hãy kiểm tra mô hình Ollama rồi thử lại.',
        );
      }
      if (response.statusCode == 422) {
        final json = jsonDecode(utf8.decode(response.bodyBytes));
        final hint = json is JsonObject ? json['hint'] : null;
        throw AiFailure(
          hint is String && hint.isNotEmpty
              ? hint
              : 'Hãy chọn ảnh lòng bàn tay rõ hơn.',
          retake: true,
        );
      }
      if (response.statusCode != 200) {
        throw const AiFailure(
          'Máy chủ không thể xử lý yêu cầu. Vui lòng thử lại.',
        );
      }
      final data = jsonDecode(utf8.decode(response.bodyBytes));
      if (data is! JsonObject) throw const FormatException();
      return data;
    } on TimeoutException {
      throw const AiFailure('Máy chủ phản hồi quá lâu. Vui lòng thử lại.');
    } on http.ClientException {
      throw const AiFailure(
        'Không kết nối được máy chủ Lunara. Kiểm tra kết nối rồi thử lại.',
      );
    } on FormatException {
      throw const AiFailure(
        'Máy chủ gửi kết quả không hợp lệ. Vui lòng thử lại.',
      );
    }
  }

  Future<Map<String, PalmLine>> readPalm(String hand, Uint8List png) async {
    final result = await _postAi('v1/palm/readings', {
      'hand': hand,
      'image': base64Encode(png),
    });
    final lines = result['lines'];
    if (result['hand'] != hand || lines is! JsonObject || lines.isEmpty) {
      throw const AiFailure('Kết quả chỉ tay không hợp lệ.');
    }
    final reading = <String, PalmLine>{};
    for (final entry in lines.entries) {
      final row = entry.value;
      if (!palmLineNames.containsKey(entry.key) ||
          row is! JsonObject ||
          row['observation'] is! String ||
          row['reflection'] is! String ||
          (row['observation'] as String).trim().isEmpty ||
          (row['reflection'] as String).trim().isEmpty) {
        throw const AiFailure('Kết quả chỉ tay không hợp lệ.');
      }
      reading[entry.key] = (
        observation: row['observation'] as String,
        reflection: row['reflection'] as String,
      );
    }
    return reading;
  }

  Future<String> chat(List<Map<String, String>> messages) async {
    final data = await _postAi('v1/chat/messages', {'messages': messages});
    final reply = data['reply'];
    if (reply is! String || reply.trim().isEmpty || reply.length > 4000) {
      throw const AiFailure('Phản hồi trò chuyện không hợp lệ.');
    }
    return reply.trim();
  }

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

typedef PalmLine = ({String observation, String reflection});

const palmLineNames = {
  'heart': 'Tâm đạo',
  'head': 'Trí đạo',
  'life': 'Sinh đạo',
  'fate': 'Vận mệnh',
};

class AiFailure implements Exception {
  const AiFailure(this.message, {this.retake = false});
  final String message;
  final bool retake;
}
