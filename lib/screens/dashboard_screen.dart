import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../providers/auth_provider.dart';
import '../providers/chamado_provider.dart';
import '../utils/app_colors.dart';
import '../widgets/stat_card.dart';
import '../widgets/chamado_card.dart';
import '../models/usuario_model.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<ChamadoProvider>(context, listen: false).loadChamados();
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final chamadosProvider = Provider.of<ChamadoProvider>(context);
    final user = auth.user;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          _buildAppBar(user),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (chamadosProvider.criticos > 5) _buildCriticalAlert(),
                  const SizedBox(height: 16),
                  _buildStatsGrid(chamadosProvider),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Chamados Recentes',
                        style: GoogleFonts.poppins(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      TextButton(
                        onPressed: () {},
                        child: const Text('Ver todos'),
                      )
                    ],
                  ),
                  const SizedBox(height: 8),
                  _buildSearchBar(chamadosProvider),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
          _buildChamadosList(chamadosProvider),
          const SliverPadding(padding: EdgeInsets.only(bottom: 100)),
        ],
      ),
      floatingActionButton: user?.role == UserRole.user
          ? FloatingActionButton.extended(
              onPressed: () => Navigator.pushNamed(context, '/cadastro'),
              icon: const Icon(Icons.add),
              label: const Text('Novo Chamado'),
              backgroundColor: AppColors.primary,
            ).animate().scale(delay: 500.ms, curve: Curves.easeOutBack)
          : null,
    );
  }

  Widget _buildAppBar(Usuario? user) {
    // Lógica segura para pegar o primeiro nome
    String displayName = 'Usuário';
    if (user != null && user.nome.isNotEmpty) {
      displayName = user.nome.split(' ').first;
    }

    return SliverAppBar(
      expandedHeight: 140.0,
      floating: false,
      pinned: true,
      backgroundColor: AppColors.primary,
      elevation: 0,
      flexibleSpace: FlexibleSpaceBar(
        centerTitle: false,
        titlePadding: const EdgeInsets.only(left: 16, right: 16, bottom: 12),
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Olá, $displayName',
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    DateFormat('EEEE, d MMMM', 'pt_BR').format(DateTime.now()),
                    style: GoogleFonts.poppins(fontSize: 9, color: Colors.white70),
                  ),
                ],
              ),
            ),
            GestureDetector(
              onTap: () {
                Provider.of<AuthProvider>(context, listen: false).logout();
                Navigator.pushReplacementNamed(context, '/login');
              },
              child: const Icon(Icons.logout, color: Colors.white, size: 18),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildCriticalAlert() {
    return Container(
      padding: const EdgeInsets.all(12),
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: AppColors.critical,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Icon(Icons.warning_amber_rounded, color: Colors.white, size: 20)
              .animate(onPlay: (c) => c.repeat())
              .shake(),
          const SizedBox(width: 12),
          const Expanded(
            child: Text(
              'ALERTA CRÍTICO: Equipe em prontidão!',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11),
            ),
          ),
        ],
      ),
    ).animate().shimmer();
  }

  Widget _buildStatsGrid(ChamadoProvider provider) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      crossAxisSpacing: 10,
      mainAxisSpacing: 10,
      childAspectRatio: 1.25,
      children: [
        StatCard(
          label: 'Abertos',
          value: provider.abertos.toString(),
          icon: Icons.folder_open,
          color: AppColors.statusAberto,
        ),
        StatCard(
          label: 'Em Andamento',
          value: provider.emAndamento.toString(),
          icon: Icons.sync,
          color: AppColors.statusAndamento,
        ),
        StatCard(
          label: 'Concluídos',
          value: provider.concluidos.toString(),
          icon: Icons.check_circle_outline,
          color: AppColors.statusConcluido,
        ),
        StatCard(
          label: 'Críticos',
          value: provider.criticos.toString(),
          icon: Icons.report_problem,
          color: AppColors.critical,
        ),
      ],
    );
  }

  Widget _buildSearchBar(ChamadoProvider provider) {
    return TextField(
      onChanged: (v) => provider.setSearchQuery(v),
      decoration: InputDecoration(
        hintText: 'Buscar chamados...',
        prefixIcon: const Icon(Icons.search, size: 20),
        contentPadding: const EdgeInsets.symmetric(vertical: 12),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  Widget _buildChamadosList(ChamadoProvider provider) {
    if (provider.isLoading) {
      return const SliverFillRemaining(child: Center(child: CircularProgressIndicator()));
    }
    
    if (provider.chamados.isEmpty) {
      return SliverFillRemaining(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.inbox, size: 48, color: Colors.grey),
              const SizedBox(height: 16),
              Text('Nenhum chamado encontrado', style: GoogleFonts.poppins(color: Colors.grey, fontSize: 13)),
            ],
          ),
        ),
      );
    }

    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            final chamado = provider.chamados[index];
            return ChamadoCard(
              chamado: chamado,
              onTap: () => Navigator.pushNamed(context, '/detalhes', arguments: chamado),
            );
          },
          childCount: provider.chamados.length,
        ),
      ),
    );
  }
}
