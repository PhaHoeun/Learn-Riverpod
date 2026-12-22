import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:learn_riverpod/cart/notifier/cart_notifier.dart';
import 'package:learn_riverpod/cart/widget/cart_card.dart';
import 'package:learn_riverpod/lesson7/notifier/fetch_product_notifier.dart';
import 'package:material_ui/material_ui.dart';

class CartScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final cartsAsync = ref.watch(cartNotifierProvider);
    final products = ref.watch(fetchProductProvider).value;
    final productLookup = products == null
        ? null
        : {for (final p in products) p.id: p};

    return Scaffold(
      backgroundColor: colorScheme.surfaceContainerLowest,
      appBar: AppBar(
        title: Row(
          children: [
            const Text(
              'My Cart',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            if (cartsAsync.hasValue) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  color: colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${cartsAsync.value!.length}',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: colorScheme.onPrimaryContainer,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: cartsAsync.isLoading
                ? null
                : () => ref.read(cartNotifierProvider.notifier).refreshCarts(),
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: cartsAsync.when(
        data: (carts) {
          if (carts.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.shopping_cart_outlined,
                    size: 72,
                    color: colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(height: 12),
                  Text('No carts found', style: theme.textTheme.titleMedium),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () =>
                ref.read(cartNotifierProvider.notifier).refreshCarts(),
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: carts.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) => CartCard(
                cart: carts[index],
                productLookup: productLookup,
              ),
            ),
          );
        },
        loading: () => const Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('Loading carts...'),
            ],
          ),
        ),
        error: (error, stack) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.cloud_off_rounded,
                  size: 56,
                  color: colorScheme.error,
                ),
                const SizedBox(height: 12),
                Text(
                  'Could not load carts',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '$error',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: () =>
                      ref.read(cartNotifierProvider.notifier).refreshCarts(),
                  icon: const Icon(Icons.refresh_rounded),
                  label: const Text('Try Again'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
