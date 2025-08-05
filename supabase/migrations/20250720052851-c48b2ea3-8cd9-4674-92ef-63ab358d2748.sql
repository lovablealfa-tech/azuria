
-- CORREÇÃO FINAL: Eliminar o último warning (1 → 0)
-- Problema: 2 índices duplicados em calculation_history.user_id

-- Remover os 2 índices simples redundantes
DROP INDEX IF EXISTS public.calculation_history_user_id_idx;
DROP INDEX IF EXISTS public.idx_calculation_history_user_id;

-- Verificar se nosso índice composto otimizado ainda existe
-- (Este é mais eficiente que os índices simples removidos)
CREATE INDEX IF NOT EXISTS idx_calculation_history_user_optimized 
ON public.calculation_history(user_id, date DESC, id) 
WHERE user_id IS NOT NULL;

-- Atualizar estatísticas após limpeza de índices
ANALYZE public.calculation_history;
