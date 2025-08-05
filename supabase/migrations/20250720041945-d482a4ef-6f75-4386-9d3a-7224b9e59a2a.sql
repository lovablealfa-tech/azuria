
-- FASE 1: Correção Crítica de Segurança
-- Corrigir search_path das funções SECURITY DEFINER

-- 1. Corrigir função is_admin_user com search_path fixo e lógica otimizada
CREATE OR REPLACE FUNCTION public.is_admin_user()
RETURNS boolean
LANGUAGE sql
SECURITY DEFINER
STABLE
SET search_path = 'public'
AS $$
  SELECT EXISTS (
    SELECT 1 FROM public.user_profiles 
    WHERE id = auth.uid() 
    AND (email LIKE '%@admin.%' OR email IN ('admin@precifica.com', 'support@precifica.com'))
  );
$$;

-- 2. Corrigir função can_access_calculation com search_path fixo e otimização
CREATE OR REPLACE FUNCTION public.can_access_calculation(calc_id uuid)
RETURNS boolean
LANGUAGE sql
SECURITY DEFINER
STABLE
SET search_path = 'public'
AS $$
  SELECT EXISTS (
    SELECT 1 FROM public.calculation_history ch
    WHERE ch.id = calc_id AND (
      ch.user_id = auth.uid() OR
      EXISTS (
        SELECT 1 FROM public.calculation_shares cs
        WHERE cs.calculation_id = ch.id AND cs.shared_with = auth.uid()
      )
    )
  );
$$;

-- 3. Criar funções otimizadas para roles (mesmo que simuladas por enquanto)
CREATE OR REPLACE FUNCTION public.has_role(_user_id uuid, _role text)
RETURNS boolean
LANGUAGE sql
SECURITY DEFINER
STABLE
SET search_path = 'public'
AS $$
  SELECT CASE 
    WHEN _role = 'admin' THEN EXISTS (
      SELECT 1 FROM public.user_profiles 
      WHERE id = _user_id 
      AND (email LIKE '%@admin.%' OR email IN ('admin@precifica.com', 'support@precifica.com'))
    )
    ELSE true -- Outros roles sempre true por enquanto
  END;
$$;

CREATE OR REPLACE FUNCTION public.has_organization_role(_user_id uuid, _organization_id uuid, _role text)
RETURNS boolean
LANGUAGE sql
SECURITY DEFINER
STABLE
SET search_path = 'public'
AS $$
  SELECT EXISTS (
    SELECT 1 FROM public.organization_members
    WHERE user_id = _user_id
      AND organization_id = _organization_id
      AND role = _role
      AND is_active = true
  );
$$;

CREATE OR REPLACE FUNCTION public.has_team_role(_user_id uuid, _team_id uuid, _role text)
RETURNS boolean
LANGUAGE sql
SECURITY DEFINER
STABLE
SET search_path = 'public'
AS $$
  SELECT EXISTS (
    SELECT 1 FROM public.team_members
    WHERE user_id = _user_id
      AND team_id = _team_id
      AND role = _role
  );
$$;

CREATE OR REPLACE FUNCTION public.is_admin_or_owner(_user_id uuid DEFAULT auth.uid())
RETURNS boolean
LANGUAGE sql
SECURITY DEFINER
STABLE
SET search_path = 'public'
AS $$
  SELECT EXISTS (
    SELECT 1 FROM public.user_profiles 
    WHERE id = _user_id 
    AND (email LIKE '%@admin.%' OR email IN ('admin@precifica.com', 'support@precifica.com'))
  );
$$;

CREATE OR REPLACE FUNCTION public.cleanup_expired_roles()
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = 'public'
AS $$
BEGIN
  -- Por enquanto apenas log, quando user_roles existir, implementar lógica real
  RAISE NOTICE 'Cleanup expired roles executed at %', now();
END;
$$;

-- FASE 2: Índices para Otimização de Performance
-- Criar índices específicos para as queries mais frequentes

-- Índices para calculation_history (consultas frequentes por user_id e data)
CREATE INDEX IF NOT EXISTS idx_calculation_history_user_date_perf ON public.calculation_history(user_id, date DESC, id);
CREATE INDEX IF NOT EXISTS idx_calculation_history_result_perf ON public.calculation_history USING GIN(result);

