import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:pos_app/core/domain/app_user.dart';
import 'package:pos_app/core/domain/branch.dart';
import 'package:pos_app/core/domain/enums.dart';

/// Copia mínima de la sesión para reabrir la app sin conexión, respetando rol
/// y sucursal. Nunca guarda contraseñas.
class SessionSnapshot {
  const SessionSnapshot({required this.user, required this.branches, required this.savedAt});

  final AppUser user;
  final List<Branch> branches;
  final DateTime savedAt;

  bool isExpired(Duration maxAge, {DateTime? now}) =>
      (now ?? DateTime.now().toUtc()).difference(savedAt.toUtc()) > maxAge;

  Map<String, dynamic> toJson() => {
    'saved_at': savedAt.toUtc().toIso8601String(),
    'user': {
      'id': user.id,
      'username': user.username,
      'full_name': user.fullName,
      'role': user.role.apiValue,
      'assigned_branch': user.assignedBranch,
      'is_active': user.isActive,
    },
    'branches': [
      for (final branch in branches)
        {'code': branch.code, 'name': branch.name, 'active': branch.active},
    ],
  };

  static SessionSnapshot? tryParse(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    try {
      final map = jsonDecode(raw);
      if (map is! Map<String, dynamic>) return null;
      final savedAt = DateTime.tryParse(map['saved_at'] as String? ?? '');
      final userMap = map['user'];
      final branchesList = map['branches'];
      if (savedAt == null || userMap is! Map<String, dynamic> || branchesList is! List) {
        return null;
      }
      final user = AppUser(
        id: userMap['id'] as int,
        username: userMap['username'] as String,
        fullName: userMap['full_name'] as String,
        role: UserRole.fromApi(userMap['role'] as String),
        assignedBranch: userMap['assigned_branch'] as String?,
        isActive: userMap['is_active'] as bool,
      );
      final branches = [
        for (final item in branchesList)
          if (item is Map<String, dynamic>)
            Branch(
              code: item['code'] as String,
              name: item['name'] as String,
              active: item['active'] as bool? ?? true,
            ),
      ];
      return SessionSnapshot(user: user, branches: branches, savedAt: savedAt.toUtc());
    } on Object {
      return null;
    }
  }
}

/// Recuerda la última sucursal elegida por un MANAGER con varias sedes, para
/// no preguntarla cada vez que se abre la app, y la copia mínima de sesión
/// para reabrir sin conexión.
abstract interface class BranchPreferenceStorage {
  Future<String?> read();
  Future<void> save(String branchCode);
  Future<void> clear();

  Future<SessionSnapshot?> readSessionSnapshot();
  Future<void> saveSessionSnapshot(SessionSnapshot snapshot);
  Future<void> clearSessionSnapshot();
}

class SecureBranchPreferenceStorage implements BranchPreferenceStorage {
  SecureBranchPreferenceStorage([FlutterSecureStorage? storage])
    : _storage = storage ?? const FlutterSecureStorage();

  static const String _key = 'active_branch_code';
  static const String _snapshotKey = 'cached_session_snapshot';

  final FlutterSecureStorage _storage;

  @override
  Future<String?> read() => _storage.read(key: _key);

  @override
  Future<void> save(String branchCode) => _storage.write(key: _key, value: branchCode);

  @override
  Future<void> clear() => _storage.delete(key: _key);

  @override
  Future<SessionSnapshot?> readSessionSnapshot() async =>
      SessionSnapshot.tryParse(await _storage.read(key: _snapshotKey));

  @override
  Future<void> saveSessionSnapshot(SessionSnapshot snapshot) =>
      _storage.write(key: _snapshotKey, value: jsonEncode(snapshot.toJson()));

  @override
  Future<void> clearSessionSnapshot() => _storage.delete(key: _snapshotKey);
}

/// Almacén volátil para tests.
class InMemoryBranchPreferenceStorage implements BranchPreferenceStorage {
  InMemoryBranchPreferenceStorage([this.branchCode, this.snapshot]);

  String? branchCode;
  SessionSnapshot? snapshot;

  @override
  Future<String?> read() async => branchCode;

  @override
  Future<void> save(String branchCode) async => this.branchCode = branchCode;

  @override
  Future<void> clear() async => branchCode = null;

  @override
  Future<SessionSnapshot?> readSessionSnapshot() async => snapshot;

  @override
  Future<void> saveSessionSnapshot(SessionSnapshot snapshot) async => this.snapshot = snapshot;

  @override
  Future<void> clearSessionSnapshot() async => snapshot = null;
}
