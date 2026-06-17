import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/watch_item.dart';
import '../models/user_model.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('watchlog.db');
    return _database!;
  }

  Future<Database> _initDB(String fileName) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, fileName);
    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        username TEXT NOT NULL UNIQUE,
        email TEXT NOT NULL UNIQUE,
        password TEXT NOT NULL,
        createdAt TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE settings (
        key TEXT PRIMARY KEY,
        value TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE watchlist (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        userId INTEGER NOT NULL,
        title TEXT NOT NULL,
        type TEXT NOT NULL,
        status TEXT NOT NULL,
        rating INTEGER NOT NULL,
        notes TEXT,
        isFavorite INTEGER NOT NULL DEFAULT 0,
        createdAt TEXT NOT NULL,
        episode INTEGER DEFAULT 0,
        watchLink TEXT DEFAULT '',
        FOREIGN KEY (userId) REFERENCES users(id)
      )
    ''');
  }


  Future<int> registerUser(UserModel user) async {
    final db = await database;
    return await db.insert('users', user.toMap());
  }

  Future<UserModel?> loginUser(String emailOrUsername, String password) async {
    final db = await database;
    final maps = await db.query(
      'users',
      where: '(email = ? OR username = ?) AND password = ?',
      whereArgs: [emailOrUsername, emailOrUsername, password],
    );
    if (maps.isEmpty) return null;
    return UserModel.fromMap(maps.first);
  }

  Future<bool> isEmailTaken(String email) async {
    final db = await database;
    final maps = await db.query('users', where: 'email = ?', whereArgs: [email]);
    return maps.isNotEmpty;
  }

  Future<bool> isUsernameTaken(String username) async {
    final db = await database;
    final maps = await db.query('users', where: 'username = ?', whereArgs: [username]);
    return maps.isNotEmpty;
  }


  Future<void> saveSession(int userId) async {
    final db = await database;
    await db.insert(
      'settings',
      {'key': 'current_user_id', 'value': '$userId'},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<int?> getSavedSession() async {
    final db = await database;
    final maps = await db.query('settings', where: 'key = ?', whereArgs: ['current_user_id']);
    if (maps.isEmpty) return null;
    return int.tryParse(maps.first['value'] as String);
  }

  Future<void> clearSession() async {
    final db = await database;
    await db.delete('settings', where: 'key = ?', whereArgs: ['current_user_id']);
  }

  Future<UserModel?> getUserById(int id) async {
    final db = await database;
    final maps = await db.query('users', where: 'id = ?', whereArgs: [id]);
    if (maps.isEmpty) return null;
    return UserModel.fromMap(maps.first);
  }


  Future<int> insertItem(WatchItem item) async {
    final db = await database;
    return await db.insert('watchlist', item.toMap());
  }

  Future<List<WatchItem>> getAllItems(int userId) async {
    final db = await database;
    final maps = await db.query('watchlist', where: 'userId = ?', whereArgs: [userId], orderBy: 'createdAt DESC');
    return maps.map((m) => WatchItem.fromMap(m)).toList();
  }

  Future<List<WatchItem>> getItemsByType(int userId, String type) async {
    final db = await database;
    final maps = await db.query(
      'watchlist',
      where: 'userId = ? AND type = ?',
      whereArgs: [userId, type],
      orderBy: 'createdAt DESC',
    );
    return maps.map((m) => WatchItem.fromMap(m)).toList();
  }

  Future<List<WatchItem>> getFavorites(int userId) async {
    final db = await database;
    final maps = await db.query(
      'watchlist',
      where: 'userId = ? AND isFavorite = ?',
      whereArgs: [userId, 1],
      orderBy: 'createdAt DESC',
    );
    return maps.map((m) => WatchItem.fromMap(m)).toList();
  }

  Future<List<WatchItem>> getRecentItems(int userId, int limit) async {
    final db = await database;
    final maps = await db.query('watchlist', where: 'userId = ?', whereArgs: [userId], orderBy: 'createdAt DESC', limit: limit);
    return maps.map((m) => WatchItem.fromMap(m)).toList();
  }

  Future<int> updateItem(WatchItem item) async {
    final db = await database;
    return await db.update('watchlist', item.toMap(), where: 'id = ?', whereArgs: [item.id]);
  }

  Future<void> toggleFavorite(int id, int currentValue) async {
    final db = await database;
    await db.update('watchlist', {'isFavorite': currentValue == 1 ? 0 : 1}, where: 'id = ?', whereArgs: [id]);
  }

  Future<int> deleteItem(int id) async {
    final db = await database;
    return await db.delete('watchlist', where: 'id = ?', whereArgs: [id]);
  }

  Future<Map<String, int>> getStatistics(int userId) async {
    final db = await database;
    int q(List<Map> r) => (r.first['count'] as int?) ?? 0;

    final total     = q(await db.rawQuery("SELECT COUNT(*) as count FROM watchlist WHERE userId=$userId"));
    final film      = q(await db.rawQuery("SELECT COUNT(*) as count FROM watchlist WHERE userId=$userId AND type='Film'"));
    final dizi      = q(await db.rawQuery("SELECT COUNT(*) as count FROM watchlist WHERE userId=$userId AND type='Dizi'"));
    final anime     = q(await db.rawQuery("SELECT COUNT(*) as count FROM watchlist WHERE userId=$userId AND type='Anime'"));
    final watching  = q(await db.rawQuery("SELECT COUNT(*) as count FROM watchlist WHERE userId=$userId AND status='İzleniyor'"));
    final completed = q(await db.rawQuery("SELECT COUNT(*) as count FROM watchlist WHERE userId=$userId AND status='Tamamlandı'"));
    final planned   = q(await db.rawQuery("SELECT COUNT(*) as count FROM watchlist WHERE userId=$userId AND status='İzlenecek'"));
    final avgResult = await db.rawQuery("SELECT AVG(rating) as avg FROM watchlist WHERE userId=$userId AND rating > 0");
    final avg       = ((avgResult.first['avg'] as double?) ?? 0.0).round();
    final favorites = q(await db.rawQuery("SELECT COUNT(*) as count FROM watchlist WHERE userId=$userId AND isFavorite=1"));

    return {
      'total': total, 'film': film, 'dizi': dizi, 'anime': anime,
      'watching': watching, 'completed': completed, 'planned': planned,
      'avgRating': avg, 'favorites': favorites,
    };
  }

  Future<List<WatchItem>> getItemsByStatus(int userId, String status) async {
    final db = await database;
    final maps = await db.query(
      'watchlist',
      where: 'userId = ? AND status = ?',
      whereArgs: [userId, status],
      orderBy: 'createdAt DESC',
    );
    return maps.map((m) => WatchItem.fromMap(m)).toList();
  }
}
