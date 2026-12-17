import 'package:vasool_pro/core/constants/app_constants.dart';

class CustomerModel {
  const CustomerModel({
    required this.id,
    required this.name,
    this.fatherName,
    required this.phone,
    this.altPhone,
    this.address,
    this.aadhar,
    this.areaId,
    this.collectorId,
    this.photoPath,
    this.notes,
    this.latitude,
    this.longitude,
    this.collectionDay = 1,
    this.stopOrder = 0,
    required this.createdAt,
    required this.updatedAt,
    this.syncStatus = SyncStatus.synced,
  });

  final String id;
  final String name;
  final String? fatherName;
  final String phone;
  final String? altPhone;
  final String? address;
  final String? aadhar;
  final String? areaId;
  final String? collectorId;
  final String? photoPath;
  final String? notes;
  final double? latitude;
  final double? longitude;
  final int collectionDay; // 1 = Mon ... 7 = Sun
  final int stopOrder; // Walking sequence in the street
  final DateTime createdAt;
  final DateTime updatedAt;
  final SyncStatus syncStatus;

  CustomerModel copyWith({
    String? id,
    String? name,
    String? fatherName,
    String? phone,
    String? altPhone,
    String? address,
    String? aadhar,
    String? areaId,
    String? collectorId,
    String? photoPath,
    String? notes,
    double? latitude,
    double? longitude,
    int? collectionDay,
    int? stopOrder,
    DateTime? createdAt,
    DateTime? updatedAt,
    SyncStatus? syncStatus,
  }) {
    return CustomerModel(
      id: id ?? this.id,
      name: name ?? this.name,
      fatherName: fatherName ?? this.fatherName,
      phone: phone ?? this.phone,
      altPhone: altPhone ?? this.altPhone,
      address: address ?? this.address,
      aadhar: aadhar ?? this.aadhar,
      areaId: areaId ?? this.areaId,
      collectorId: collectorId ?? this.collectorId,
      photoPath: photoPath ?? this.photoPath,
      notes: notes ?? this.notes,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      collectionDay: collectionDay ?? this.collectionDay,
      stopOrder: stopOrder ?? this.stopOrder,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      syncStatus: syncStatus ?? this.syncStatus,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'father_name': fatherName,
        'phone': phone,
        'alt_phone': altPhone,
        'address': address,
        'aadhar': aadhar,
        'area_id': areaId,
        'collector_id': collectorId,
        'photo_path': photoPath,
        'notes': notes,
        'latitude': latitude,
        'longitude': longitude,
        'collection_day': collectionDay,
        'stop_order': stopOrder,
        'created_at': createdAt.toIso8601String(),
        'updated_at': updatedAt.toIso8601String(),
        'sync_status': syncStatus.name,
      };

  factory CustomerModel.fromMap(Map<String, dynamic> map) {
    return CustomerModel(
      id: map['id'] as String,
      name: map['name'] as String,
      fatherName: map['father_name'] as String?,
      phone: map['phone'] as String,
      altPhone: map['alt_phone'] as String?,
      address: map['address'] as String?,
      aadhar: map['aadhar'] as String?,
      areaId: map['area_id'] as String?,
      collectorId: map['collector_id'] as String?,
      photoPath: map['photo_path'] as String?,
      notes: map['notes'] as String?,
      latitude: (map['latitude'] as num?)?.toDouble(),
      longitude: (map['longitude'] as num?)?.toDouble(),
      collectionDay: (map['collection_day'] as num?)?.toInt() ?? 1,
      stopOrder: (map['stop_order'] as num?)?.toInt() ?? 0,
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
      syncStatus: SyncStatus.values.firstWhere(
        (e) => e.name == map['sync_status'],
        orElse: () => SyncStatus.synced,
      ),
    );
  }
}
