import 'dart:convert';
import 'dart:isolate';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import 'models.dart';

late final AppDatabase db;

class AppDatabase {
  AppDatabase._(this._database);

  final Database _database;

  static final _emailRe = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  static Future<AppDatabase> open([String? path]) async {
    final databasePath =
        path ?? p.join(await getDatabasesPath(), 'stylets.db');

    final database = await openDatabase(
      databasePath,
      version: 2,
      onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE users (
            id INTEGER PRIMARY KEY,
            email TEXT NOT NULL UNIQUE,
            password_hash TEXT NOT NULL,
            aesthetic TEXT
          )
        ''');

        await _createOutfitsTable(db);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await _createOutfitsTable(db);
        }
      },
    );

    return AppDatabase._(database);
  }

  static Future<void> _createOutfitsTable(Database db) async {
    await db.execute('''
      CREATE TABLE outfits (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL REFERENCES users(id),
        category TEXT NOT NULL,
        title TEXT NOT NULL,
        notes TEXT NOT NULL,
        image BLOB NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('CREATE INDEX outfits_by_user ON outfits (user_id, id)');
  }

  Future<void> close() => _database.close();

  // PBKDF2-HMAC-SHA256 runs in a separate isolate to keep the UI responsive.
  static Future<String> _derivePasswordHash(String password, String salt) =>
      Isolate.run(() {
        final hmac = Hmac(sha256, utf8.encode(password));
        var block = hmac.convert([...base64Decode(salt), 0, 0, 0, 1]).bytes;
        final hash = Uint8List.fromList(block);

        for (var round = 1; round < 600000; round++) {
          block = hmac.convert(block).bytes;
          for (var i = 0; i < hash.length; i++) {
            hash[i] ^= block[i];
          }
        }

        return base64Encode(hash);
      });

  Future<User> register(String email, String password) async {
    email = email.trim().toLowerCase();

    if (!_emailRe.hasMatch(email)) {
      throw AuthException('Please enter a valid email.');
    }
    if (password.length < 6) {
      throw AuthException('Password must be at least 6 characters.');
    }

    final random = Random.secure();
    final salt = base64Encode(List.generate(16, (_) => random.nextInt(256)));
    final hash = await _derivePasswordHash(password, salt);

    try {
      final id = await _database.insert('users', {
        'email': email,
        'password_hash': '$salt:$hash',
      });

      return User(id, email, null);
    } on DatabaseException catch (error) {
      if (error.isUniqueConstraintError('users.email')) {
        throw AuthException('That email is already registered.');
      }
      rethrow;
    }
  }

  Future<User> login(String email, String password) async {
    email = email.trim().toLowerCase();

    final rows = await _database.query(
      'users',
      where: 'email = ?',
      whereArgs: [email],
      limit: 1,
    );

    if (rows.isEmpty) {
      throw AuthException('Wrong email or password.');
    }

    final row = rows.single;
    final stored = (row['password_hash'] as String).split(':');

    if (stored.length != 2) {
      throw AuthException('Wrong email or password.');
    }

    final hash = await _derivePasswordHash(password, stored[0]);
    if (hash != stored[1]) {
      throw AuthException('Wrong email or password.');
    }

    return User(row['id'] as int, email, row['aesthetic'] as String?);
  }

  Future<void> setAesthetic(int userId, String aestheticId) async {
    if (aestheticById(aestheticId) == null) {
      throw ArgumentError('Unknown aesthetic $aestheticId');
    }

    await _database.update(
      'users',
      {'aesthetic': aestheticId},
      where: 'id = ?',
      whereArgs: [userId],
    );
  }

  Future<int> addOutfit({
    required int userId,
    required String category,
    required String title,
    String notes = '',
    required Uint8List image,
  }) {
    final trimmedTitle = title.trim();

    return _database.insert('outfits', {
      'user_id': userId,
      'category': category,
      'title': trimmedTitle.isEmpty ? 'Untitled fit' : trimmedTitle,
      'notes': notes.trim(),
      'image': image,
      'created_at': DateTime.now().toIso8601String(),
    });
  }

  Future<List<Outfit>> outfits(int userId, {String? category}) async {
    final rows = await _database.query(
      'outfits',
      where: category == null ? 'user_id = ?' : 'user_id = ? AND category = ?',
      whereArgs: [userId, ?category],
      orderBy: 'id DESC',
    );

    return rows.map((row) {
      return Outfit(
        id: row['id'] as int,
        userId: row['user_id'] as int,
        category: row['category'] as String,
        title: row['title'] as String,
        notes: row['notes'] as String,
        image: row['image'] as Uint8List,
        createdAt: row['created_at'] as String,
      );
    }).toList();
  }

  Future<void> deleteOutfit(int userId, int outfitId) async {
    await _database.delete(
      'outfits',
      where: 'id = ? AND user_id = ?',
      whereArgs: [outfitId, userId],
    );
  }
}