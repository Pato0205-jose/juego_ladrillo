import 'package:flame_audio/flame_audio.dart';

/// Servicio para manejar todos los sonidos del juego
class AudioService {
  static final AudioService _instance = AudioService._internal();
  factory AudioService() => _instance;
  AudioService._internal();

  bool _isInitialized = false;
  bool _isBackgroundMusicPlaying = false;

  /// Inicializa el servicio de audio
  Future<void> initialize() async {
    if (_isInitialized) return;
    
    // Precargar los sonidos
    await FlameAudio.audioCache.loadAll([
      'fondo.mp3',
      'blouqe.mp3',
      'game_over.mp3',
    ]);
    
    _isInitialized = true;
  }

  /// Reproduce la música de fondo (loop automático)
  Future<void> playBackgroundMusic() async {
    if (!_isInitialized) await initialize();
    
    // Detener música anterior si existe
    stopBackgroundMusic();
    
    try {
      await FlameAudio.bgm.play('fondo.mp3', volume: 0.5);
      _isBackgroundMusicPlaying = true;
    } catch (e) {
      print('Error al reproducir música de fondo: $e');
    }
  }

  /// Detiene la música de fondo
  void stopBackgroundMusic() {
    if (_isBackgroundMusicPlaying) {
      FlameAudio.bgm.stop();
      _isBackgroundMusicPlaying = false;
    }
  }

  /// Pausa la música de fondo
  void pauseBackgroundMusic() {
    if (_isBackgroundMusicPlaying) {
      FlameAudio.bgm.pause();
    }
  }

  /// Resume la música de fondo
  void resumeBackgroundMusic() {
    if (_isBackgroundMusicPlaying) {
      FlameAudio.bgm.resume();
    }
  }

  /// Reproduce el sonido cuando la pelota toca un ladrillo
  Future<void> playBrickHitSound() async {
    if (!_isInitialized) await initialize();
    
    try {
      await FlameAudio.play(
        'blouqe.mp3',
        volume: 0.7,
      );
    } catch (e) {
      print('Error al reproducir sonido de ladrillo: $e');
    }
  }

  /// Reproduce el sonido cuando el juego termina
  Future<void> playGameOverSound() async {
    if (!_isInitialized) await initialize();
    
    try {
      // Detener música de fondo
      stopBackgroundMusic();
      
      // Reproducir sonido de game over
      await FlameAudio.play(
        'game_over.mp3',
        volume: 0.8,
      );
    } catch (e) {
      print('Error al reproducir sonido de game over: $e');
    }
  }

  /// Verifica si el servicio está inicializado
  bool get isInitialized => _isInitialized;

  /// Limpia los recursos
  void dispose() {
    stopBackgroundMusic();
  }
}

