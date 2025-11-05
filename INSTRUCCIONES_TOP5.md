# 🎮 Sistema de TOP 5 Scores - Instrucciones

## ✅ Lo que se ha implementado

### 1. **Tabla SQL optimizada para TOP 5**
   - Archivo: `supabase/migrations/create_top_scores_table.sql`
   - Mantiene automáticamente solo los 5 mejores scores
   - Elimina automáticamente los scores más bajos cuando se inserta uno nuevo

### 2. **Lógica de verificación TOP 5**
   - Solo muestra el diálogo si el score puede entrar en el top 5
   - Verifica automáticamente antes de pedir el nombre

### 3. **Widget de TOP 5 visible**
   - Se muestra en la pantalla de bienvenida
   - Se actualiza automáticamente cada 5 segundos
   - Muestra los 5 mejores scores con nombres y posiciones

### 4. **Diálogo mejorado**
   - Solo aparece si el score entra en el top 5
   - Muestra mensaje especial cuando entras al top 5

## 📋 Pasos para configurar

### Paso 1: Ejecutar el SQL en Supabase

1. Ve a tu proyecto en Supabase: https://supabase.com/dashboard/project/qwvhwnsapbbnqwdrdzop
2. Ve a **SQL Editor**
3. Abre el archivo `supabase/migrations/create_top_scores_table.sql`
4. Copia TODO el contenido
5. Pégalo en el SQL Editor de Supabase
6. Haz clic en **RUN**

**Nota:** Este script eliminará la tabla anterior si existe y creará la nueva con el sistema de TOP 5.

### Paso 2: Verificar que todo funcione

1. Ejecuta la app:
   ```bash
   flutter run
   ```

2. Deberías ver:
   - El widget de TOP 5 en la pantalla de bienvenida (lado izquierdo)
   - Cuando juegas y obtienes un score que entra en el top 5, aparece el diálogo
   - Si tu score no entra en el top 5, NO aparece el diálogo

## 🎯 Cómo funciona

### Flujo del sistema:

1. **Juego termina** → Se verifica si el score puede entrar en el top 5
2. **Si puede entrar** → Aparece el diálogo pidiendo el nombre
3. **Si guarda el nombre** → Se guarda en Supabase
4. **Trigger automático** → Supabase mantiene solo los top 5 (elimina el peor si hay más de 5)
5. **Widget se actualiza** → El TOP 5 se refresca automáticamente

### Reglas:

- ✅ Solo se guardan scores que entran en el top 5
- ✅ Si hay menos de 5 scores, cualquier score > 0 puede entrar
- ✅ Si hay 5 scores, el nuevo debe ser MAYOR al peor del top 5
- ✅ El trigger de Supabase elimina automáticamente los scores más bajos
- ✅ El widget se actualiza cada 5 segundos cuando está visible

## 📊 Estructura de la tabla

```sql
game_records
- id: UUID (generado automáticamente)
- player_name: VARCHAR(100) - Nombre del jugador
- score: INTEGER - Puntuación
- created_at: TIMESTAMP - Fecha de creación
- updated_at: TIMESTAMP - Última actualización
```

## 🔧 Funciones SQL creadas

1. **`get_min_top_score()`**: Obtiene el score mínimo del top 5 actual
2. **`maintain_top_5()`**: Función que se ejecuta automáticamente después de cada inserción para mantener solo los top 5

## 🎨 Características visuales

- **Top 5 Widget**: Muestra los scores con medallas (🥇 🥈 🥉)
- **Diálogo especial**: Muestra trofeo cuando entras al top 5
- **Mensajes**: Notificaciones cuando guardas un record

## ⚠️ Notas importantes

- El trigger de Supabase se encarga automáticamente de mantener solo 5 records
- No necesitas hacer nada manual para eliminar scores viejos
- El sistema es completamente automático una vez configurado

## 🐛 Solución de problemas

**Problema**: El diálogo no aparece
- Verifica que Supabase esté inicializado
- Verifica que el score sea mayor al mínimo del top 5 actual

**Problema**: El TOP 5 no se actualiza
- El widget se actualiza cada 5 segundos automáticamente
- Puedes presionar el botón "Actualizar" manualmente

**Problema**: Se guardan más de 5 scores
- Verifica que el trigger `maintain_top_5_trigger` esté creado
- Ejecuta el SQL nuevamente si es necesario




