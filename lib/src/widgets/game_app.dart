import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../brick_breaker.dart';
import '../config.dart';
import '../services/game_record_helper.dart';
import '../services/supabase_service.dart';
import 'overlay_screen.dart';                                   // Add this import
import 'score_card.dart';                                       // And this one too
import 'save_record_dialog.dart';                               // Add this import
import 'view_records_dialog.dart';                              // Add this import

class GameApp extends StatefulWidget {                          // Modify this line
  const GameApp({super.key});

  @override                                                     // Add from here...
  State<GameApp> createState() => _GameAppState();
}

class _GameAppState extends State<GameApp> {
  late final BrickBreaker game;
  final GameRecordHelper _recordHelper = GameRecordHelper();
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();
  bool _hasShownDialog = false;

  @override
  void initState() {
    super.initState();
    game = BrickBreaker();
    
    // Escuchar cambios en el estado del juego
    game.playStateNotifier.addListener(_onPlayStateChanged);
  }

  @override
  void dispose() {
    game.playStateNotifier.removeListener(_onPlayStateChanged);
    super.dispose();
  }

  Future<void> _onPlayStateChanged() async {
    if (!mounted) return;
    
    final currentState = game.playStateNotifier.value;
    
    // Mostrar diálogo cuando el juego termine (gameOver o won) SOLO si entra en top 5
    if ((currentState == PlayState.gameOver || currentState == PlayState.won) &&
        !_hasShownDialog &&
        game.score.value > 0) {
      _hasShownDialog = true;
      
      // Esperar un poco para que el overlay se muestre primero
      await Future.delayed(const Duration(milliseconds: 800));
      
      if (!mounted) return;
      
      // Verificar si el score puede entrar en el top 5
      final canEnter = await _recordHelper.canEnterTop5(game.score.value);
      final minScore = await _recordHelper.getMinTop5Score();
      
      print('🔍 Score actual: ${game.score.value}');
      print('🔍 Score mínimo del top 5: $minScore');
      print('🔍 ¿Puede entrar en top 5?: $canEnter');
      print('🔍 Supabase inicializado?: ${SupabaseService().isInitialized}');
      
      if (canEnter && SupabaseService().isInitialized) {
        // Mostrar diálogo solo si puede entrar en top 5
        if (mounted && _navigatorKey.currentContext != null) {
          print('✅ Mostrando diálogo para guardar record...');
          showDialog(
            context: _navigatorKey.currentContext!,
            barrierDismissible: false,
            builder: (context) => SaveRecordDialog(
              game: game,
              onSaved: () {
                // El diálogo se cierra automáticamente
              },
            ),
          );
        } else {
          print('❌ No se puede mostrar diálogo: mounted=$mounted, context=${_navigatorKey.currentContext != null}');
        }
      } else {
        if (!canEnter) {
          print('⚠️ Score ${game.score.value} no entra en el top 5 (mínimo: $minScore)');
          // Mostrar mensaje informativo
          if (mounted && _navigatorKey.currentContext != null) {
            ScaffoldMessenger.of(_navigatorKey.currentContext!).showSnackBar(
              SnackBar(
                content: Text('Tu score: ${game.score.value}. Para entrar al TOP 5 necesitas al menos: ${minScore + 1}'),
                duration: const Duration(seconds: 3),
                backgroundColor: Colors.orange,
              ),
            );
          }
        } else if (!SupabaseService().isInitialized) {
          print('❌ Supabase no está inicializado');
        }
      }
    }
    
    // Resetear el flag cuando se inicia un nuevo juego
    if (currentState == PlayState.playing) {
      _hasShownDialog = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: _navigatorKey,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        textTheme: GoogleFonts.pressStart2pTextTheme().apply(
          bodyColor: const Color(0xff184e77),
          displayColor: const Color(0xff184e77),
        ),
      ),
      home: Scaffold(
        floatingActionButton: ValueListenableBuilder<PlayState>(
          valueListenable: game.playStateNotifier,
          builder: (context, playState, child) {
            if (playState == PlayState.welcome || playState == PlayState.gameOver || playState == PlayState.won) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 16, right: 8),
                child: FloatingActionButton.extended(
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (context) => const ViewRecordsDialog(),
                    );
                  },
                  icon: const Icon(Icons.emoji_events),
                  label: const Text('Ver Records'),
                  backgroundColor: const Color(0xff184e77),
                  foregroundColor: Colors.white,
                ),
              );
            }
            return const SizedBox.shrink();
          },
        ),
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xffa9d6e5), Color(0xfff2e8cf)],
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              child: Column(
                children: [
                  // Score en la parte superior
                  ScoreCard(score: game.score),
                  const SizedBox(height: 8),
                  // Juego ocupando todo el espacio disponible
                  Expanded(
                    child: Center(
                      child: FittedBox(
                        fit: BoxFit.contain,
                        child: SizedBox(
                          width: gameWidth,
                          height: gameHeight,
                          child: GameWidget(
                            game: game,
                            overlayBuilderMap: {
                              PlayState.welcome.name: (context, game) =>
                                  const OverlayScreen(
                                    title: 'TAP TO PLAY',
                                    subtitle: 'Use arrow keys or swipe',
                                  ),
                              PlayState.gameOver.name: (context, game) {
                                  final brickBreaker = game as BrickBreaker;
                                  return OverlayScreen(
                                    title: 'G A M E   O V E R',
                                    subtitle: 'Score: ${brickBreaker.score.value}',
                                  );
                                },
                              PlayState.won.name: (context, game) {
                                  final brickBreaker = game as BrickBreaker;
                                  return OverlayScreen(
                                    title: 'Y O U   W O N ! ! !',
                                    subtitle: 'Score: ${brickBreaker.score.value}',
                                  );
                                },
                            },
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}