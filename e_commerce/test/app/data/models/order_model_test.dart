import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:e_commerce/app/data/models/order_model.dart';

void main() {
  group('OrderModel Firestore mapping', () {
    final createdAt = DateTime.utc(2026, 11, 30, 3, 45);

    final sampleOrder = OrderModel(
      id: 'ORD-20261130-ABC123',
      userId: 'firebase-user-123',
      userEmail: 'buyer@example.com',
      recipientName: 'Haikal Test',
      recipientPhone: '081234567890',
      shippingAddress: 'Jalan Contoh Nomor 10, Bandung',
      shippingNotes: 'Rumah pagar hitam',
      courier: 'JNE Reguler',
      courierEstimate: '2–3 hari kerja',
      paymentMethod: 'COD (Bayar di Tempat)',
      couponCode: 'SMKBISA',
      items: const [
        OrderItemModel(
          productId: 'shoe-01',
          productName: 'Stride Runner',
          category: 'sneakers',
          imageUrl: 'https://example.com/shoe.png',
          selectedSize: '42',
          unitPrice: 500000,
          quantity: 2,
          subtotal: 1000000,
        ),
      ],
      subtotal: 1000000,
      tax: 110000,
      courierFee: 25000,
      discount: 25000,
      grandTotal: 1110000,
      status: 'Selesai',
      createdAt: createdAt,
    );

    test('toMap serializes createdAt as Firestore Timestamp', () {
      final map = sampleOrder.toMap();

      expect(map['createdAt'], isA<Timestamp>());
      expect(map['userId'], 'firebase-user-123');
      expect(map['items'], hasLength(1));
      expect(map['grandTotal'], 1110000);
    });

    test('fromMap parses Timestamp, nested items, and document ID', () {
      final restored = OrderModel.fromMap(
        sampleOrder.toMap(),
        documentId: 'firestore-doc-id',
      );

      expect(restored.id, 'firestore-doc-id');
      expect(restored.userId, sampleOrder.userId);
      expect(restored.createdAt, createdAt);
      expect(restored.items, hasLength(1));
      expect(restored.items.first.selectedSize, '42');
      expect(restored.items.first.quantity, 2);
      expect(restored.grandTotal, 1110000);
    });

    test('fromMap tolerates ISO date strings and missing optional values', () {
      final restored = OrderModel.fromMap({
        'id': 'ORD-STRING-DATE',
        'userId': 'firebase-user-123',
        'createdAt': createdAt.toIso8601String(),
        'items': <dynamic>[],
      });

      expect(restored.id, 'ORD-STRING-DATE');
      expect(restored.createdAt, createdAt);
      expect(restored.status, 'Selesai');
      expect(restored.items, isEmpty);
    });
  });
}
