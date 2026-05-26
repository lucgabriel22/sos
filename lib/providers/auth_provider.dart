import 'package:flutter/material.dart';
import '../models/usuario_model.dart';
import '../database/database_helper.dart';

class AuthProvider extends ChangeNotifier {
  Usuario? _user;
  bool _isLoading = false;

  Usuario? get user => _user;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _user != null;

  Future<bool> login(String cpf, String senha) async {
    _isLoading = true;
    notifyListeners();

    final db = await DatabaseHelper().database;
    final List<Map<String, dynamic>> maps = await db.query(
      'usuarios',
      where: 'cpf = ? AND senha = ?',
      whereArgs: [cpf, senha],
    );

    _isLoading = false;
    if (maps.isNotEmpty) {
      _user = Usuario.fromMap(maps.first);
      notifyListeners();
      return true;
    }

    notifyListeners();
    return false;
  }

  void logout() {
    _user = null;
    notifyListeners();
  }
}
