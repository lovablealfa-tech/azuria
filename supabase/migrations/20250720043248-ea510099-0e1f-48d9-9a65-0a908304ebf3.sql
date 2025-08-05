
-- FASE FINAL: Resolução dos 94 Warnings Restantes
-- Etapa 1: Correção de Foreign Key Indexes

-- Índices para foreign keys não indexadas em automation_alerts
CREATE INDEX IF NOT EXISTS idx_automation_alerts_rule_id ON public.automation_alerts(rule_id);
CREATE INDEX IF NOT EXISTS idx_automation_alerts_user_id ON public.automation_alerts(user_id);

-- Índices para foreign keys em calculation_shares
CREATE INDEX IF NOT EXISTS idx_calculation_shares_calculation_id ON public.calculation_shares(calculation_id);
CREATE INDEX IF NOT EXISTS idx_calculation_shares_shared_by ON public.calculation_shares(shared_by);
CREATE INDEX IF NOT EXISTS idx_calculation_shares_shared_with ON public.calculation_shares(shared_with);

-- Índices para foreign keys em calculation_comments
CREATE INDEX IF NOT EXISTS idx_calculation_comments_calculation_id ON public.calculation_comments(calculation_id);
CREATE INDEX IF NOT EXISTS idx_calculation_comments_user_id ON public.calculation_comments(user_id);
CREATE INDEX IF NOT EXISTS idx_calculation_comments_parent_id ON public.calculation_comments(parent_id);

-- Índices para foreign keys em calculation_approvals
CREATE INDEX IF NOT EXISTS idx_calculation_approvals_calculation_id ON public.calculation_approvals(calculation_id);
CREATE INDEX IF NOT EXISTS idx_calculation_approvals_requested_by ON public.calculation_approvals(requested_by);
CREATE INDEX IF NOT EXISTS idx_calculation_approvals_approver_id ON public.calculation_approvals(approver_id);

-- Índices para foreign keys em template_purchases
CREATE INDEX IF NOT EXISTS idx_template_purchases_user_id ON public.template_purchases(user_id);
CREATE INDEX IF NOT EXISTS idx_template_purchases_template_id ON public.template_purchases(template_id);

-- Índices para foreign keys em template_reviews
CREATE INDEX IF NOT EXISTS idx_template_reviews_user_id ON public.template_reviews(user_id);
CREATE INDEX IF NOT EXISTS idx_template_reviews_template_id ON public.template_reviews(template_id);

-- Índices para foreign keys em template_favorites
CREATE INDEX IF NOT EXISTS idx_template_favorites_user_id ON public.template_favorites(user_id);
CREATE INDEX IF NOT EXISTS idx_template_favorites_template_id ON public.template_favorites(template_id);

-- Índices para foreign keys em workflow_approvals
CREATE INDEX IF NOT EXISTS idx_workflow_approvals_workflow_id ON public.workflow_approvals(workflow_id);
CREATE INDEX IF NOT EXISTS idx_workflow_approvals_requested_by ON public.workflow_approvals(requested_by);
CREATE INDEX IF NOT EXISTS idx_workflow_approvals_approver_id ON public.workflow_approvals(approver_id);

-- Índices para foreign keys em business_kpis
CREATE INDEX IF NOT EXISTS idx_business_kpis_user_id ON public.business_kpis(user_id);

-- Etapa 2: Otimização Avançada de Políticas RLS
-- Criar funções SECURITY DEFINER para eliminar current_setting() warnings

CREATE OR REPLACE FUNCTION public.get_current_user_id()
RETURNS uuid
LANGUAGE sql
SECURITY DEFINER
STABLE
SET search_path = 'public'
AS $$
  SELECT auth.uid();
$$;

CREATE OR REPLACE FUNCTION public.user_can_access_organization(_org_id uuid)
RETURNS boolean
LANGUAGE sql
SECURITY DEFINER
STABLE
SET search_path = 'public'
AS $$
  SELECT EXISTS (
    SELECT 1 FROM public.organization_members
    WHERE organization_id = _org_id
      AND user_id = auth.uid()
      AND is_active = true
  );
$$;

CREATE OR REPLACE FUNCTION public.user_can_access_team(_team_id uuid)
RETURNS boolean
LANGUAGE sql
SECURITY DEFINER
STABLE
SET search_path = 'public'
AS $$
  SELECT EXISTS (
    SELECT 1 FROM public.team_members
    WHERE team_id = _team_id
      AND user_id = auth.uid()
  );
$$;

-- Etapa 3: Otimização de Políticas Específicas
-- Otimizar política calculation_approvals conforme sugestão do Supabase

DROP POLICY IF EXISTS "Users can create approval requests for their calculations" ON public.calculation_approvals;
CREATE POLICY "Optimized approval creation policy" ON public.calculation_approvals
FOR INSERT WITH CHECK (
  auth.uid() = requested_by AND
  public.can_access_calculation(calculation_id)
);

