import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/chamado_model.dart';
import '../providers/chamado_provider.dart';
import '../providers/auth_provider.dart';
import '../utils/app_colors.dart';

class CadastroScreen extends StatefulWidget {
  const CadastroScreen({super.key});

  @override
  State<CadastroScreen> createState() => _CadastroScreenState();
}

class _CadastroScreenState extends State<CadastroScreen> {
  final _formKey = GlobalKey<FormState>();
  final _tituloController = TextEditingController();
  final _descricaoController = TextEditingController();
  final _bairroController = TextEditingController();
  
  Categoria _categoria = Categoria.transito;
  Prioridade _prioridade = Prioridade.media;

  void _salvar() async {
    if (!_formKey.currentState!.validate()) return;

    final user = Provider.of<AuthProvider>(context, listen: false).user;
    
    final novoChamado = Chamado(
      titulo: _tituloController.text,
      descricao: _descricaoController.text,
      categoria: _categoria,
      prioridade: _prioridade,
      bairro: _bairroController.text,
      responsavel: user?.nome ?? 'Anônimo',
      dataAbertura: DateTime.now(),
      status: Status.aberto,
    );

    final error = await Provider.of<ChamadoProvider>(context, listen: false).addChamado(novoChamado);

    if (error == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Chamado registrado com sucesso!'), backgroundColor: Colors.green),
        );
        Navigator.pop(context);
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error), backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Novo Chamado', style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        foregroundColor: AppColors.primary,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _tituloController,
                decoration: const InputDecoration(labelText: 'Título do Problema', border: OutlineInputBorder()),
                validator: (v) => v!.isEmpty ? 'Obrigatório' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descricaoController,
                maxLines: 3,
                decoration: const InputDecoration(labelText: 'Descrição Detalhada', border: OutlineInputBorder()),
                validator: (v) => v!.isEmpty ? 'Obrigatório' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _bairroController,
                decoration: const InputDecoration(labelText: 'Bairro', border: OutlineInputBorder()),
                validator: (v) => v!.isEmpty ? 'Obrigatório' : null,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<Categoria>(
                value: _categoria,
                decoration: const InputDecoration(labelText: 'Categoria', border: OutlineInputBorder()),
                items: Categoria.values.map((c) => DropdownMenuItem(
                  value: c,
                  child: Text(c.name.toUpperCase()),
                )).toList(),
                onChanged: (v) => setState(() => _categoria = v!),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<Prioridade>(
                value: _prioridade,
                decoration: const InputDecoration(labelText: 'Prioridade', border: OutlineInputBorder()),
                items: Prioridade.values.map((p) => DropdownMenuItem(
                  value: p,
                  child: Text(p.name.toUpperCase()),
                )).toList(),
                onChanged: (v) => setState(() => _prioridade = v!),
                validator: (v) => v == null ? 'Obrigatório' : null,
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: _salvar,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: const Text('REGISTRAR CHAMADO', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
