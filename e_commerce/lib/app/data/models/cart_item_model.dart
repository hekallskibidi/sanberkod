import 'package:hive_ce/hive.dart';

import 'product_model.dart';

part 'cart_item_model.g.dart';

/// Satu baris keranjang: produk + ukuran + kuantitas.
/// typeId 1 dipakai khusus CartItemModel; ProductModel tetap typeId 0.
@HiveType(typeId: 1)
class CartItemModel {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final ProductModel product;

  @HiveField(2)
  final String selectedSize;

  @HiveField(3)
  int quantity;

  CartItemModel({
    String? id,
    required this.product,
    required this.selectedSize,
    required this.quantity,
  }) : id = id ?? '${product.id}_$selectedSize';

  int get subtotal => product.price * quantity;

  String get formattedSubtotal => product.formattedPriceFor(subtotal);

  CartItemModel copyWith({int? quantity, String? selectedSize}) {
    final nextSize = selectedSize ?? this.selectedSize;
    return CartItemModel(
      id: nextSize == this.selectedSize ? id : '${product.id}_$nextSize',
      product: product,
      selectedSize: nextSize,
      quantity: quantity ?? this.quantity,
    );
  }

  factory CartItemModel.fromMap(Map<String, dynamic> map) {
    final rawProduct = map['product'];
    if (rawProduct is! Map) {
      throw const FormatException(
        'CartItemModel membutuhkan field product berupa Map.',
      );
    }

    final rawQuantity = map['quantity'];
    final parsedQuantity = rawQuantity is num
        ? rawQuantity.toInt()
        : int.tryParse(rawQuantity?.toString() ?? '') ?? 1;

    final product = ProductModel.fromMap(Map<String, dynamic>.from(rawProduct));
    final size = (map['selectedSize'] ?? map['size'] ?? '42').toString();

    return CartItemModel(
      id: map['id']?.toString(),
      product: product,
      selectedSize: size,
      quantity: parsedQuantity < 1 ? 1 : parsedQuantity,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'product': product.toMap(),
        'selectedSize': selectedSize,
        'quantity': quantity,
      };
}

extension _ProductPriceFormatter on ProductModel {
  String formattedPriceFor(int amount) {
    final digits = amount.toString().replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (_) => '.',
    );
    return 'Rp $digits';
  }
}
