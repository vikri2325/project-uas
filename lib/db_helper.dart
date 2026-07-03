// ignore: file_names
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DbHelper {
  static Database? _db;

  Future<Database> get db async {
    if (_db != null) return _db!;
    _db = await _initDb();
    return _db!;
  }

  Future<Database> _initDb() async {
    String path = join(await getDatabasesPath(), 'project_uas.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE user(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            username TEXT NOT NULL,
            password TEXT NOT NULL
          )
        ''');
        //CEREATE TABLE INPUT_PRODUKSI
        await db.execute('''
          CREATE TABLE input_produksi(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          nama TEXT NOT NULL,
          nama_barang TEXT NOT NULL,
          tipe TEXT NOT NULL,
          jam TEXT NOT NULL,
          target INTEGER NOT NULL,
          qtyok INTEGER NOT NULL,
          qtyng INTEGER NOT NULL,
          total INTEGER DEFAULT 0,
          mesin TEXT not NULL,
          keterangan TEXT NOT NULL
          )
        ''');
      },
    );
  }

  // Returns true jika berhasil register
  Future<bool> register(String username, String password) async {
    if (username.trim().isEmpty || password.trim().isEmpty) {
      return false;
    }

    final result = await (await db).insert('user', {
      'username': username,
      'password': password,
    });

    return result > 0;
  }

  // Returns Map user jika login berhasil, null jika gagal
  Future<Map<String, dynamic>?> login(String username, String password) async {
    var dbClient = await db;
    var res = await dbClient.query(
      'user',
      where: 'username = ? AND password = ?',
      whereArgs: [username, password],
    );
    return res.isNotEmpty ? res.first : null;
  }

  //READ TABEL INPUT_PRODUKSI
  Future<List<Map<String, dynamic>>> getInputProduksi() async {
    var dbClient = await db;
    return await dbClient.query('input_produksi', orderBy: 'id ASC');
  }

  // INSERT TABEL INPUT_PRODUKSI
  Future<int> tambahInputProduksi(Map<String, dynamic> data) async {
    var dbClient = await db;
    return await dbClient.insert('input_produksi', data);
  }

  // UPDATE TABEL INPUT_PRODUKSI
  Future<int> updateInputProduksi(int id, Map<String, dynamic> data) async {
    var dbClient = await db;

    return await dbClient.update(
      'input_produksi',
      data,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  //DELETE TABEL INPUT_PRODUKSI
  Future<int> deleteInputProduksi(int id) async {
    var dbClient = await db;

    return await dbClient.delete(
      'input_produksi',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<List<Map<String, dynamic>>> searchData(String keyword) async {
    var dbClient = await db;

    return await dbClient.rawQuery(
      '''
    SELECT * FROM input_produksi
    WHERE LOWER(nama) LIKE LOWER(?)
    ''',
      ['%$keyword%'],
    );
  }
}
