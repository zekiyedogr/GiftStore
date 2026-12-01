import 'dart:convert';
import 'dart:io';
import '../models/product.dart';

class ProductService {
  static const String apiUrl = 'https://dummyjson.com/products';

  Future<List<Product>> fetchProducts() async {
    final client = HttpClient();

    try {
      final request = await client.getUrl(Uri.parse(apiUrl));
      final response = await request.close();
      if (response.statusCode != 200) {
        throw Exception('API request failed: ${response.statusCode}');
      }

      final rawBody = await response.transform(utf8.decoder).join();
      final decodedMap = jsonDecode(rawBody) as Map<String, dynamic>;
      final productsJson = decodedMap['products'] as List<dynamic>;

      return productsJson.map((json) => Product.fromJson(json)).toList();
    }
    
    finally {
      client.close();
    }
  }
}
