import 'package:vasool_pro/core/constants/app_constants.dart';

class AreaModel {
  const AreaModel({
    required this.id,
    required this.name,
    this.description,
    this.collectionDay = 1,
    this.routeOrder = 0,
    required this.createdAt,
    required this.updatedAt,
    this.syncStatus = SyncStatus.synced,
  });

  final String id;
  final String name;
  final String? description;
  final int collectionDay; // 1 = Mon, 2 = Tue, 3 = Wed, 4 = Thu, 5 = Fri, 6 = Sat, 7 = Sun
  final int routeOrder;
  final DateTime createdAt;
  final DateTime updatedAt;
  final SyncStatus syncStatus;

  AreaModel copyWith({
    String? id,
    String? name,
    String? description,
    int? collectionDay,
    int? routeOrder,
    DateTime? createdAt,
    DateTime? updatedAt,
    SyncStatus? syncStatus,
  }) {
    return AreaModel(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      collectionDay: collectionDay ?? this.collectionDay,
      routeOrder: routeOrder ?? this.routeOrder,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      syncStatus: syncStatus ?? this.syncStatus,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'description': description,
        'collection_day': collectionDay,
        'route_order': routeOrder,
        'created_at': createdAt.toIso8601String(),
        'updated_at': updatedAt.toIso8601String(),
        'sync_status': syncStatus.name,
      };

  factory AreaModel.fromMap(Map<String, dynamic> map) {
    return AreaModel(
      id: map['id'] as String,
      name: map['name'] as String,
      description: map['description'] as String?,
      collectionDay: (map['collection_day'] as num?)?.toInt() ?? 1,
      routeOrder: (map['route_order'] as num?)?.toInt() ?? 0,
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
      syncStatus: SyncStatus.values.firstWhere(
        (e) => e.name == map['sync_status'],
        orElse: () => SyncStatus.synced,
      ),
    );
  }
}