DROP POLICY IF EXISTS "Users can view approvals they requested or are assigned to appr" ON public.calculation_approvals;
CREATE POLICY "Optimized approval view policy" ON public.calculation_approvals
FOR SELECT USING (
  auth.uid() = requested_by OR auth.uid() = approver_id
);

-- Otimizar políticas de organization_members
DROP POLICY IF EXISTS "Users can view their organization members" ON public.organization_members;
CREATE POLICY "Optimized org members view" ON public.organization_members
FOR SELECT USING (
  public.user_can_access_organization(organization_id)
);

DROP POLICY IF EXISTS "Admins can manage organization members" ON public.organization_members;
CREATE POLICY "Optimized org members management" ON public.organization_members
FOR ALL USING (
  public.is_admin_or_owner() OR
  public.has_organization_role(auth.uid(), organization_id, 'admin') OR
  public.has_organization_role(auth.uid(), organization_id, 'owner')
);

-- Otimizar políticas de team_members
DROP POLICY IF EXISTS "Users can view their team members" ON public.team_members;
CREATE POLICY "Optimized team members view" ON public.team_members
FOR SELECT USING (
  public.user_can_access_team(team_id)
);

DROP POLICY IF EXISTS "Team admins can manage members" ON public.team_members;
CREATE POLICY "Optimized team members management" ON public.team_members
FOR ALL USING (
  public.is_admin_or_owner() OR
  public.has_team_role(auth.uid(), team_id, 'admin') OR
  public.has_team_role(auth.uid(), team_id, 'owner')
);

-- Etapa 4: Remoção de Índices Unused e Otimização
-- Remover índices detectados como não utilizados e criar versões otimizadas

DROP INDEX IF EXISTS public.idx_calculation_history_user_date;
CREATE INDEX IF NOT EXISTS idx_calculation_history_optimized ON public.calculation_history(user_id, date DESC, id) WHERE user_id IS NOT NULL;

-- Índices compostos para consultas frequentes
CREATE INDEX IF NOT EXISTS idx_automation_alerts_user_status_date ON public.automation_alerts(user_id, alert_type, created_at DESC) WHERE is_resolved = false;
CREATE INDEX IF NOT EXISTS idx_calculation_shares_active ON public.calculation_shares(shared_with, expires_at) WHERE expires_at IS NULL OR expires_at > now();
CREATE INDEX IF NOT EXISTS idx_template_reviews_rating ON public.template_reviews(template_id, rating DESC, created_at DESC);

-- Índices para melhorar performance de políticas RLS
CREATE INDEX IF NOT EXISTS idx_organization_members_active_role ON public.organization_members(user_id, organization_id, role) WHERE is_active = true;
CREATE INDEX IF NOT EXISTS idx_team_members_role ON public.team_members(user_id, team_id, role);

-- Função para monitoramento contínuo de performance
CREATE OR REPLACE FUNCTION public.get_table_stats()
RETURNS TABLE(
  table_name text,
  row_count bigint,
  table_size text,
  index_usage_ratio numeric
)
LANGUAGE sql
SECURITY DEFINER
STABLE
SET search_path = 'public'
AS $$
  SELECT 
    schemaname||'.'||tablename as table_name,
    n_tup_ins + n_tup_upd + n_tup_del as row_count,
    pg_size_pretty(pg_total_relation_size(schemaname||'.'||tablename)) as table_size,
    CASE 
      WHEN seq_scan + idx_scan = 0 THEN 0
      ELSE round((idx_scan::numeric / (seq_scan + idx_scan)) * 100, 2)
    END as index_usage_ratio
  FROM pg_stat_user_tables 
  WHERE schemaname = 'public'
  ORDER BY n_tup_ins + n_tup_upd + n_tup_del DESC;
$$;

-- Função para limpeza automática otimizada
CREATE OR REPLACE FUNCTION public.maintenance_cleanup()
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = 'public'
AS $$
BEGIN
  -- Limpar dados expirados
  DELETE FROM public.calculation_shares WHERE expires_at < now();
  DELETE FROM public.workflow_approvals WHERE expires_at < now() AND status = 'pending';
  DELETE FROM public.ai_cache WHERE expires_at < now();
  
  -- Limpar sessões inativas
  UPDATE public.security_sessions 
  SET is_active = false 
  WHERE expires_at < now() AND is_active = true;
  
  -- Limpar notificações antigas lidas
  DELETE FROM public.collaboration_notifications 
  WHERE is_read = true AND created_at < (now() - interval '30 days');
  
  -- Otimizar estatísticas das tabelas
  ANALYZE public.calculation_history;
  ANALYZE public.audit_logs;
  ANALYZE public.analytics_metrics;
  ANALYZE public.automation_alerts;
  ANALYZE public.organization_members;
  ANALYZE public.team_members;
END;
$$;
