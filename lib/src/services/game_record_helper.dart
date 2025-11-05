import '../brick_breaker.dart';
import 'supabase_service.dart';

/// Helper para manejar el guardado de records del juego
class GameRecordHelper {
  final SupabaseService _supabaseService = SupabaseService();

  /// Guarda el record cuando el juego termina
  /// 
  /// [playerName] es el nombre del jugador
  /// [game] es la instancia del juego que contiene el score
  Future<bool> saveRecord({
    required String playerName,
    required BrickBreaker game,
  }) async {
    if (!_supabaseService.isInitialized) {
      print('Supabase no está inicializado. No se puede guardar el record.');
      return false;
    }

    if (playerName.trim().isEmpty) {
      print('El nombre del jugador no puede estar vacío.');
      return false;
    }

    try {
      await _supabaseService.saveGameRecord(
        playerName: playerName.trim(),
        score: game.score.value,
      );
      return true;
    } catch (e) {
      print('Error al guardar el record: $e');
      return false;
    }
  }

  /// Verifica si un score puede entrar en el top 5
  Future<bool> canEnterTop5(int score) async {
    if (!_supabaseService.isInitialized) {
      return false;
    }

    try {
      return await _supabaseService.canEnterTop5(score);
    } catch (e) {
      print('Error al verificar top 5: $e');
      return false;
    }
  }

  /// Obtiene los top 5 records para mostrar en un leaderboard
  Future<List<Map<String, dynamic>>> getTop5Records() async {
    if (!_supabaseService.isInitialized) {
      print('Supabase no está inicializado.');
      return [];
    }

    try {
      return await _supabaseService.getTop5Records();
    } catch (e) {
      print('Error al obtener los top records: $e');
      return [];
    }
  }

  /// Obtiene el score mínimo del top 5
  Future<int> getMinTop5Score() async {
    if (!_supabaseService.isInitialized) {
      return 0;
    }

    try {
      return await _supabaseService.getMinTop5Score();
    } catch (e) {
      print('Error al obtener score mínimo: $e');
      return 0;
    }
  }
}

