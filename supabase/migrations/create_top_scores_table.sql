-- Eliminar tabla anterior si existe
DROP TABLE IF EXISTS game_records CASCADE;

-- Crear tabla para guardar los TOP 5 scores del juego Brick Breaker
CREATE TABLE game_records (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  player_name VARCHAR(100) NOT NULL,
  score INTEGER NOT NULL,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Crear índice para ordenar por score de forma descendente (muy importante para top 5)
CREATE INDEX idx_game_records_score_desc ON game_records(score DESC, created_at ASC);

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

-- Política para permitir eliminación pública (para mantener solo top 5)
CREATE POLICY "Allow public delete access" ON game_records
  FOR DELETE
  USING (true);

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

-- Función para obtener el score mínimo del top 5
CREATE OR REPLACE FUNCTION get_min_top_score()
RETURNS INTEGER AS $$
DECLARE
  min_score INTEGER;
BEGIN
  SELECT COALESCE(MIN(score), 0) INTO min_score
  FROM (
    SELECT score
    FROM game_records
    ORDER BY score DESC, created_at ASC
    LIMIT 5
  ) AS top_scores;
  
  RETURN min_score;
END;
$$ LANGUAGE plpgsql;

-- Función para mantener solo los top 5 scores
CREATE OR REPLACE FUNCTION maintain_top_5()
RETURNS TRIGGER AS $$
DECLARE
  record_count INTEGER;
BEGIN
  -- Contar cuántos records hay
  SELECT COUNT(*) INTO record_count FROM game_records;
  
  -- Si hay más de 5 records, eliminar los peores
  IF record_count > 5 THEN
    DELETE FROM game_records
    WHERE id NOT IN (
      SELECT id
      FROM game_records
      ORDER BY score DESC, created_at ASC
      LIMIT 5
    );
  END IF;
  
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Trigger para mantener automáticamente solo los top 5 después de cada inserción
CREATE TRIGGER maintain_top_5_trigger
  AFTER INSERT ON game_records
  FOR EACH ROW
  EXECUTE FUNCTION maintain_top_5();




