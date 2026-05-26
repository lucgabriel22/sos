import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../models/chamado_model.dart';
import '../models/usuario_model.dart';
import '../providers/chamado_provider.dart';
import '../providers/auth_provider.dart';
import '../utils/app_colors.dart';

class DetalhesScreen extends StatefulWidget {
  const DetalhesScreen({super.key});

  @override
  State<DetalhesScreen> createState() => _DetalhesScreenState();
}

class _DetalhesScreenState extends State<DetalhesScreen> {
  late Prioridade _selectedPrioridade;

  @override
  Widget build(BuildContext context) {
    final chamado = ModalRoute.of(context)!.settings.arguments as Chamado;
    final user = Provider.of<AuthProvider>(context).user;
    final isAgente = user?.role == UserRole.agente;
    final canEdit = chamado.status != Status.concluido && isAgente;

    _selectedPrioridade = chamado.prioridade;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalhes do Chamado'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _Badge(label: chamado.categoria.name.toUpperCase(), color: AppColors.primary),
                _StatusBadge(status: chamado.status),
              ],
            ),
            const SizedBox(height: 20),
            Text(
              chamado.titulo,
              style: GoogleFonts.poppins(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'Aberto em: ${DateFormat('dd/MM/yyyy HH:mm', 'pt_BR').format(chamado.dataAbertura)}',
              style: const TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 4),
            Text(
              'Tempo decorrido: ${chamado.tempoDesdeAbertura}',
              style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold),
            ),
            const Divider(height: 40),
            _infoRow(Icons.location_on, 'Bairro', chamado.bairro),
            _infoRow(Icons.person, 'Registrado por', chamado.responsavel),
            _infoRow(Icons.priority_high, 'Prioridade', chamado.prioridade.name.toUpperCase()),
            const SizedBox(height: 20),
            Text(
              'Descrição',
              style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(16),
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(chamado.descricao, style: const TextStyle(fontSize: 16)),
            ),
            const SizedBox(height: 40),
            if (canEdit) ...[
              Text(
                'Ações do Agente',
                style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => _updateStatus(context, chamado, Status.emAndamento),
                      style: ElevatedButton.styleFrom(backgroundColor: AppColors.statusAndamento, foregroundColor: Colors.white),
                      child: const Text('EM ANDAMENTO'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => _updateStatus(context, chamado, Status.concluido),
                      style: ElevatedButton.styleFrom(backgroundColor: AppColors.statusConcluido, foregroundColor: Colors.white),
                      child: const Text('CONCLUIR'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<Prioridade>(
                      value: _selectedPrioridade,
                      decoration: const InputDecoration(labelText: 'Prioridade', border: OutlineInputBorder()),
                      items: Prioridade.values.map((p) => DropdownMenuItem(
                        value: p,
                        child: Text(p.name.toUpperCase()),
                      )).toList(),
                      onChanged: (v) => setState(() => _selectedPrioridade = v!),
                    ),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton(
                    onPressed: () => _salvarPrioridade(context, chamado),
                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white),
                    child: const Text('SALVAR'),
                  )
                ],
              ),
            ] else if (chamado.status == Status.concluido)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: Text('Chamado Concluído - Não pode mais ser editado', 
                    style: TextStyle(color: Colors.grey, fontStyle: FontStyle.italic)),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppColors.textSecondary),
          const SizedBox(width: 12),
          Text('$label: ', style: const TextStyle(fontWeight: FontWeight.bold)),
          Text(value),
        ],
      ),
    );
  }

  void _updateStatus(BuildContext context, Chamado chamado, Status novo) async {
    await Provider.of<ChamadoProvider>(context, listen: false).updateStatus(chamado, novo);
    if (context.mounted) Navigator.pop(context);
  }

  void _salvarPrioridade(BuildContext context, Chamado chamado) async {
    await Provider.of<ChamadoProvider>(context, listen: false).updatePrioridade(chamado, _selectedPrioridade);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Prioridade atualizada'), backgroundColor: Colors.green),
      );
      Navigator.pop(context);
    }
  }
}

class _Badge extends StatelessWidget {
  final String label;
  final Color color;
  const _Badge({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(20)),
      child: Text(label, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 12)),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final Status status;
  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    Color color;
    switch (status) {
      case Status.aberto: color = AppColors.statusAberto; break;
      case Status.emAndamento: color = AppColors.statusAndamento; break;
      case Status.concluido: color = AppColors.statusConcluido; break;
    }
    return _Badge(label: status.name.toUpperCase(), color: color);
  }
}
