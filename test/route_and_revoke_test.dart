import 'package:flutter_test/flutter_test.dart';
import 'package:vasool_pro/data/models/area_model.dart';
import 'package:vasool_pro/data/models/collection_model.dart';
import 'package:vasool_pro/data/models/customer_model.dart';

void main() {
  group('Route & Revoke Models Tests', () {
    test('AreaModel supports collectionDay and routeOrder', () {
      final now = DateTime.now();
      final area = AreaModel(
        id: 'area-1',
        name: 'Gandhi Market',
        collectionDay: 2, // Tuesday
        routeOrder: 1,
        createdAt: now,
        updatedAt: now,
      );

      final map = area.toMap();
      expect(map['collection_day'], equals(2));
      expect(map['route_order'], equals(1));

      final restored = AreaModel.fromMap(map);
      expect(restored.collectionDay, equals(2));
      expect(restored.routeOrder, equals(1));
      expect(restored.name, equals('Gandhi Market'));
    });

    test('CustomerModel supports collectionDay and stopOrder', () {
      final now = DateTime.now();
      final customer = CustomerModel(
        id: 'cust-1',
        name: 'Muthuvel',
        phone: '9876543210',
        collectionDay: 4, // Thursday
        stopOrder: 3,
        createdAt: now,
        updatedAt: now,
      );

      final map = customer.toMap();
      expect(map['collection_day'], equals(4));
      expect(map['stop_order'], equals(3));

      final restored = CustomerModel.fromMap(map);
      expect(restored.collectionDay, equals(4));
      expect(restored.stopOrder, equals(3));
      expect(restored.name, equals('Muthuvel'));
    });

    test('CollectionModel supports isRevoked and revokeReason', () {
      final now = DateTime.now();
      final collection = CollectionModel(
        id: 'col-1',
        customerId: 'cust-1',
        amount: 1000,
        collectionDate: now,
        receiptNumber: 'REC-001',
        isRevoked: true,
        revokedAt: now,
        revokedBy: 'admin-001',
        revokeReason: 'Wrong customer entered',
        createdAt: now,
        updatedAt: now,
      );

      final map = collection.toMap();
      expect(map['is_revoked'], equals(1));
      expect(map['revoke_reason'], equals('Wrong customer entered'));
      expect(map['revoked_by'], equals('admin-001'));

      final restored = CollectionModel.fromMap(map);
      expect(restored.isRevoked, isTrue);
      expect(restored.revokeReason, equals('Wrong customer entered'));
      expect(restored.revokedBy, equals('admin-001'));
      expect(restored.amount, equals(1000));
    });
  });
}
