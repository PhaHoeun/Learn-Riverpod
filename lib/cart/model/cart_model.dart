class CartModel {
  const CartModel({
   this.id,
   this.userId,
   this.date,
   this.products,
    this.version = 0,
  });

  final int?   id;
  final int? userId;
  final DateTime? date;
  final List<CartProductModel>? products;

  /// Maps to the API's `__v` field.
  final int version;

  /// Total number of items (sum of all quantities).
  int get totalItems =>
      (products ?? const []).fold(0, (sum, p) => sum + p.quantity);

  factory CartModel.fromJson(Map<String, dynamic> json) {
    return CartModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      userId: (json['userId'] as num?)?.toInt() ?? 0,
      date:
          DateTime.tryParse(json['date']?.toString() ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
      products: ((json['products'] as List?) ?? [])
          .map(
            (e) => CartProductModel.fromJson(Map<String, dynamic>.from(e as Map)),
          )
          .toList(),
      version: (json['__v'] as num?)?.toInt() ?? 0,
    );
  }

  /// Parse the full response (a JSON list of carts).
  static List<CartModel> listFromJson(List<dynamic> list) => list
      .map((e) => CartModel.fromJson(Map<String, dynamic>.from(e as Map)))
      .toList();

  Map<String, dynamic> toJson() => {
    'id': id,
    'userId': userId,
    'date': date?.toUtc().toIso8601String(),
    'products': products?.map((e) => e.toJson()).toList(),
    '__v': version,
  };

  CartModel copyWith({
    int? id,
    int? userId,
    DateTime? date,
    List<CartProductModel>? products,
    int? version,
  }) {
    return CartModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      date: date ?? this.date,
      products: products ?? this.products,
      version: version ?? this.version,
    );
  }
}

class CartProductModel {
  const CartProductModel({required this.productId, required this.quantity});

  final int productId;
  final int quantity;

  factory CartProductModel.fromJson(Map<String, dynamic> json) {
    return CartProductModel(
      productId: (json['productId'] as num?)?.toInt() ?? 0,
      quantity: (json['quantity'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
    'productId': productId,
    'quantity': quantity,
  };

  CartProductModel copyWith({int? productId, int? quantity}) {
    return CartProductModel(
      productId: productId ?? this.productId,
      quantity: quantity ?? this.quantity,
    );
  }
}
