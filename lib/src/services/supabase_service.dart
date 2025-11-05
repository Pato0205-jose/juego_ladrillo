import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
  static final SupabaseService _instance = SupabaseService._internal();
  factory SupabaseService() => _instance;
  SupabaseService._internal();

  late SupabaseClient _client;
  bool _initialized = false;

  /// Inicializa Supabase con las credenciales del proyecto
  Future<void> initialize({
    required String url,
    required String anonKey,
  }) async {
    if (_initialized) return;

    await Supabase.initialize(
      url: url,
      anonKey: anonKey,
    );

    _client = Supabase.instance.client;
    _initialized = true;
  }

  /// Guarda un record del juego en Supabase
  Future<Map<String, dynamic>?> saveGameRecord({
    required String playerName,
    required int score,
  }) async {
    if (!_initialized) {
      throw Exception('Supabase no ha sido inicializado. Llama a initialize() primero.');
    }

    try {
      final response = await _client
          .from('game_records')
          .insert({
            'player_name': playerName,
            'score': score,
          })
          .select()
          .single();

      return response;
    } catch (e) {
      print('Error al guardar record: $e');
      rethrow;
    }
  }

  /// Obtiene los top 5 records ordenados por score descendente
  Future<List<Map<String, dynamic>>> getTop5Records() async {
    if (!_initialized) {
      throw Exception('Supabase no ha sido inicializado. Llama a initialize() primero.');
    }

    try {
      final response = await _client
          .from('game_records')
          .select()
          .order('score', ascending: false)
          .order('created_at', ascending: true)
          .limit(5);

      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      print('Error al obtener records: $e');
      rethrow;
    }
  }

  /// Verifica si un score entraría en el top 5
  /// Retorna true si el score es suficientemente alto para estar en el top 5
  Future<bool> canEnterTop5(int score) async {
    if (!_initialized) {
      throw Exception('Supabase no ha sido inicializado. Llama a initialize() primero.');
    }

    try {
      // Obtener los top 5 actuales
      final top5 = await getTop5Records();
      
      // Si hay menos de 5 records, siempre puede entrar
      if (top5.length < 5) {
        return true;
      }
      
      // Obtener el score mínimo del top 5
      final minScore = top5.last['score'] as int;
      
      // El nuevo score debe ser mayor al mínimo para entrar
      return score > minScore;
    } catch (e) {
      print('Error al verificar si puede entrar en top 5: $e');
      // En caso de error, permitir intentar guardar
      return true;
    }
  }

  /// Obtiene el score mínimo del top 5 actual
  Future<int> getMinTop5Score() async {
    if (!_initialized) {
      throw Exception('Supabase no ha sido inicializado. Llama a initialize() primero.');
    }

    try {
      final top5 = await getTop5Records();
      if (top5.isEmpty) return 0;
      return top5.last['score'] as int;
    } catch (e) {
      print('Error al obtener score mínimo: $e');
      return 0;
    }
  }

  /// Obtiene todos los records de un jugador específico
  Future<List<Map<String, dynamic>>> getPlayerRecords(String playerName) async {
    if (!_initialized) {
      throw Exception('Supabase no ha sido inicializado. Llama a initialize() primero.');
    }

    try {
      final response = await _client
          .from('game_records')
          .select()
          .eq('player_name', playerName)
          .order('score', ascending: false);

      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      print('Error al obtener records del jugador: $e');
      rethrow;
    }
  }

  /// Verifica si Supabase está inicializado
  bool get isInitialized => _initialized;

  /// Obtiene el cliente de Supabase
  SupabaseClient get client {
    if (!_initialized) {
      throw Exception('Supabase no ha sido inicializado. Llama a initialize() primero.');
    }
    return _client;
  }
}

