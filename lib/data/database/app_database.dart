import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class AppDatabase {
  // singleton database instance
  static final AppDatabase instance =
  AppDatabase._init();

  static Database? _database;

  AppDatabase._init();

  Future<Database> get database async {
    // return existing database if already initialized
    if (_database != null) return _database!;

    _database = await _initDB('reloop.db');

    return _database!;
  }

  Future<Database> _initDB(
      String fileName,
      ) async {
    final dbPath =
    await getDatabasesPath();

    final path = join(
      dbPath,
      fileName,
    );

    return await openDatabase(
      path,
      version: 9,
      onCreate: _createDB,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _createDB(
      Database db,
      int version,
      ) async {
    // users table
    await db.execute('''
CREATE TABLE users(
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT NOT NULL,
  email TEXT NOT NULL UNIQUE,
  password TEXT NOT NULL,
  role TEXT NOT NULL,
  location_name TEXT,
  latitude REAL,
  longitude REAL
)
    ''');

    // providers table
    await db.execute('''
      CREATE TABLE providers (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        business_name TEXT NOT NULL,
        email TEXT NOT NULL,
        phone TEXT NOT NULL,
        category TEXT NOT NULL,
        address TEXT NOT NULL,
        latitude REAL NOT NULL,
        longitude REAL NOT NULL,
        is_active INTEGER NOT NULL
      )
    ''');

    await _createStoresTable(db);

    // food items table
    await db.execute('''
      CREATE TABLE food_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        description TEXT NOT NULL,
        category TEXT NOT NULL,
        original_price REAL NOT NULL,
        discounted_price REAL NOT NULL,
        provider_id INTEGER NOT NULL,
        expiry_time TEXT NOT NULL,
        is_available INTEGER NOT NULL,
        quantity INTEGER NOT NULL DEFAULT 1,
        image_path TEXT,
        rating REAL NOT NULL DEFAULT 0,
        rating_count INTEGER NOT NULL DEFAULT 0,
        FOREIGN KEY (provider_id) REFERENCES providers (id)
      )
    ''');

    // orders table
    await db.execute('''
      CREATE TABLE orders (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        food_item_id INTEGER NOT NULL,
        quantity INTEGER NOT NULL,
        status TEXT NOT NULL,
        created_at TEXT NOT NULL,
        FOREIGN KEY (user_id) REFERENCES users (id),
        FOREIGN KEY (food_item_id) REFERENCES food_items (id)
      )
    ''');

    await _createFavoritesTable(db);
    await _createPaymentsTable(db);
    await _createRatingsTable(db);
  }

  // handle database updates between versions
  Future<void> _onUpgrade(
      Database db,
      int oldVersion,
      int newVersion,
      ) async {
    if (oldVersion < 2) {
      await _addColumnIfMissing(
        db,
        tableName: 'food_items',
        columnName: 'image_path',
        definition: 'TEXT',
      );
    }

    if (oldVersion < 3) {
      await _addColumnIfMissing(
        db,
        tableName: 'users',
        columnName: 'latitude',
        definition: 'REAL',
      );

      await _addColumnIfMissing(
        db,
        tableName: 'users',
        columnName: 'longitude',
        definition: 'REAL',
      );

      await db.execute('''
        CREATE TABLE IF NOT EXISTS providers (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          business_name TEXT NOT NULL,
          email TEXT NOT NULL,
          phone TEXT NOT NULL,
          category TEXT NOT NULL,
          address TEXT NOT NULL,
          latitude REAL NOT NULL,
          longitude REAL NOT NULL,
          is_active INTEGER NOT NULL
        )
      ''');

      await _addColumnIfMissing(
        db,
        tableName: 'food_items',
        columnName: 'quantity',
        definition:
        'INTEGER NOT NULL DEFAULT 1',
      );
    }

    if (oldVersion < 4) {
      await _createStoresTable(db);
    }

    if (oldVersion < 5) {
      await _createFavoritesTable(db);
    }

    if (oldVersion < 6) {
      await _createPaymentsTable(db);
    }

    if (oldVersion < 7) {
      await _addColumnIfMissing(
        db,
        tableName: 'users',
        columnName: 'location_name',
        definition: 'TEXT',
      );
    }

    if (oldVersion < 8) {
      await _addColumnIfMissing(
        db,
        tableName: 'food_items',
        columnName: 'rating',
        definition:
        'REAL NOT NULL DEFAULT 0',
      );

      await _addColumnIfMissing(
        db,
        tableName: 'food_items',
        columnName: 'rating_count',
        definition:
        'INTEGER NOT NULL DEFAULT 0',
      );
    }

    if (oldVersion < 9) {
      await _createRatingsTable(db);
    }
  }

  // stores table
  Future<void> _createStoresTable(
      Database db,
      ) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS stores (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        provider_id INTEGER NOT NULL,
        store_name TEXT NOT NULL,
        description TEXT NOT NULL,
        category TEXT NOT NULL,
        location_name TEXT NOT NULL,
        latitude REAL NOT NULL,
        longitude REAL NOT NULL,
        phone TEXT NOT NULL,
        image_path TEXT
      )
    ''');
  }

  // favorites table
  Future<void> _createFavoritesTable(
      Database db,
      ) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS favorites (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        food_item_id INTEGER NOT NULL,
        UNIQUE(user_id, food_item_id),
        FOREIGN KEY (user_id) REFERENCES users (id),
        FOREIGN KEY (food_item_id) REFERENCES food_items (id)
      )
    ''');
  }

  // payments table
  Future<void> _createPaymentsTable(
      Database db,
      ) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS payments (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        order_id INTEGER NOT NULL,
        user_id INTEGER NOT NULL,
        method TEXT NOT NULL,
        amount REAL NOT NULL,
        status TEXT NOT NULL,
        transaction_ref TEXT NOT NULL,
        created_at TEXT NOT NULL,
        FOREIGN KEY (order_id) REFERENCES orders (id),
        FOREIGN KEY (user_id) REFERENCES users (id)
      )
    ''');
  }

  // ratings table
  Future<void> _createRatingsTable(
      Database db,
      ) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS ratings (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        food_item_id INTEGER NOT NULL,
        rating REAL NOT NULL,
        comment TEXT,
        created_at TEXT NOT NULL,
        UNIQUE(user_id, food_item_id),
        FOREIGN KEY (user_id) REFERENCES users (id),
        FOREIGN KEY (food_item_id) REFERENCES food_items (id)
      )
    ''');
  }

  // add column safely if it does not already exist
  Future<void> _addColumnIfMissing(
      Database db, {
        required String tableName,
        required String columnName,
        required String definition,
      }) async {
    final columns = await db.rawQuery(
      'PRAGMA table_info($tableName)',
    );

    final exists = columns.any(
          (column) =>
      column['name'] == columnName,
    );

    if (!exists) {
      await db.execute(
        'ALTER TABLE $tableName ADD COLUMN $columnName $definition',
      );
    }
  }

  // close database connection
  Future<void> close() async {
    final db = await instance.database;

    await db.close();

    _database = null;
  }
}