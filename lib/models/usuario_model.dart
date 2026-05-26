enum UserRole { user, agente }

class Usuario {
  final int? id;
  final String cpf;
  final String senha;
  final String nome;
  final UserRole role;

  Usuario({
    this.id,
    required this.cpf,
    required this.senha,
    required this.nome,
    required this.role,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'cpf': cpf,
      'senha': senha,
      'nome': nome,
      'role': role.name,
    };
  }

  factory Usuario.fromMap(Map<String, dynamic> map) {
    return Usuario(
      id: map['id'],
      cpf: map['cpf'],
      senha: map['senha'],
      nome: map['nome'],
      role: UserRole.values.firstWhere((e) => e.name == map['role']),
    );
  }
}
