import 'package:dio/dio.dart';
import '../models/product.dart';

class ProductService {
  final Dio _dio = Dio();
  final String _base = 'https://fakestoreapi.com';

  Future<List<Product>> fetchProducts() async {
    try {
      final resp = await _dio.get('$_base/products');
      if (resp.statusCode == 200) {
        final List<dynamic> list = resp.data as List<dynamic>;
        return list.map((e) => Product.fromJson(e as Map<String, dynamic>)).toList();
      }
    } catch (e) {
    }
    return [];
  }

  Future<Product?> fetchProduct(int id) async {
    try {
      final resp = await _dio.get('$_base/products/$id');
      if (resp.statusCode == 200) {
        return Product.fromJson(resp.data as Map<String, dynamic>);
      }
    } catch (e) {
    }
    return null;
  }
}
