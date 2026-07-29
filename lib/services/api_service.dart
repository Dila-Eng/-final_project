import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/product.dart';

class ApiService {
  static const String baseUrl = "https://dummyjson.com/products";

  
  Future<List<Product>> fetchProducts({
    int limit = 8,
    int skip = 0,
  }) async {
    final response = await http.get(
      Uri.parse("$baseUrl?limit=$limit&skip=$skip"),
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);

      return (data["products"] as List)
          .map((e) => Product.fromJson(e))
          .toList();
    }

    throw Exception("Failed to load products");
  }

  
  Future<List<Product>> searchProducts(String query) async {
    final response = await http.get(
      Uri.parse("$baseUrl/search?q=$query"),
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);

      return (data["products"] as List)
          .map((e) => Product.fromJson(e))
          .toList();
    }

    throw Exception("Search failed");
  }

  
  Future<List<String>> fetchCategories() async {
    final response = await http.get(
      Uri.parse("$baseUrl/categories"),
    );

    if (response.statusCode == 200) {
      final List data = json.decode(response.body);

      return data.map((e) {
        if (e is String) {
          return e;
        } else {
          return e["slug"].toString();
        }
      }).toList();
    }

    throw Exception("Failed to load categories");
  }

  
  Future<List<Product>> getProductsByCategory(
      String category) async {
    final response = await http.get(
      Uri.parse("$baseUrl/category/$category"),
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);

      return (data["products"] as List)
          .map((e) => Product.fromJson(e))
          .toList();
    }

    throw Exception("Category failed");
  }
}