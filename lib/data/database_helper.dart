import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/emergency_contact.dart';
import '../models/user_profile.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._();
  DatabaseHelper._();

  Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'safeassist_local.db');
    _db = await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE user_profile (
            id INTEGER PRIMARY KEY,
            fullName TEXT NOT NULL,
            contactNumber TEXT NOT NULL,
            barangay TEXT NOT NULL,
            purok TEXT NOT NULL,
            streetOrHousehold TEXT NOT NULL,
            landmark TEXT NOT NULL,
            mobilityProfile TEXT NOT NULL,
            assistanceNotes TEXT NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE emergency_contacts (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            relationshipOrRole TEXT NOT NULL,
            phoneNumber TEXT NOT NULL,
            isPrimary INTEGER NOT NULL DEFAULT 0
          )
        ''');
      },
    );
    return _db!;
  }

  Future<UserProfile> getProfile() async {
    final db = await database;
    final rows = await db.query(
      'user_profile',
      where: 'id = ?',
      whereArgs: [1],
      limit: 1,
    );
    if (rows.isEmpty) return const UserProfile();
    return UserProfile.fromMap(rows.first);
  }

  Future<void> upsertProfile(UserProfile profile) async {
    final db = await database;
    await db.insert(
      'user_profile',
      profile.copyWith(id: 1).toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<EmergencyContact>> getContacts() async {
    final db = await database;
    final rows = await db.query(
      'emergency_contacts',
      orderBy: 'isPrimary DESC, name ASC',
    );
    return rows.map(EmergencyContact.fromMap).toList();
  }

  Future<void> insertOrUpdateContact(EmergencyContact contact) async {
    final db = await database;
    await db.insert(
      'emergency_contacts',
      contact.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteContact(int id) async {
    final db = await database;
    await db.delete(
      'emergency_contacts',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> pinPrimaryContact(int contactId) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.update('emergency_contacts', {'isPrimary': 0});
      await txn.update(
        'emergency_contacts',
        {'isPrimary': 1},
        where: 'id = ?',
        whereArgs: [contactId],
      );
    });
  }

  Future<void> clearPrimaryContacts() async {
    final db = await database;
    await db.update('emergency_contacts', {'isPrimary': 0});
  }
}