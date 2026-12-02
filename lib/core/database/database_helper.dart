import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  static const String _databaseName = 'movie_discovery.db';
  static const int _databaseVersion = 7;

  static const String remindersTable = 'reminders';
  static const String libraryTable = 'library';
  static const String usersTable = 'users';

  Database? _database;

  Future<Database> get database async {
    _database ??= await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = p.join(dbPath, _databaseName);

    return openDatabase(
      path,
      version: _databaseVersion,
      onCreate: (db, version) async {
        await _createRemindersTable(db);
        await _createUsersTable(db);
        await _createLibraryTable(db);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 7) {
          await db.execute('DROP TABLE IF EXISTS $remindersTable');
          await _createRemindersTable(db);
        }
      },
    );
  }

  Future<void> _createRemindersTable(Database db) async {
    await db.execute('''
      CREATE TABLE $remindersTable (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id TEXT NOT NULL,
        movie_id INTEGER NOT NULL,
        title TEXT NOT NULL,
        poster_path TEXT,
        release_date TEXT NOT NULL,
        scheduled_time TEXT NOT NULL,
        created_at TEXT NOT NULL,
        UNIQUE(user_id, movie_id)
      )
    ''');

    await db.execute('''
      CREATE INDEX idx_reminders_user
      ON $remindersTable (user_id)
    ''');
  }

  Future<void> _createUsersTable(Database db) async {
    await db.execute('''
      CREATE TABLE $usersTable (
        id TEXT PRIMARY KEY,
        local_photo_path TEXT
      )
    ''');
  }

  Future<void> _createLibraryTable(Database db) async {
    await db.execute('''
      CREATE TABLE $libraryTable (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id TEXT NOT NULL,
        movie_id INTEGER NOT NULL,
        title TEXT NOT NULL,
        poster_path TEXT,
        local_poster_path TEXT,
        backdrop_path TEXT,
        overview TEXT,
        vote_average REAL,
        release_date TEXT,
        media_type TEXT NOT NULL,
        genre_ids TEXT NOT NULL,
        category TEXT NOT NULL,
        created_at TEXT NOT NULL,
        UNIQUE(user_id, movie_id, media_type, category)
      )
    ''');

    await db.execute('''
      CREATE INDEX idx_library_user_category
      ON $libraryTable (user_id, category)
    ''');

    await db.execute('''
      CREATE INDEX idx_library_user_movie
      ON $libraryTable (user_id, movie_id, media_type)
    ''');
  }

  Future<void> closeDatabase() async {
    await _database?.close();
    _database = null;
  }
}
