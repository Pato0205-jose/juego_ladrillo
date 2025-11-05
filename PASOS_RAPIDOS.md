# 🚀 Pasos Rápidos para Conectar Supabase

## ✅ Paso 1: Ejecutar el SQL en Supabase

1. Ve a tu proyecto en Supabase
2. En el menú lateral, ve a **SQL Editor**
3. Abre el archivo `supabase/migrations/create_game_records_table.sql`
4. Copia TODO el contenido del archivo
5. Pégalo en el editor SQL de Supabase
6. Haz clic en **RUN** (o presiona Ctrl+Enter)
7. Deberías ver un mensaje de éxito ✅

## ✅ Paso 2: Obtener tus credenciales de Supabase

1. En Supabase, ve a **Settings** (⚙️) > **API**
2. Copia estos dos valores:
   - **Project URL**: `https://xxxxx.supabase.co`
   - **anon public key**: La clave que dice "anon" "public"

## ✅ Paso 3: Configurar las credenciales en el código

1. Abre el archivo `lib/src/config/supabase_config.dart`
2. Reemplaza `'TU_URL_DE_SUPABASE_AQUI'` con tu Project URL
3. Reemplaza `'TU_ANON_KEY_AQUI'` con tu anon public key

Ejemplo:
```dart
static const String url = 'https://abcdefghijklmnop.supabase.co';
static const String anonKey = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...';
```

## ✅ Paso 4: Instalar dependencias

Ejecuta en la terminal:
```bash
flutter pub get
```

## ✅ Paso 5: Probar la conexión

Ejecuta la app:
```bash
flutter run
```

Deberías ver en la consola:
```
✅ Supabase inicializado correctamente
```

Si ves un error, verifica que:
- Las credenciales estén correctas (sin espacios extra)
- El SQL se haya ejecutado correctamente en Supabase
- Tengas conexión a internet

## 🎮 ¡Listo!

Ahora tu app está conectada a Supabase. La tabla `game_records` está lista para guardar los records del juego.

---

**¿Necesitas ayuda?** Revisa `GUIA_CONEXION_SUPABASE.md` para más detalles.




