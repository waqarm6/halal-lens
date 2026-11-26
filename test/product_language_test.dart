import 'package:flutter_test/flutter_test.dart';

import 'package:halal_lens/data/analysis/ingredient_analyzer.dart';
import 'package:halal_lens/data/models/halal_status.dart';
import 'package:halal_lens/data/models/product.dart';

void main() {
  test('product data prefers English display fields', () {
    final product = Product.fromApi({
      'code': '123',
      'product_name': 'Nom du produit',
      'product_name_en': 'Product name',
      'ingredients_text': 'Texte des ingrédients',
      'ingredients_text_en': 'Sugar, milk, cocoa butter',
    });

    expect(product.name, 'Product name');
    expect(product.ingredientsText, 'Sugar, milk, cocoa butter');
  });

  test('foreign ingredient text is not displayed without English text', () {
    final product = Product.fromApi({
      'code': '123',
      'product_name': 'Nom du produit',
      'ingredients_text': 'Sucre, lait, beurre de cacao',
    });

    expect(product.ingredientsText, isEmpty);
    expect(product.name, 'Product 123');
  });

  test('accepts English default ingredients from the proxy response', () {
    final product = Product.fromApi({
      'code': '123',
      'product_name': 'Chocolate spread',
      'ingredients_text': 'Sugar, palm oil, cocoa powder, milk',
      'image_ingredients_url':
          'https://images.example/ingredients_en.10.400.jpg',
    });

    expect(product.ingredientsText, 'Sugar, palm oil, cocoa powder, milk');
    expect(
      product.imageIngredientsUrl,
      'https://images.example/ingredients_en.10.400.jpg',
    );
  });

  test('unrecognized label language does not produce a halal verdict', () {
    final result = IngredientAnalyzer.analyze(
      'Azucar, leche, manteca de cacao, emulgente',
    );

    expect(result.status, HalalStatus.unknown);
  });

  test('reads the selected English ingredient image', () {
    final product = Product.fromApi({
      'code': '123',
      'product_name_en': 'Product name',
      'selected_images': {
        'ingredients': {
          'display': {'en': 'https://images.example/ingredients-en.jpg'},
        },
      },
    });

    expect(
      product.imageIngredientsUrl,
      'https://images.example/ingredients-en.jpg',
    );
  });
}
