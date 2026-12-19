import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ProductNotifier extends Notifier<List> {
  final dio = Dio();
  @override
  build() {
    fetchProdcut();
    return [];
  }

  void fetchProdcut() async {
    final res = await dio.get('https://fakestoreapi.com/products');
    state = res.data as List;
  }
}

final productNotifierProvider = NotifierProvider(ProductNotifier.new);
