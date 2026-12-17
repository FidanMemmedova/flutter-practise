import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shop_app/main.dart';
import 'package:shop_app/models/product.dart';
import 'package:shop_app/services/api_service.dart';

Map<String, dynamic> _productJson(int id) => {
      'id': id,
      'title': 'Product $id',
      'description': 'Description $id',
      'price': 10 + id,
      'category': 'phones',
      'thumbnail': '',
      'rating': 4.5,
      'stock': 5,
    };

void main() {
  test('Product.fromJson int qiymeti double-a cevirir', () {
    final product = Product.fromJson(_productJson(1));
    expect(product.price, 11.0);
    expect(product.images, isEmpty);
  });

  testWidgets('mehsullari API-den yukleyib kartlarda gosterir', (tester) async {
    final client = MockClient((request) async {
      final skip = int.parse(request.url.queryParameters['skip'] ?? '0');
      final body = {
        'products': [for (var i = skip + 1; i <= skip + 2; i++) _productJson(i)],
        'total': 2,
      };
      return http.Response(jsonEncode(body), 200);
    });

    await tester.pumpWidget(ShopApp(api: ApiService(client: client)));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('Product 1'), findsOneWidget);
    expect(find.text('Product 2'), findsOneWidget);
    expect(find.text('Bütün məhsullar yükləndi'), findsOneWidget);
  });

  testWidgets('server xetasinda error ekrani cixir', (tester) async {
    final client = MockClient((_) async => http.Response('oops', 500));

    await tester.pumpWidget(ShopApp(api: ApiService(client: client)));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('Nəsə səhv getdi'), findsOneWidget);
    expect(find.text('Yenidən cəhd et'), findsOneWidget);
  });
}
