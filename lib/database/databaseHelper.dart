import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('family_tree.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(path, version: 5, onCreate: _createDB);
  }

  Future _createDB(Database db, int version) async {
    const idType = 'TEXT PRIMARY KEY';
    const textType = 'TEXT NOT NULL';
    const intType = 'INTEGER NOT NULL';
    const intTypeNull = 'INTEGER';
    const textTypeNull = 'TEXT';

    await db.execute('''
      CREATE TABLE users (
        user_id $idType,
        tai_khoan $textType UNIQUE,
        mat_khau $textType,
        created_at $intType,
        updated_at $intType,
        last_synced_at $intTypeNull,
        is_deleted INTEGER DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE family_members (
        member_id $idType,
        user_id $textType,
        name $textType,
        age $intTypeNull,
        gender $textTypeNull,
        address $textTypeNull,
        avatar_url $textTypeNull,
        contact $textTypeNull,
        notes $textTypeNull,
        parent_id $textTypeNull,
        spouse_id $textTypeNull,
        born_date $textTypeNull,
        is_dead INTEGER DEFAULT 0,
        dead_date $textTypeNull,
        created_at $intType,
        updated_at $intType,
        last_synced_at $intTypeNull,
        is_deleted INTEGER DEFAULT 0,
        FOREIGN KEY (user_id) REFERENCES users(user_id),
        FOREIGN KEY (parent_id) REFERENCES family_members(member_id)
      )
    ''');

    await db.execute('''
      CREATE TABLE events (
        event_id $idType,
        user_id $textType,
        title $textType,
        date $textType,
        type $textType,
        member_id $textType,
        note $textTypeNull,
        created_at $intType,
        updated_at $intType,
        last_synced_at $intTypeNull,
        is_deleted INTEGER DEFAULT 0,
        FOREIGN KEY (user_id) REFERENCES users(user_id)
      )
    ''');

    await db.execute('''
      CREATE TABLE sync_queue (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        table_name $textType,
        record_id $textType,
        operation $textType,
        data $textTypeNull,
        created_at $intType,
        synced INTEGER DEFAULT 0,
        error_message $textTypeNull
      )
    ''');

    await db.execute('CREATE INDEX idx_users_tai_khoan ON users(tai_khoan)');
    await db.execute('CREATE INDEX idx_family_user ON family_members(user_id)');
    await db.execute(
      'CREATE INDEX idx_family_parent ON family_members(parent_id)',
    );
    await db.execute(
      'CREATE INDEX idx_family_spouse ON family_members(spouse_id)',
    );
    await db.execute('CREATE INDEX idx_events_user ON events(user_id)');
    await db.execute('CREATE INDEX idx_events_member ON events(member_id)');
    await db.execute('CREATE INDEX idx_events_date ON events(date)');
    await db.execute(
      'CREATE INDEX idx_sync_pending ON sync_queue(synced, created_at)',
    );
  }

  Future close() async {
    final db = await instance.database;
    db.close();
  }

  Future deleteDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'family_tree.db');
    await databaseFactory.deleteDatabase(path);
  }

  Future<void> addToSyncQueue({
    required String tableName,
    required String recordId,
    required String operation,
    String? data,
  }) async {
    final db = await database;
    await db.insert('sync_queue', {
      'table_name': tableName,
      'record_id': recordId,
      'operation': operation,
      'data': data,
      'created_at': DateTime.now().millisecondsSinceEpoch,
      'synced': 0,
    });
  }

  Future<List<Map<String, dynamic>>> getPendingSyncItems() async {
    final db = await database;
    return await db.query(
      'sync_queue',
      where: 'synced = ?',
      whereArgs: [0],
      orderBy: 'created_at ASC',
    );
  }

  Future<void> markAsSynced(int id) async {
    final db = await database;
    await db.update(
      'sync_queue',
      {'synced': 1},
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
