import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:halal_lens/data/api/halal_api_client.dart';
import 'package:halal_lens/data/models/halal_status.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  test('fetches a product from the live Open Food Facts API shape', () async {
    final client = HalalApiClient(
      httpClient: MockClient((request) async {
        expect(request.url.host, 'world.openfoodfacts.org');
        expect(request.url.path, '/api/v2/product/3017620422003.json');
        expect(request.url.queryParameters['lc'], 'en');
        expect(request.headers['User-Agent'], contains('HalalLens'));
        return http.Response(
          jsonEncode({
            'status': 1,
            'product': {
              'code': '3017620422003',
              'product_name_en': 'Nutella',
              'ingredients_text_en': 'Sugar, palm oil, milk powder',
              'image_ingredients_url':
                  'https://images.openfoodfacts.org/ingredients_en.1.400.jpg',
            },
          }),
          200,
        );
      }),
    );

    final product = await client.fetchProduct('3017620422003');

    expect(product, isNotNull);
    expect(product!.name, 'Nutella');
    expect(product.ingredientsText, 'Sugar, palm oil, milk powder');
    expect(product.status, HalalStatus.halal);
  });

  test('search uses text search and analyzes returned ingredients', () async {
    final client = HalalApiClient(
      httpClient: MockClient((request) async {
        expect(request.url.path, '/cgi/search.pl');
        expect(request.url.queryParameters['search_terms'], 'sausages');
        expect(request.url.queryParameters['search_simple'], '1');
        expect(request.url.queryParameters['action'], 'process');
        expect(request.url.queryParameters['json'], '1');
        return http.Response(
          jsonEncode({
            'count': 1,
            'page': 1,
            'page_count': 1,
            'page_size': 24,
            'products': [
              {
                'code': '123',
                'product_name_en': 'Sausages',
                'ingredients_text_en': 'Water, salt, pork',
              },
            ],
          }),
          200,
        );
      }),
    );

    final page = await client.search(query: 'sausages');

    expect(page.products, hasLength(1));
    expect(page.products.single.status, HalalStatus.haram);
  });
}
