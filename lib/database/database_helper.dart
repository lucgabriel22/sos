import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  static Database? _database;

  factory DatabaseHelper() => _instance;

  DatabaseHelper._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'cidade_ativa.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE usuarios (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        cpf TEXT UNIQUE,
        senha TEXT,
        nome TEXT,
        role TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE chamados (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        titulo TEXT,
        descricao TEXT,
        categoria TEXT,
        prioridade TEXT,
        bairro TEXT,
        responsavel TEXT,
        dataAbertura TEXT,
        status TEXT
      )
    ''');

    // Seed default users
    await db.insert('usuarios', {
      'cpf': '123',
      'senha': '123',
      'nome': 'Cidadão Comum',
      'role': 'user'
    });
    await db.insert('usuarios', {
      'cpf': '321',
      'senha': '321',
      'nome': 'Agente Municipal',
      'role': 'agente'
    });
  }
}
