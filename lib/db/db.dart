import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DBHelper {
  static Database? _db;

  static Future<Database> get db async {
    if (_db != null) return _db!;
    _db = await initDB();
    return _db!;
  }

  static Future<Database> initDB() async {
    String path = join(await getDatabasesPath(), 'user.db');

    return await openDatabase(
      path,
      version: 2,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE users (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT,
            email TEXT UNIQUE,
            password TEXT
          )
        ''');
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute('ALTER TABLE users ADD COLUMN name TEXT');
        }
      },
    );
  }

  /// 🔍 CHECK IF USER EXISTS
  static Future<bool> userExists(String email) async {
    final dbClient = await db;
    final res = await dbClient.query(
      'users',
      where: 'email = ?',
      whereArgs: [email],
    );
    return res.isNotEmpty;
  }

  /// 🆕 SIGNUP WITH VALIDATION
  static Future<bool> signup(
      String name,
      String email,
      String password,
      ) async {
    final dbClient = await db;

    final exists = await userExists(email);
    if (exists) {
      return false; // user already exists
    }

    await dbClient.insert('users', {
      'name': name,
      'email': email,
      'password': password,
    });

    return true;
  }

  /// 🔐 LOGIN
  static Future<bool> login(String email, String password) async {
    final dbClient = await db;
    final res = await dbClient.query(
      'users',
      where: 'email = ? AND password = ?',
      whereArgs: [email, password],
    );
    return res.isNotEmpty;
  }
}
