import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'providers/auth_provider.dart';
import 'providers/chamado_provider.dart';
import 'screens/login_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/cadastro_screen.dart';
import 'screens/detalhes_screen.dart';
import 'utils/app_colors.dart';

void main() async {
  // 1. Essencial: Garante que os recursos nativos do Flutter estejam prontos
  WidgetsFlutterBinding.ensureInitialized();

  // 2. Configuração OBRIGATÓRIA para o SQLite funcionar no Windows/Desktop
  // No Android, o sqflite funciona nativamente e NÃO deve usar FFI aqui.
  if (!kIsWeb && (Platform.isWindows || Platform.isLinux)) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    debugPrint("SQLite FFI preparado para Desktop.");
  }

  // 3. Inicializa a localização de forma segura
  try {
    await initializeDateFormatting('pt_BR', null);
  } catch (e) {
    debugPrint("Erro localization pt_BR: $e");
  }

  // 4. Inicia o App de forma direta (mais estável para o depurador e evita crash no boot)
  runApp(const CidadeAtivaApp());
}

class CidadeAtivaApp extends StatelessWidget {
  const CidadeAtivaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => ChamadoProvider()),
      ],
      child: MaterialApp(
        title: 'Cidade Ativa',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: AppColors.primary,
            primary: AppColors.primary,
            secondary: AppColors.secondary,
          ),
          textTheme: GoogleFonts.poppinsTextTheme(),
          inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Colors.grey),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
          ),
        ),
        initialRoute: '/login',
        routes: {
          '/login': (context) => const LoginScreen(),
          '/dashboard': (context) => const DashboardScreen(),
          '/cadastro': (context) => const CadastroScreen(),
          '/detalhes': (context) => const DetalhesScreen(),
        },
      ),
    );
  }
}
