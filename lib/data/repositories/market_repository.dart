import 'dart:async';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../models/market.dart';
import 'firestore_helpers.dart';

/// Lấy giá vàng (vang.today) và tỷ giá (Vietcombank) qua Internet.
/// Kết quả được giữ 5 phút để không gọi lại liên tục
/// (Vietcombank yêu cầu tối đa 1 lần mỗi 5 phút).
class MarketRepository {
  MarketRepository({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;
  static const _ttl = Duration(minutes: 5);
  static const _goldUrl = 'https://www.vang.today/api/prices';
  static const _ratesUrl =
      'https://portal.vietcombank.com.vn/Usercontrols/TVPortal.TyGia/pXML.aspx';

  (DateTime, GoldBoard)? _gold;
  (DateTime, RateBoard)? _rates;

  Future<GoldBoard> gold({bool force = false}) async {
    final cached = _gold;
    if (!force && cached != null && _fresh(cached.$1)) return cached.$2;
    final board = _parse(parseGoldBoard, await _get(_goldUrl));
    _gold = (DateTime.now(), board);
    return board;
  }

  Future<RateBoard> rates({bool force = false}) async {
    final cached = _rates;
    if (!force && cached != null && _fresh(cached.$1)) return cached.$2;
    final board = _parse(parseVcbRates, await _get(_ratesUrl));
    _rates = (DateTime.now(), board);
    return board;
  }

  T _parse<T>(T Function(String) parse, String body) {
    try {
      return parse(body);
    } on FormatException {
      throw const DataFailure('Dữ liệu giá nhận về không đọc được.');
    }
  }

  bool _fresh(DateTime at) => DateTime.now().difference(at) < _ttl;

  Future<String> _get(String url) async {
    try {
      final res = await _client
          .get(Uri.parse(url))
          .timeout(const Duration(seconds: 12));
      if (res.statusCode != 200) {
        throw const DataFailure(
          'Nguồn giá đang bận. Vui lòng thử lại sau ít phút.',
        );
      }
      return res.body;
    } on TimeoutException {
      throw const DataFailure(
        'Không kết nối được máy chủ. Kiểm tra Internet rồi thử lại.',
      );
    } on SocketException {
      throw const DataFailure(
        'Không kết nối được máy chủ. Kiểm tra Internet rồi thử lại.',
      );
    } on http.ClientException {
      throw const DataFailure(
        'Không kết nối được máy chủ. Kiểm tra Internet rồi thử lại.',
      );
    }
  }
}

final marketRepository = MarketRepository();
