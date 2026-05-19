import 'dart:convert';
import 'package:http/http.dart' as http;

class OpenFoodFactsService {
  static Future<Map<String, dynamic>?> getProductByBarcode(String barcode) async {
    final url = Uri.parse(
      'https://world.openfoodfacts.org/api/v2/product/$barcode.json',
    );

    final response = await http.get(url);

    if (response.statusCode != 200) {
      return null;
    }

    final data = jsonDecode(response.body);

    if (data['status'] != 1) {
      return null;
    }

    final product = data['product'];
    final nutriments = product['nutriments'] ?? {};

    return {
      'name': product['product_name'] ?? 'Unknown product',
      'brand': product['brands'] ?? 'Unknown brand',
      'quantity': product['quantity'] ?? 'Unknown quantity',
      'calories': ((nutriments['energy-kcal_100g'] ?? 0) as num).round(),
      'protein': ((nutriments['proteins_100g'] ?? 0) as num).round(),
      'carbs': ((nutriments['carbohydrates_100g'] ?? 0) as num).round(),
      'fat': ((nutriments['fat_100g'] ?? 0) as num).round(),
      'sugar': ((nutriments['sugars_100g'] ?? 0) as num).round(),
      'sodium': nutriments['sodium_100g']?.toString() ?? '0',
    };
  }
}