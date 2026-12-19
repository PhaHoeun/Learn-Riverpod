import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final productProvder = FutureProvider<List<dynamic>>((ref) async {
  final _dio = Dio();
  final res = await _dio.get('https://fakestoreapi.com/products');
  return res.data;
});
