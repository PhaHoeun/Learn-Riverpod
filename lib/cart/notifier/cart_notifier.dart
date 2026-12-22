import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:learn_riverpod/cart/model/cart_model.dart';

class CartNotifier extends AsyncNotifier<List<CartModel>> {
  final _dio = Dio(BaseOptions(baseUrl: 'https://fakestoreapi.com'));
  int? _activeCartId;

  // build() loads all carts from GET /carts.
  @override
  FutureOr<List<CartModel>> build() => fetchAllCarts();

  Future<List<CartModel>> fetchAllCarts() async {
    final res = await _dio.get<List<dynamic>>('/carts');
    return CartModel.listFromJson(res.data ?? []);
  }

  Future<void> refreshCarts() async {
    _activeCartId = null;
    state = const AsyncLoading();
    state = await AsyncValue.guard(fetchAllCarts);
  }

  /// Adds [productId] to the active cart (creating one via POST /carts on the
  /// first add, then updating it via PUT /carts/{id} on subsequent adds).
  Future<void> addToCart(int productId, {int quantity = 1}) async {
    final current = state.value ?? await future;
    if (!ref.mounted) return;

    final existingIndex = _activeCartId == null
        ? -1
        : current.indexWhere((c) => c.id == _activeCartId);

    if (existingIndex == -1) {
      final now = DateTime.now().toUtc();
      final body = {
        'userId': 1,
        'date': now.toIso8601String(),
        'products': [
          {'productId': productId, 'quantity': quantity},
        ],
      };

      final res = await _dio.post<Map<String, dynamic>>('/carts', data: body);
      if (!ref.mounted) return;

      final apiId = (res.data?['id'] as num?)?.toInt();
      final existingIds = current.map((e) => e.id ?? 0).toSet();
      final uniqueId = (apiId != null && apiId > 0 && !existingIds.contains(apiId))
          ? apiId
          : (existingIds.isEmpty
                ? 1
                : existingIds.reduce((a, b) => a > b ? a : b) + 1);

      _activeCartId = uniqueId;
      final newCart = CartModel(
        id: uniqueId,
        userId: 1,
        date: now,
        products: [CartProductModel(productId: productId, quantity: quantity)],
      );
      state = AsyncData([newCart, ...current]);
    } else {
      final activeCart = current[existingIndex];
      final existingProducts = activeCart.products ?? const [];
      final productIndex = existingProducts.indexWhere(
        (p) => p.productId == productId,
      );

      final updatedProducts = [
        for (var i = 0; i < existingProducts.length; i++)
          if (i == productIndex)
            existingProducts[i].copyWith(
              quantity: existingProducts[i].quantity + quantity,
            )
          else
            existingProducts[i],
        if (productIndex == -1)
          CartProductModel(productId: productId, quantity: quantity),
      ];

      final updatedCart = activeCart.copyWith(
        date: DateTime.now().toUtc(),
        products: updatedProducts,
      );

      await _dio.put<Map<String, dynamic>>(
        '/carts/${activeCart.id}',
        data: updatedCart.toJson(),
      );
      if (!ref.mounted) return;

      state = AsyncData([
        for (var i = 0; i < current.length; i++)
          if (i == existingIndex) updatedCart else current[i],
      ]);
    }
  }
}

final cartNotifierProvider =
    AsyncNotifierProvider<CartNotifier, List<CartModel>>(
  CartNotifier.new,
);
