import '../database/database_helper.dart';
import '../models/chamado_model.dart';

class ChamadoRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  Future<int> insert(Chamado chamado) async {
    final db = await _dbHelper.database;
    return await db.insert('chamados', chamado.toMap());
  }

  Future<List<Chamado>> getAll() async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query('chamados');
    return List.generate(maps.length, (i) => Chamado.fromMap(maps[i]));
  }

  Future<int> update(Chamado chamado) async {
    final db = await _dbHelper.database;
    return await db.update(
      'chamados',
      chamado.toMap(),
      where: 'id = ?',
      whereArgs: [chamado.id],
    );
  }

  Future<int> delete(int id) async {
    final db = await _dbHelper.database;
    return await db.delete(
      'chamados',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<bool> existsByTitulo(String titulo) async {
    final db = await _dbHelper.database;
    final res = await db.query('chamados', where: 'titulo = ?', whereArgs: [titulo]);
    return res.isNotEmpty;
  }
}
