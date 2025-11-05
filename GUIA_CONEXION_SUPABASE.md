# Guía: Conectar tu App con Supabase Existente

## 📋 Información que necesitas de Supabase

Para conectar tu aplicación Brick Breaker con tu proyecto de Supabase existente, necesitas **2 datos**:

1. **URL del Proyecto** (Project URL)
2. **Clave Anónima** (anon key / public key)

## 🔍 Cómo encontrar esta información en Supabase

### Paso 1: Accede a tu Proyecto de Supabase
1. Ve a [https://supabase.com](https://supabase.com)
2. Inicia sesión en tu cuenta
3. Selecciona el proyecto que quieres usar

### Paso 2: Ve a la sección de API
1. En el menú lateral izquierdo, busca **Settings** (⚙️ Configuración)
2. Haz clic en **Settings**
3. En el submenú, selecciona **API**

### Paso 3: Copia las credenciales
En la sección **API Settings** verás:

- **Project URL**: 
  - Se ve algo como: `https://xxxxxxxxxxxxx.supabase.co`
  - Copia esta URL completa

- **anon public key** (o **Project API keys**):
  - Busca la sección que dice "Project API keys"
  - Copia la clave que dice **"anon" "public"** (NO la "service_role" key)
  - Es una cadena larga que empieza con `eyJ...`

## 📝 Ejemplo de cómo se ven:

```
Project URL: https://abcdefghijklmnop.supabase.co
anon public key: eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImFiY2RlZmdoaWprbG1ub3AiLCJyb2xlIjoiYW5vbiIsImlhdCI6MTYxNjIzOTAyMiwiZXhwIjoxOTMxODE1MDIyfQ.abcdefghijklmnopqrstuvwxyz1234567890
```

## ⚠️ Importante

- **NO compartas la "service_role" key** - es muy sensible y solo debe usarse en el backend
- **Solo usa la "anon" key** - es segura para usar en aplicaciones cliente
- La URL siempre termina en `.supabase.co`

## 🚀 Próximos pasos

Una vez que tengas estas dos credenciales, compártelas conmigo y yo:
1. Crearé un archivo de configuración seguro
2. Actualizaré el `main.dart` para inicializar Supabase
3. Te guiaré para ejecutar el SQL de la tabla en Supabase

## 🔒 Seguridad

Las credenciales que necesitas son **públicas** y seguras para usar en aplicaciones cliente. Sin embargo:
- No las subas a repositorios públicos sin precauciones
- Considera usar variables de entorno en producción
- La clave "anon" solo permite operaciones permitidas por las políticas RLS (Row Level Security)