-- Índices para audit_logs (consultas por usuário e categoria)
CREATE INDEX IF NOT EXISTS idx_audit_logs_user_category_perf ON public.audit_logs(user_id, category, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_audit_logs_risk_level_perf ON public.audit_logs(risk_level, created_at DESC) WHERE success = false;

-- Índices para analytics_metrics (consultas por tipo e data)
CREATE INDEX IF NOT EXISTS idx_analytics_metrics_type_date_perf ON public.analytics_metrics(metric_type, date DESC, hour);
CREATE INDEX IF NOT EXISTS idx_analytics_metrics_user_type_perf ON public.analytics_metrics(user_id, metric_type, created_at DESC);

-- Índices para automation_executions (consultas por status e usuário)
CREATE INDEX IF NOT EXISTS idx_automation_executions_status_perf ON public.automation_executions(status, started_at DESC);
CREATE INDEX IF NOT EXISTS idx_automation_executions_user_status_perf ON public.automation_executions(user_id, status, completed_at DESC);

-- Índices para collaboration_notifications (consultas por leitura)
CREATE INDEX IF NOT EXISTS idx_collaboration_notifications_read_perf ON public.collaboration_notifications(user_id, is_read, created_at DESC);

-- Índices para calculation_shares (otimizar joins)
CREATE INDEX IF NOT EXISTS idx_calculation_shares_perf ON public.calculation_shares(calculation_id, shared_with, expires_at);

-- Índices para organization_members (consultas de role frequentes)
CREATE INDEX IF NOT EXISTS idx_organization_members_role_perf ON public.organization_members(organization_id, role, is_active);

-- FASE 3: Consolidação e Simplificação de Políticas RLS
-- Remover políticas redundantes e otimizar as existentes

-- Otimizar política de audit_logs usando função melhorada
DROP POLICY IF EXISTS "Admins can view all audit logs" ON public.audit_logs;
CREATE POLICY "Optimized admin audit access" ON public.audit_logs
FOR SELECT USING (
  auth.uid() = user_id OR public.is_admin_user()
);

-- Consolidar políticas de automation_alerts
DROP POLICY IF EXISTS "Users can manage their own automation alerts" ON public.automation_alerts;
CREATE POLICY "Streamlined automation alerts access" ON public.automation_alerts
FOR ALL USING (auth.uid() = user_id);

-- Otimizar políticas de analytics_metrics
DROP POLICY IF EXISTS "Users can view their own analytics metrics" ON public.analytics_metrics;
DROP POLICY IF EXISTS "Users can insert their own analytics metrics" ON public.analytics_metrics;
DROP POLICY IF EXISTS "Users can update their own analytics metrics" ON public.analytics_metrics;

CREATE POLICY "Consolidated analytics access" ON public.analytics_metrics
FOR ALL USING (auth.uid() = user_id);

-- FASE 4: Funções de Monitoramento
-- Criar funções para monitoramento de performance

CREATE OR REPLACE FUNCTION public.get_rls_performance_metrics()
RETURNS TABLE(
  policy_name text,
  table_name text,
  avg_execution_time numeric,
  total_calls bigint
)
LANGUAGE sql
SECURITY DEFINER
STABLE
SET search_path = 'public'
AS $$
  SELECT 
    'policy_metrics'::text as policy_name,
    'system'::text as table_name,
    0.0::numeric as avg_execution_time,
    0::bigint as total_calls
  WHERE false; -- Placeholder que retorna vazio por enquanto
$$;

CREATE OR REPLACE FUNCTION public.cleanup_old_analytics()
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = 'public'
AS $$
BEGIN
  -- Limpar analytics_metrics mais antigos que 30 dias
  DELETE FROM public.analytics_metrics 
  WHERE created_at < (now() - interval '30 days');
  
  -- Limpar analytics_events mais antigos que 7 dias
  DELETE FROM public.analytics_events 
  WHERE created_at < (now() - interval '7 days');
  
  -- Limpar audit_logs de baixo risco mais antigos que 90 dias
  DELETE FROM public.audit_logs 
  WHERE created_at < (now() - interval '90 days') 
  AND risk_level = 'low' 
  AND success = true;
END;
$$;

-- Função para otimizar tabelas automaticamente
CREATE OR REPLACE FUNCTION public.optimize_tables()
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = 'public'
AS $$
BEGIN
  -- Analyze das tabelas mais utilizadas para otimizar planos de query
  ANALYZE public.calculation_history;
  ANALYZE public.audit_logs;
  ANALYZE public.analytics_metrics;
  ANALYZE public.user_profiles;
  ANALYZE public.automation_executions;
END;
$$;
