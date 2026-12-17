import 'package:vasool_pro/core/constants/app_constants.dart';
import 'dart:convert';

class UserModel {
  const UserModel({
    required this.id,
    required this.username,
    required this.passwordHash,
    required this.name,
    this.phone,
    required this.role,
    this.isActive = true,
    required this.createdAt,
    required this.updatedAt,
    this.syncStatus = SyncStatus.synced,
    this.areaId,
    this.servedAreas = const [],
  });

  final String id;
  final String username;
  final String passwordHash;
  final String name;
  final String? phone;
  final UserRole role;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;
  final SyncStatus syncStatus;
  final String? areaId; // Primary area (maybe for admin? keep for compatibility)
  final List<String> servedAreas; // List of area IDs the user serves (for customers)

  bool get isAdmin => role == UserRole.admin;

  UserModel copyWith({
    String? id,
    String? username,
    String? passwordHash,
    String? name,
    String? phone,
    UserRole? role,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
    SyncStatus? syncStatus,
    String? areaId,
    List<String>? servedAreas,
  }) {
    return UserModel(
      id: id ?? this.id,
      username: username ?? this.username,
      passwordHash: passwordHash ?? this.passwordHash,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      role: role ?? this.role,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      syncStatus: syncStatus ?? this.syncStatus,
      areaId: areaId ?? this.areaId,
      servedAreas: servedAreas ?? this.servedAreas,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'username': username,
        'password_hash': passwordHash,
        'name': name,
        'phone': phone,
        'role': role.value,
        'is_active': isActive ? 1 : 0,
        'created_at': createdAt.toIso8601String(),
        'updated_at': updatedAt.toIso8601String(),
        'sync_status': syncStatus.name,
        'area_id': areaId,
        'served_areas': jsonEncode(servedAreas),
      };

  factory UserModel.fromMap(Map<String, dynamic> map) {
    List<String> served = [];
    if (map['served_areas'] != null) {
      try {
        served = List<String>.from(jsonDecode(map['served_areas'] as String));
      } catch (_) {
        served = [];
      }
    }
    return UserModel(
      id: map['id'] as String,
      username: map['username'] as String,
      passwordHash: map['password_hash'] as String,
      name: map['name'] as String,
      phone: map['phone'] as String?,
      role: UserRoleX.fromString(map['role'] as String),
      isActive: (map['is_active'] as int? ?? 1) == 1,
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
      syncStatus: SyncStatus.values.firstWhere(
        (e) => e.name == map['sync_status'],
        orElse: () => SyncStatus.synced,
      ),
      areaId: map['area_id'] as String?,
      servedAreas: served,
    );
  }
}