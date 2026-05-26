import 'package:intl/intl.dart';

enum Categoria {
  transito,
  iluminacao,
  saneamento,
  seguranca,
  limpezaUrbana,
  desastreNatural,
}

enum Prioridade {
  baixa,
  media,
  alta,
  critica,
}

enum Status {
  aberto,
  emAndamento,
  concluido,
}

class Chamado {
  final int? id;
  final String titulo;
  final String descricao;
  final Categoria categoria;
  final Prioridade prioridade;
  final String bairro;
  final String responsavel;
  final DateTime dataAbertura;
  final Status status;

  Chamado({
    this.id,
    required this.titulo,
    required this.descricao,
    required this.categoria,
    required this.prioridade,
    required this.bairro,
    required this.responsavel,
    required this.dataAbertura,
    required this.status,
  });

  int get prioridadeValor {
    switch (prioridade) {
      case Prioridade.baixa: return 0;
      case Prioridade.media: return 1;
      case Prioridade.alta: return 2;
      case Prioridade.critica: return 3;
    }
  }

  String get tempoDesdeAbertura {
    final diff = DateTime.now().difference(dataAbertura);
    if (diff.inDays > 0) return '${diff.inDays} dias';
    if (diff.inHours > 0) return '${diff.inHours} horas';
    if (diff.inMinutes > 0) return '${diff.inMinutes} minutos';
    return 'Agora';
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'titulo': titulo,
      'descricao': descricao,
      'categoria': categoria.name,
      'prioridade': prioridade.name,
      'bairro': bairro,
      'responsavel': responsavel,
      'dataAbertura': dataAbertura.toIso8601String(),
      'status': status.name,
    };
  }

  factory Chamado.fromMap(Map<String, dynamic> map) {
    return Chamado(
      id: map['id'],
      titulo: map['titulo'],
      descricao: map['descricao'],
      categoria: Categoria.values.firstWhere((e) => e.name == map['categoria']),
      prioridade: Prioridade.values.firstWhere((e) => e.name == map['prioridade']),
      bairro: map['bairro'],
      responsavel: map['responsavel'],
      dataAbertura: DateTime.parse(map['dataAbertura']),
      status: Status.values.firstWhere((e) => e.name == map['status']),
    );
  }

  Chamado copyWith({
    int? id,
    String? titulo,
    String? descricao,
    Categoria? categoria,
    Prioridade? prioridade,
    String? bairro,
    String? responsavel,
    DateTime? dataAbertura,
    Status? status,
  }) {
    return Chamado(
      id: id ?? this.id,
      titulo: titulo ?? this.titulo,
      descricao: descricao ?? this.descricao,
      categoria: categoria ?? this.categoria,
      prioridade: prioridade ?? this.prioridade,
      bairro: bairro ?? this.bairro,
      responsavel: responsavel ?? this.responsavel,
      dataAbertura: dataAbertura ?? this.dataAbertura,
      status: status ?? this.status,
    );
  }
}
