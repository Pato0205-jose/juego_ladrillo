import 'package:flutter/material.dart';

import 'src/config/supabase_config.dart';
import 'src/services/supabase_service.dart';
import 'src/widgets/game_app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Inicializa Supabase si está configurado
  if (SupabaseConfig.isConfigured) {
    try {
      await SupabaseService().initialize(
        url: SupabaseConfig.url,
        anonKey: SupabaseConfig.anonKey,
      );
      print('✅ Supabase inicializado correctamente');
    } catch (e) {
      print('❌ Error al inicializar Supabase: $e');
      print('⚠️  La app funcionará pero no se guardarán records');
    }
  } else {
    print('⚠️  Supabase no está configurado. Configura las credenciales en lib/src/config/supabase_config.dart');
  }

  runApp(const GameApp());
}