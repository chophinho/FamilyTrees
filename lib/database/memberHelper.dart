import 'package:sqflite/sqflite.dart';
import '../models/family_member.dart';
import 'databaseHelper.dart';

class MemberHelper {
  MemberHelper._internal();
  static final MemberHelper instance = MemberHelper._internal();

  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  Future<FamilyMember> createMember(FamilyMember member) async {
    final db = await _dbHelper.database;
    await db.insert('family_members', member.toMap());

    await _dbHelper.addToSyncQueue(
      tableName: 'family_members',
      recordId: member.memberId,
      operation: 'insert',
    );

    return member;
  }

  Future<FamilyMember?> getMemberById(String memberId) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'family_members',
      where: 'member_id = ? AND is_deleted = ?',
      whereArgs: [memberId, 0],
    );

    if (maps.isNotEmpty) {
      return FamilyMember.fromMap(maps.first);
    }
    return null;
  }

  Future<List<FamilyMember>> getAllMembersByUser(String userId) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'family_members',
      where: 'user_id = ? AND is_deleted = ?',
      whereArgs: [userId, 0],
      orderBy: 'born_date ASC',
    );

    return List.generate(maps.length, (i) {
      return FamilyMember.fromMap(maps[i]);
    });
  }

  Future<List<FamilyMember>> getChildrenByParent(String parentId) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'family_members',
      where: 'parent_id = ? AND is_deleted = ?',
      whereArgs: [parentId, 0],
      orderBy: 'born_date ASC',
    );

    return List.generate(maps.length, (i) {
      return FamilyMember.fromMap(maps[i]);
    });
  }

  Future<FamilyMember?> getSpouse(String spouseId) async {
    return await getMemberById(spouseId);
  }

  Future<FamilyMember?> getParent(String parentId) async {
    return await getMemberById(parentId);
  }

  Future<List<FamilyMember>> getLivingMembers(String userId) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'family_members',
      where: 'user_id = ? AND is_dead = ? AND is_deleted = ?',
      whereArgs: [userId, 0, 0],
      orderBy: 'age DESC',
    );

    return List.generate(maps.length, (i) {
      return FamilyMember.fromMap(maps[i]);
    });
  }

  Future<List<FamilyMember>> getDeceasedMembers(String userId) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'family_members',
      where: 'user_id = ? AND is_dead = ? AND is_deleted = ?',
      whereArgs: [userId, 1, 0],
      orderBy: 'dead_date DESC',
    );

    return List.generate(maps.length, (i) {
      return FamilyMember.fromMap(maps[i]);
    });
  }

  Future<List<FamilyMember>> searchMembersByName(
    String userId,
    String name,
  ) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'family_members',
      where: 'user_id = ? AND name LIKE ? AND is_deleted = ?',
      whereArgs: [userId, '%$name%', 0],
    );

    return List.generate(maps.length, (i) {
      return FamilyMember.fromMap(maps[i]);
    });
  }

  Future<int> updateMember(FamilyMember member) async {
    final db = await _dbHelper.database;

    final updatedMember = member.copyWith(
      updatedAt: DateTime.now().millisecondsSinceEpoch,
    );

    final result = await db.update(
      'family_members',
      updatedMember.toMap(),
      where: 'member_id = ?',
      whereArgs: [member.memberId],
    );

    await _dbHelper.addToSyncQueue(
      tableName: 'family_members',
      recordId: member.memberId,
      operation: 'update',
    );

    return result;
  }

  Future<int> deleteMember(String memberId) async {
    final db = await _dbHelper.database;

    await db.update(
      'family_members',
      {'spouse_id': null, 'updated_at': DateTime.now().millisecondsSinceEpoch},
      where: 'spouse_id = ?',
      whereArgs: [memberId],
    );

    await db.update(
      'family_members',
      {'parent_id': null, 'updated_at': DateTime.now().millisecondsSinceEpoch},
      where: 'parent_id = ?',
      whereArgs: [memberId],
    );

    final result = await db.update(
      'family_members',
      {'is_deleted': 1, 'updated_at': DateTime.now().millisecondsSinceEpoch},
      where: 'member_id = ?',
      whereArgs: [memberId],
    );

    await _dbHelper.addToSyncQueue(
      tableName: 'family_members',
      recordId: memberId,
      operation: 'delete',
    );

    return result;
  }

  Future<Map<String, dynamic>> checkDeleteDependencies(String memberId) async {
    final db = await _dbHelper.database;

    final spouseCount = await db.rawQuery(
      'SELECT COUNT(*) as count FROM family_members WHERE spouse_id = ? AND is_deleted = ?',
      [memberId, 0],
    );

    final childrenCount = await db.rawQuery(
      'SELECT COUNT(*) as count FROM family_members WHERE parent_id = ? AND is_deleted = ?',
      [memberId, 0],
    );

    final eventsCount = await db.rawQuery(
      'SELECT COUNT(*) as count FROM events WHERE member_id = ? AND is_deleted = ?',
      [memberId, 0],
    );

    return {
      'hasSpouse': (Sqflite.firstIntValue(spouseCount) ?? 0) > 0,
      'spouseCount': Sqflite.firstIntValue(spouseCount) ?? 0,
      'hasChildren': (Sqflite.firstIntValue(childrenCount) ?? 0) > 0,
      'childrenCount': Sqflite.firstIntValue(childrenCount) ?? 0,
      'hasEvents': (Sqflite.firstIntValue(eventsCount) ?? 0) > 0,
      'eventsCount': Sqflite.firstIntValue(eventsCount) ?? 0,
    };
  }

  Future<int> getTotalMembers(String userId) async {
    final db = await _dbHelper.database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM family_members WHERE user_id = ? AND is_deleted = ?',
      [userId, 0],
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<List<FamilyMember>> getMembersByGender(
    String userId,
    String gender,
  ) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'family_members',
      where: 'user_id = ? AND gender = ? AND is_deleted = ?',
      whereArgs: [userId, gender, 0],
    );

    return List.generate(maps.length, (i) {
      return FamilyMember.fromMap(maps[i]);
    });
  }
}
