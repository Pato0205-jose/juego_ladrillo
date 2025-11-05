# Configuración de Supabase para Brick Breaker

Este documento explica cómo configurar Supabase para guardar los records del juego.

## Pasos para Configurar Supabase

### 1. Crear un Proyecto en Supabase

1. Ve a [https://supabase.com](https://supabase.com)
2. Crea una cuenta o inicia sesión
3. Crea un nuevo proyecto
4. Anota la URL del proyecto y la clave anónima (anon key)

### 2. Ejecutar la Migración SQL

1. En el dashboard de Supabase, ve a **SQL Editor**
2. Abre el archivo `supabase/migrations/create_game_records_table.sql`
3. Copia y pega el contenido en el editor SQL
4. Ejecuta la consulta

Esto creará:
- La tabla `game_records` con los campos: `id`, `player_name`, `score`, `created_at`, `updated_at`
- Índices para optimizar las consultas
- Políticas de seguridad (RLS) para permitir lectura e inserción pública

### 3. Configurar las Variables de Entorno

Crea un archivo `.env` en la raíz del proyecto con las siguientes variables:

```env
SUPABASE_URL=tu_url_de_supabase_aqui
SUPABASE_ANON_KEY=tu_clave_anon_aqui
```

**Nota:** Para producción, considera usar variables de entorno seguras y no commitees el archivo `.env` con credenciales reales.

### 4. Inicializar Supabase en la Aplicación

En tu archivo `main.dart`, inicializa Supabase antes de ejecutar la app:

```dart
import 'package:supabase_flutter/supabase_flutter.dart';
import 'src/services/supabase_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Inicializa Supabase
  await SupabaseService().initialize(
    url: 'TU_URL_AQUI',
    anonKey: 'TU_ANON_KEY_AQUI',
  );
  
  runApp(const MyApp());
}
```

### 5. Usar el Servicio para Guardar Records

Cuando el juego termine, puedes guardar el record así:

```dart
import 'src/services/supabase_service.dart';

// Al finalizar el juego
final supabaseService = SupabaseService();

try {
  await supabaseService.saveGameRecord(
    playerName: 'Nombre del Jugador',
    score: game.score.value,
  );
  print('Record guardado exitosamente');
} catch (e) {
  print('Error al guardar record: $e');
}
```

### 6. Obtener los Top Records

Para mostrar los mejores records:

```dart
final supabaseService = SupabaseService();

try {
  final topRecords = await supabaseService.getTopRecords(limit: 10);
  // topRecords contiene los 10 mejores records
} catch (e) {
  print('Error al obtener records: $e');
}
```

## Estructura de la Tabla

La tabla `game_records` tiene la siguiente estructura:

- `id`: UUID (generado automáticamente)
- `player_name`: VARCHAR(100) - Nombre del jugador
- `score`: INTEGER - Puntuación obtenida
- `created_at`: TIMESTAMP - Fecha de creación
- `updated_at`: TIMESTAMP - Fecha de última actualización

## Seguridad

Las políticas RLS (Row Level Security) están configuradas para:
- Permitir lectura pública de todos los records
- Permitir inserción pública de nuevos records

Si necesitas más seguridad, puedes modificar las políticas en el SQL según tus necesidades.




