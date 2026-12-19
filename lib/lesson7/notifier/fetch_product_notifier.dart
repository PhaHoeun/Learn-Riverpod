import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:learn_riverpod/lesson7/model/product_model.dart';

class FetchProductNotifier extends AsyncNotifier<List<ProductModel>> {
  final _dio = Dio(BaseOptions(baseUrl: 'https://fakestoreapi.com'));

  // build() is ONLY for loading the initial state.
  // Riverpod runs it automatically when the provider is first watched
  // or when ref.invalidateSelf() is called.
  @override
  FutureOr<List<ProductModel>> build() {
    return fetchProducts();
  }

  /// GET /products
  Future<List<ProductModel>> fetchProducts() async {
    final res = await _dio.get<List<dynamic>>('/products');
    final list = res.data ?? [];
    return list
        .map((item) => ProductModel.fromJson(Map<String, dynamic>.from(item as Map)))
        .toList();
  }

  /// Re-fetch from the server and show loading/error state via AsyncValue.
  Future<void> refreshProducts() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(fetchProducts);
  }

  /// POST /products
  Future<void> addProduct(ProductModel product) async {
    final res = await _dio.post<Map<String, dynamic>>(
      '/products',
      data: product.toJson(),
    );
    if (!ref.mounted) return;

    final current = state.value ?? [];
    final raw = res.data;
    final created = raw != null
        ? ProductModel.fromJson(raw)
        : product;

    // FakeStoreAPI always returns id=21 for POST and does not persist on the server.
    // Ensure a unique local id so multiple newly added items can each be edited/deleted.
    final existingIds = current.map((e) => e.id).toSet();
    final uniqueId = existingIds.contains(created.id) || created.id == 0
        ? (existingIds.isEmpty
            ? 1
            : existingIds.reduce((a, b) => a > b ? a : b) + 1)
        : created.id;

    final newItem = product.copyWith(id: uniqueId);
    state = AsyncData([newItem, ...current]);
  }

  /// PUT /products/{id}
  Future<void> updateProduct(ProductModel product) async {
    final res = await _dio.put<Map<String, dynamic>>(
      '/products/${product.id}',
      data: product.toJson(),
    );
    if (!ref.mounted) return;

    final current = state.value ?? [];
    final raw = res.data;
    final updated = raw != null
        ? ProductModel.fromJson(raw).copyWith(id: product.id)
        : product;

    state = AsyncData([
      for (final item in current)
        if (item.id == product.id) updated else item,
    ]);
  }

  /// DELETE /products/{id}
  Future<void> deleteProduct(int id) async {
    await _dio.delete<dynamic>('/products/$id');
    if (!ref.mounted) return;

    final current = state.value ?? [];
    state = AsyncData(
      current.where((item) => item.id != id).toList(),
    );
  }
}

final fetchProductProvider =
    AsyncNotifierProvider<FetchProductNotifier, List<ProductModel>>(
  FetchProductNotifier.new,
);
