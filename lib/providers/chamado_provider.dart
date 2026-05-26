import 'package:flutter/material.dart';
import '../models/chamado_model.dart';
import '../repositories/chamado_repository.dart';

class ChamadoProvider extends ChangeNotifier {
  final ChamadoRepository _repository = ChamadoRepository();
  List<Chamado> _chamados = [];
  bool _isLoading = false;
  String _searchQuery = '';
  String? _filterBairro;

  List<Chamado> get chamados {
    List<Chamado> filtered = _chamados.where((c) {
      final matchesSearch = c.titulo.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          c.descricao.toLowerCase().contains(_searchQuery.toLowerCase());
      final matchesBairro = _filterBairro == null || c.bairro == _filterBairro;
      return matchesSearch && matchesBairro;
    }).toList();

    // Sort by priority and then by date
    filtered.sort((a, b) {
      int cmp = b.prioridadeValor.compareTo(a.prioridadeValor);
      if (cmp != 0) return cmp;
      return b.dataAbertura.compareTo(a.dataAbertura);
    });

    return filtered;
  }

  bool get isLoading => _isLoading;
  int get totalChamados => _chamados.length;
  int get abertos => _chamados.where((c) => c.status == Status.aberto).length;
  int get emAndamento => _chamados.where((c) => c.status == Status.emAndamento).length;
  int get concluidos => _chamados.where((c) => c.status == Status.concluido).length;
  int get criticos => _chamados.where((c) => c.prioridade == Prioridade.critica).length;

  Future<void> loadChamados() async {
    _isLoading = true;
    notifyListeners();
    _chamados = await _repository.getAll();
    _isLoading = false;
    notifyListeners();
  }

  Future<String?> addChamado(Chamado chamado) async {
    if (chamado.titulo.isEmpty) return "Título não pode ser vazio";
    if (chamado.descricao.isEmpty) return "Descrição não pode ser vazia";
    if (chamado.bairro.isEmpty) return "Bairro não pode ser vazio";
    
    if (await _repository.existsByTitulo(chamado.titulo)) {
      return "Já existe um chamado com este título";
    }

    await _repository.insert(chamado);
    await loadChamados();
    return null;
  }

  Future<void> updateStatus(Chamado chamado, Status novoStatus) async {
    if (chamado.status == Status.concluido) return;
    
    final updated = chamado.copyWith(status: novoStatus);
    await _repository.update(updated);
    await loadChamados();
  }

  Future<void> updatePrioridade(Chamado chamado, Prioridade novaPrioridade) async {
    final updated = chamado.copyWith(prioridade: novaPrioridade);
    await _repository.update(updated);
    await loadChamados();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setFilterBairro(String? bairro) {
    _filterBairro = bairro;
    notifyListeners();
  }

  List<String> get bairrosDisponiveis {
    return _chamados.map((c) => c.bairro).toSet().toList();
  }
}
