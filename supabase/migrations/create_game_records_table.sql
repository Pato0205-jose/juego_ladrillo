-- Crear tabla para guardar los records del juego Brick Breaker
CREATE TABLE IF NOT EXISTS game_records (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  player_name VARCHAR(100) NOT NULL,
  score INTEGER NOT NULL,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Crear índice para ordenar por score de forma descendente
CREATE INDEX IF NOT EXISTS idx_game_records_score_desc ON game_records(score DESC);

-- Crear índice para ordenar por fecha de creación
CREATE INDEX IF NOT EXISTS idx_game_records_created_at ON game_records(created_at DESC);

-- Habilitar Row Level Security (RLS)
ALTER TABLE game_records ENABLE ROW LEVEL SECURITY;

-- Política para permitir lectura pública (todos pueden ver los records)
CREATE POLICY "Allow public read access" ON game_records
  FOR SELECT
  USING (true);

-- Política para permitir inserción pública (todos pueden guardar records)
CREATE POLICY "Allow public insert access" ON game_records
  FOR INSERT
  WITH CHECK (true);

-- Función para actualizar automáticamente updated_at
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Trigger para actualizar updated_at automáticamente
CREATE TRIGGER update_game_records_updated_at
  BEFORE UPDATE ON game_records
  FOR EACH ROW
  EXECUTE FUNCTION update_updated_at_column();




