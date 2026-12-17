import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/product.dart';

class ApiException implements Exception {
  const ApiException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// DummyJSON məhsul API-si: https://dummyjson.com/docs/products
class ApiService {
  ApiService({http.Client? client, this.baseUrl = 'https://dummyjson.com'})
      : _client = client ?? http.Client();

  final http.Client _client;
  final String baseUrl;

  static const _timeout = Duration(seconds: 15);

  /// `skip` neçə məhsulu ötürmək, `limit` bir səhifədə neçə məhsul.
  Future<ProductPage> fetchProducts({int skip = 0, int limit = 20}) async {
    final uri = Uri.parse('$baseUrl/products').replace(
      queryParameters: {'skip': '$skip', 'limit': '$limit'},
    );
    final json = await _getJson(uri) as Map<String, dynamic>;
    final products = (json['products'] as List<dynamic>? ?? [])
        .cast<Map<String, dynamic>>()
        .map(Product.fromJson)
        .toList();
    return ProductPage(
      products: products,
      total: (json['total'] as num?)?.toInt() ?? products.length,
    );
  }

  Future<dynamic> _getJson(Uri uri) async {
    final http.Response res;
    try {
      res = await _client.get(uri).timeout(_timeout);
    } on TimeoutException {
      throw const ApiException('Server cavab vermir. Bir az sonra yoxlayın.');
    } on http.ClientException {
      throw const ApiException('İnternet bağlantısını yoxlayın.');
    }

    if (res.statusCode != 200) {
      throw ApiException('Serverdə xəta baş verdi (${res.statusCode}).');
    }
    try {
      return jsonDecode(utf8.decode(res.bodyBytes));
    } on FormatException {
      throw const ApiException('Serverdən gələn cavab oxunmadı.');
    }
  }
}
