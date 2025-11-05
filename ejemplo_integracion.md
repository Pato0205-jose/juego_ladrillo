# Ejemplo de Integración de Supabase en Brick Breaker

Este archivo muestra cómo integrar el guardado de records en tu juego.

## 1. Inicializar Supabase en main.dart

```dart
import 'package:flutter/material.dart';
import 'src/widgets/game_app.dart';
import 'src/services/supabase_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Inicializa Supabase (reemplaza con tus credenciales)
  await SupabaseService().initialize(
    url: 'https://tu-proyecto.supabase.co',
    anonKey: 'tu-clave-anon-aqui',
  );
  
  runApp(const GameApp());
}
```

## 2. Crear un diálogo para pedir el nombre del jugador

Puedes crear un widget que muestre un diálogo cuando el juego termine:

```dart
import 'package:flutter/material.dart';
import 'src/services/game_record_helper.dart';
import 'src/brick_breaker.dart';

Future<void> showSaveRecordDialog(
  BuildContext context,
  BrickBreaker game,
) async {
  final nameController = TextEditingController();
  final helper = GameRecordHelper();

  return showDialog(
    context: context,
    barrierDismissible: false,
    builder: (context) => AlertDialog(
      title: const Text('¡Nuevo Record!'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('Tu puntuación: ${game.score.value}'),
          const SizedBox(height: 16),
          TextField(
            controller: nameController,
            decoration: const InputDecoration(
              labelText: 'Tu nombre',
              hintText: 'Ingresa tu nombre',
            ),
            autofocus: true,
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        ElevatedButton(
          onPressed: () async {
            final saved = await helper.saveRecord(
              playerName: nameController.text,
              game: game,
            );
            
            if (context.mounted) {
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    saved 
                      ? '¡Record guardado exitosamente!' 
                      : 'Error al guardar el record',
                  ),
                ),
              );
            }
          },
          child: const Text('Guardar'),
        ),
      ],
    ),
  );
}
```

## 3. Llamar al diálogo cuando el juego termine

En tu archivo `brick_breaker.dart`, cuando el estado cambie a `gameOver`, puedes llamar al diálogo:

```dart
set playState(PlayState playState) {
  _playState = playState;
  switch (playState) {
    case PlayState.welcome:
    case PlayState.gameOver:
    case PlayState.won:
      overlays.add(playState.name);
      // Aquí podrías mostrar el diálogo para guardar el record
      break;
    case PlayState.playing:
      overlays.remove(PlayState.welcome.name);
      overlays.remove(PlayState.gameOver.name);
      overlays.remove(PlayState.won.name);
      break;
  }
}
```

## 4. Mostrar un Leaderboard

Puedes crear un widget para mostrar los mejores records:

```dart
import 'package:flutter/material.dart';
import 'src/services/game_record_helper.dart';

class LeaderboardWidget extends StatefulWidget {
  const LeaderboardWidget({super.key});

  @override
  State<LeaderboardWidget> createState() => _LeaderboardWidgetState();
}

class _LeaderboardWidgetState extends State<LeaderboardWidget> {
  final _helper = GameRecordHelper();
  List<Map<String, dynamic>> _records = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadRecords();
  }

  Future<void> _loadRecords() async {
    setState(() => _loading = true);
    final records = await _helper.getTopRecords(limit: 10);
    setState(() {
      _records = records;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_records.isEmpty) {
      return const Center(child: Text('No hay records aún'));
    }

    return ListView.builder(
      itemCount: _records.length,
      itemBuilder: (context, index) {
        final record = _records[index];
        return ListTile(
          leading: CircleAvatar(
            child: Text('${index + 1}'),
          ),
          title: Text(record['player_name'] ?? 'Sin nombre'),
          trailing: Text(
            '${record['score']}',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        );
      },
    );
  }
}
```

## Notas Importantes

1. **Seguridad**: Asegúrate de no hardcodear las credenciales de Supabase. Usa variables de entorno o un archivo de configuración que no se suba al repositorio.

2. **Manejo de Errores**: El servicio maneja errores básicos, pero puedes agregar más validaciones según tus necesidades.

3. **Validación**: Asegúrate de validar el nombre del jugador antes de guardarlo (no vacío, longitud máxima, etc.).

4. **UX**: Considera agregar indicadores visuales cuando se está guardando un record (loading, éxito, error).




