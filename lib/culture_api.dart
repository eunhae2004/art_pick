import 'dart:convert';

import 'package:http/http.dart' as http;

class CultureApi {
  static const String serviceKey = String.fromEnvironment('TOUR_API_KEY');

  static Future<List<Map<String, dynamic>>> fetchEvents(String category) async {
    if (serviceKey.trim().isEmpty) {
      throw Exception('공공데이터 API 인증키를 설정해주세요.');
    }

    final decodedKey = Uri.decodeComponent(serviceKey.trim());

    final uri = Uri.https(
      'apis.data.go.kr',
      '/B551011/KorService2/areaBasedList2',
      {
        'serviceKey': decodedKey,
        'MobileOS': 'ETC',
        'MobileApp': 'ArtPick',
        '_type': 'json',
        'numOfRows': '100',
        'pageNo': '1',
        'arrange': 'A',
        'contentTypeId': category,
      },
    );

    final response = await http.get(uri).timeout(const Duration(seconds: 25));

    final body = utf8.decode(response.bodyBytes);

    dynamic data;

    try {
      data = jsonDecode(body);
    } catch (_) {
      throw Exception('API 응답 형식 오류 (${response.statusCode})');
    }

    final error = data['OpenAPI_ServiceResponse'];

    if (error != null) {
      final header = error['cmmMsgHeader'];

      throw Exception(
        header?['returnAuthMsg'] ?? header?['errMsg'] ?? 'API 인증 오류',
      );
    }

    if (response.statusCode != 200) {
      throw Exception('API 요청 실패: ${response.statusCode}');
    }

    final header = data['response']?['header'];

    if (header?['resultCode'] != '0000') {
      throw Exception(header?['resultMsg'] ?? 'API 응답 오류');
    }

    final items = data['response']?['body']?['items'];

    if (items is! Map || items['item'] == null) {
      return [];
    }

    final raw = items['item'];
    final list = raw is List ? raw : [raw];

    return list
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
  }
}
