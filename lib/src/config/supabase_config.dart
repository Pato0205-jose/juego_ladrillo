/// Configuración de Supabase
/// 
/// IMPORTANTE: Reemplaza los valores con tus credenciales de Supabase
/// Puedes encontrarlas en: Settings > API de tu proyecto en Supabase
class SupabaseConfig {
  // Configuración de Supabase
  static const String url = 'https://qwvhwnsapbbnqwdrdzop.supabase.co';

  static const String anonKey = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InF3dmh3bnNhcGJibnF3ZHJkem9wIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjE3MDI5MzIsImV4cCI6MjA3NzI3ODkzMn0.BGbq6BU45nOD_1I0HAnB_VilSs-cnZYvlBY0V2ZVGto';

  /// Verifica si las credenciales están configuradas
  static bool get isConfigured {
    return url != 'TU_URL_DE_SUPABASE_AQUI' && 
           anonKey != 'TU_ANON_KEY_AQUI' &&
           url.isNotEmpty &&
           anonKey.isNotEmpty;
  }
}

