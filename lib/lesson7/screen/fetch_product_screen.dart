import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:learn_riverpod/cart/notifier/cart_notifier.dart';
import 'package:learn_riverpod/lesson7/model/product_model.dart';
import 'package:learn_riverpod/lesson7/notifier/fetch_product_notifier.dart';
import 'package:learn_riverpod/lesson7/widget/product_card.dart';
import 'package:learn_riverpod/lesson7/widget/product_detail_sheet.dart';
import 'package:learn_riverpod/lesson7/widget/product_form_sheet.dart';
import 'package:learn_riverpod/lesson7/widget/product_search_filter.dart';
import 'package:material_ui/material_ui.dart';

class FetchProductScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<FetchProductScreen> createState() => _FetchProductScreenState();
}

class _FetchProductScreenState extends ConsumerState<FetchProductScreen> {
  final _searchController = TextEditingController();
  String _searchQuery = '';
  String _selectedCategory = 'All';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openProductForm({ProductModel? product}) async {
    final result = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (context) => ProductFormSheet(product: product),
    );
    if (result != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result), behavior: SnackBarBehavior.floating),
      );
    }
  }

  Future<void> _confirmDelete(ProductModel product) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        icon: Icon(
          Icons.delete_outline_rounded,
          color: Theme.of(context).colorScheme.error,
          size: 32,
        ),
        title: const Text('Delete Product'),
        content: Text('Are you sure you want to delete "${product.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
            ),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      await ref.read(fetchProductProvider.notifier).deleteProduct(product.id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Product deleted'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to delete product: $e'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  Future<void> _addToCart(ProductModel product) async {
    try {
      await ref.read(cartNotifierProvider.notifier).addToCart(product.id);
      if (mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text('Added "${product.title}" to cart'),
              behavior: SnackBarBehavior.floating,
            ),
          );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text('Failed to add to cart: $e'),
              behavior: SnackBarBehavior.floating,
            ),
          );
      }
    }
  }

  void _openProductDetail(ProductModel product) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (context) => ProductDetailSheet(
        product: product,
        onEdit: () {
          Navigator.of(context).pop();
          _openProductForm(product: product);
        },
        onDelete: () {
          Navigator.of(context).pop();
          _confirmDelete(product);
        },
        onAddToCart: () {
          Navigator.of(context).pop();
          _addToCart(product);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final productAsync = ref.watch(fetchProductProvider);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: colorScheme.surfaceContainerLowest,
      appBar: AppBar(
        titleSpacing: 16,
        title: Row(
          children: [
            const Text(
              'Store Products',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            if (productAsync.hasValue) ...[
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
                  '${productAsync.value!.length}',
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
            onPressed: productAsync.isLoading
                ? null
                : () =>
                    ref.read(fetchProductProvider.notifier).refreshProducts(),
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openProductForm(),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add Product'),
      ),
      body: productAsync.when(
        loading: () => const Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('Loading products...'),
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
                  'Could not load products',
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
                      ref.read(fetchProductProvider.notifier).refreshProducts(),
                  icon: const Icon(Icons.refresh_rounded),
                  label: const Text('Try Again'),
                ),
              ],
            ),
          ),
        ),
        data: (products) {
          final categories = [
            'All',
            ...{
              for (final p in products)
                if (p.category.isNotEmpty) p.category,
            },
          ];

          if (!categories.contains(_selectedCategory)) {
            _selectedCategory = 'All';
          }

          final filtered = products.where((item) {
            final matchesCategory = _selectedCategory == 'All' ||
                item.category == _selectedCategory;
            final query = _searchQuery.trim().toLowerCase();
            final matchesSearch = query.isEmpty ||
                item.title.toLowerCase().contains(query) ||
                item.category.toLowerCase().contains(query);
            return matchesCategory && matchesSearch;
          }).toList();

          return Column(
            children: [
              ProductSearchFilter(
                searchController: _searchController,
                searchQuery: _searchQuery,
                categories: categories,
                selectedCategory: _selectedCategory,
                onSearchChanged: (value) =>
                    setState(() => _searchQuery = value),
                onClearSearch: () {
                  _searchController.clear();
                  setState(() => _searchQuery = '');
                },
                onCategorySelected: (category) =>
                    setState(() => _selectedCategory = category),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () =>
                      ref.read(fetchProductProvider.notifier).refreshProducts(),
                  child: filtered.isEmpty
                      ? ListView(
                          children: [
                            SizedBox(
                              height: MediaQuery.of(context).size.height * 0.45,
                              child: Center(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.inventory_2_outlined,
                                      size: 56,
                                      color: colorScheme.onSurfaceVariant,
                                    ),
                                    const SizedBox(height: 12),
                                    Text(
                                      'No products found',
                                      style: theme.textTheme.titleMedium,
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Try clearing filters or add a new product.',
                                      style:
                                          theme.textTheme.bodySmall?.copyWith(
                                        color: colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        )
                      : LayoutBuilder(
                          builder: (context, constraints) {
                            final crossAxisCount = constraints.maxWidth >= 900
                                ? 4
                                : constraints.maxWidth >= 600
                                    ? 3
                                    : 2;

                            return GridView.builder(
                              padding:
                                  const EdgeInsets.fromLTRB(16, 4, 16, 96),
                              gridDelegate:
                                  SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: crossAxisCount,
                                crossAxisSpacing: 12,
                                mainAxisSpacing: 12,
                                childAspectRatio: 0.58,
                              ),
                              itemCount: filtered.length,
                              itemBuilder: (context, index) {
                                final item = filtered[index];
                                return ProductCard(
                                  product: item,
                                  onTap: () => _openProductDetail(item),
                                  onEdit: () => _openProductForm(product: item),
                                  onDelete: () => _confirmDelete(item),
                                  onAddToCart: () => _addToCart(item),
                                );
                              },
                            );
                          },
                        ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
