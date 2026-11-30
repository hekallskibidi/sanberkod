import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

/// Snapshot satu produk yang dibeli pada saat checkout.
/// Data disimpan sebagai nested map di dalam dokumen orders.
class OrderItemModel {
  const OrderItemModel({
    required this.productId,
    required this.productName,
    required this.category,
    required this.imageUrl,
    required this.selectedSize,
    required this.unitPrice,
    required this.quantity,
    required this.subtotal,
  });

  final String productId;
  final String productName;
  final String category;
  final String imageUrl;
  final String selectedSize;
  final int unitPrice;
  final int quantity;
  final int subtotal;

  Map<String, dynamic> toMap() => {
    'productId': productId,
    'productName': productName,
    'category': category,
    'imageUrl': imageUrl,
    'selectedSize': selectedSize,
    'unitPrice': unitPrice,
    'quantity': quantity,
    'subtotal': subtotal,
  };

  factory OrderItemModel.fromMap(Map<String, dynamic> map) {
    final parsedQuantity = _readInt(map['quantity'], fallback: 1);
    return OrderItemModel(
      productId: _readString(map['productId']),
      productName: _readString(map['productName'], fallback: 'Produk'),
      category: _readString(map['category']),
      imageUrl: _readString(map['imageUrl']),
      selectedSize: _readString(map['selectedSize'], fallback: '-'),
      unitPrice: _readInt(map['unitPrice']),
      quantity: parsedQuantity < 1 ? 1 : parsedQuantity,
      subtotal: _readInt(map['subtotal']),
    );
  }
}

/// Satu dokumen transaksi pada collection `orders`.
///
/// Field `createdAt` ditulis sebagai Firestore Timestamp dan parser menerima
/// Timestamp, DateTime, maupun ISO-8601 String untuk menjaga kompatibilitas.
class OrderModel {
  const OrderModel({
    required this.id,
    required this.userId,
    required this.userEmail,
    required this.recipientName,
    required this.recipientPhone,
    required this.shippingAddress,
    required this.shippingNotes,
    required this.courier,
    required this.courierEstimate,
    required this.paymentMethod,
    required this.couponCode,
    required this.items,
    required this.subtotal,
    required this.tax,
    required this.courierFee,
    required this.discount,
    required this.grandTotal,
    required this.status,
    required this.createdAt,
  });

  final String id;
  final String userId;
  final String userEmail;
  final String recipientName;
  final String recipientPhone;
  final String shippingAddress;
  final String shippingNotes;
  final String courier;
  final String courierEstimate;
  final String paymentMethod;
  final String couponCode;
  final List<OrderItemModel> items;
  final int subtotal;
  final int tax;
  final int courierFee;
  final int discount;
  final int grandTotal;
  final String status;
  final DateTime createdAt;

  int get totalItemQuantity =>
      items.fold<int>(0, (total, item) => total + item.quantity);

  String get formattedGrandTotal => NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  ).format(grandTotal);

  String get formattedDate {
    try {
      return DateFormat('dd MMM yyyy, HH:mm', 'id_ID').format(createdAt);
    } catch (_) {
      // Fallback defensif jika data locale belum tersedia.
      return DateFormat('yyyy-MM-dd HH:mm').format(createdAt);
    }
  }

  /// Menghasilkan Map yang dapat langsung disimpan dengan DocumentReference.set.
  Map<String, dynamic> toMap() => {
    'id': id,
    'userId': userId,
    'userEmail': userEmail,
    'recipientName': recipientName,
    'recipientPhone': recipientPhone,
    'shippingAddress': shippingAddress,
    'shippingNotes': shippingNotes,
    'courier': courier,
    'courierEstimate': courierEstimate,
    'paymentMethod': paymentMethod,
    'couponCode': couponCode,
    'items': items.map((item) => item.toMap()).toList(),
    'subtotal': subtotal,
    'tax': tax,
    'courierFee': courierFee,
    'discount': discount,
    'grandTotal': grandTotal,
    'status': status,
    'createdAt': Timestamp.fromDate(createdAt),
  };

  factory OrderModel.fromMap(Map<String, dynamic> map, {String? documentId}) {
    final rawItems = map['items'];
    final parsedItems = <OrderItemModel>[];

    if (rawItems is List) {
      for (final rawItem in rawItems) {
        if (rawItem is Map) {
          parsedItems.add(
            OrderItemModel.fromMap(Map<String, dynamic>.from(rawItem)),
          );
        }
      }
    }

    return OrderModel(
      id: documentId ?? _readString(map['id']),
      userId: _readString(map['userId']),
      userEmail: _readString(map['userEmail']),
      recipientName: _readString(map['recipientName'], fallback: 'Pembeli'),
      recipientPhone: _readString(map['recipientPhone']),
      shippingAddress: _readString(map['shippingAddress']),
      shippingNotes: _readString(map['shippingNotes']),
      courier: _readString(map['courier'], fallback: 'Kurir'),
      courierEstimate: _readString(map['courierEstimate']),
      paymentMethod: _readString(map['paymentMethod']),
      couponCode: _readString(map['couponCode']),
      items: parsedItems,
      subtotal: _readInt(map['subtotal']),
      tax: _readInt(map['tax']),
      courierFee: _readInt(map['courierFee']),
      discount: _readInt(map['discount']),
      grandTotal: _readInt(map['grandTotal']),
      status: _readString(map['status'], fallback: 'Selesai'),
      createdAt: _readDateTime(map['createdAt']),
    );
  }
}

String _readString(dynamic value, {String fallback = ''}) {
  if (value == null) return fallback;
  final result = value.toString();
  return result.isEmpty ? fallback : result;
}

int _readInt(dynamic value, {int fallback = 0}) {
  if (value is num) return value.toInt();
  return int.tryParse(value?.toString() ?? '') ?? fallback;
}

DateTime _readDateTime(dynamic value) {
  if (value is Timestamp) return value.toDate();
  if (value is DateTime) return value;
  if (value is String) return DateTime.tryParse(value) ?? DateTime.now();
  return DateTime.now();
}
