import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../models/chamado_model.dart';
import '../utils/app_colors.dart';
import 'custom_card.dart';

class ChamadoCard extends StatelessWidget {
  final Chamado chamado;
  final VoidCallback onTap;

  const ChamadoCard({
    super.key,
    required this.chamado,
    required this.onTap,
  });

  Color _getPriorityColor() {
    switch (chamado.prioridade) {
      case Prioridade.baixa: return AppColors.low;
      case Prioridade.media: return AppColors.medium;
      case Prioridade.alta: return AppColors.high;
      case Prioridade.critica: return AppColors.critical;
    }
  }

  IconData _getCategoryIcon() {
    switch (chamado.categoria) {
      case Categoria.transito: return Icons.traffic;
      case Categoria.iluminacao: return Icons.lightbulb;
      case Categoria.saneamento: return Icons.water_drop;
      case Categoria.seguranca: return Icons.security;
      case Categoria.limpezaUrbana: return Icons.cleaning_services;
      case Categoria.desastreNatural: return Icons.warning;
    }
  }

  @override
  Widget build(BuildContext context) {
    bool isCritico = chamado.prioridade == Prioridade.critica;
    
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: CustomCard(
        onTap: onTap,
        padding: const EdgeInsets.all(12),
        color: isCritico ? Colors.red.shade50 : Colors.white,
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: _getPriorityColor().withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(_getCategoryIcon(), color: _getPriorityColor()),
            ).animate(onPlay: (controller) => isCritico ? controller.repeat(reverse: true) : null)
             .scale(begin: const Offset(1, 1), end: const Offset(1.1, 1.1), duration: 1000.ms),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          chamado.titulo,
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: AppColors.textPrimary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (isCritico)
                        const Icon(Icons.priority_high, color: AppColors.critical, size: 18)
                            .animate(onPlay: (c) => c.repeat())
                            .shake(hz: 4, curve: Curves.easeInOut),
                    ],
                  ),
                  Text(
                    '${chamado.bairro} • ${chamado.tempoDesdeAbertura}',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      _StatusBadge(status: chamado.status),
                      const SizedBox(width: 8),
                      _PriorityBadge(prioridade: chamado.prioridade),
                    ],
                  )
                ],
              ),
            ),
          ],
        ),
      ),
    ).animate().fadeIn().slideX(begin: 0.1, end: 0);
  }
}

class _StatusBadge extends StatelessWidget {
  final Status status;
  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    Color color;
    String label;
    switch (status) {
      case Status.aberto:
        color = AppColors.statusAberto;
        label = 'Aberto';
        break;
      case Status.emAndamento:
        color = AppColors.statusAndamento;
        label = 'Em Andamento';
        break;
      case Status.concluido:
        color = AppColors.statusConcluido;
        label = 'Concluído';
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold),
      ),
    );
  }
}

class _PriorityBadge extends StatelessWidget {
  final Prioridade prioridade;
  const _PriorityBadge({required this.prioridade});

  @override
  Widget build(BuildContext context) {
    Color color;
    String label;
    switch (prioridade) {
      case Prioridade.baixa: color = AppColors.low; label = 'Baixa'; break;
      case Prioridade.media: color = AppColors.medium; label = 'Média'; break;
      case Prioridade.alta: color = AppColors.high; label = 'Alta'; break;
      case Prioridade.critica: color = AppColors.critical; label = 'Crítica'; break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold),
      ),
    );
  }
}
