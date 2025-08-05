
-- Habilitar RLS na tabela calculation_history
ALTER TABLE public.calculation_history ENABLE ROW LEVEL SECURITY;

-- Política para permitir que usuários vejam apenas seus próprios cálculos
CREATE POLICY "Users can view their own calculations" 
ON public.calculation_history 
FOR SELECT 
USING (auth.uid() = user_id);

-- Política para permitir que usuários insiram seus próprios cálculos
CREATE POLICY "Users can insert their own calculations" 
ON public.calculation_history 
FOR INSERT 
WITH CHECK (auth.uid() = user_id);

-- Política para permitir que usuários atualizem seus próprios cálculos
CREATE POLICY "Users can update their own calculations" 
ON public.calculation_history 
FOR UPDATE 
USING (auth.uid() = user_id);

-- Política para permitir que usuários deletem seus próprios cálculos
CREATE POLICY "Users can delete their own calculations" 
ON public.calculation_history 
FOR DELETE 
USING (auth.uid() = user_id);

-- Criar função para atualizar o updated_at automaticamente
CREATE OR REPLACE FUNCTION update_calculation_history_updated_at()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Adicionar coluna updated_at se não existir
ALTER TABLE public.calculation_history 
ADD COLUMN IF NOT EXISTS updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW();

-- Criar trigger para atualizar updated_at automaticamente
DROP TRIGGER IF EXISTS update_calculation_history_updated_at_trigger ON public.calculation_history;
CREATE TRIGGER update_calculation_history_updated_at_trigger
  BEFORE UPDATE ON public.calculation_history
  FOR EACH ROW
  EXECUTE FUNCTION update_calculation_history_updated_at();
