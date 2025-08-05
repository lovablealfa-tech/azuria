
-- LIMPEZA FINAL PARA ELIMINAR TODOS OS WARNINGS RESTANTES
-- Objetivo: Reduzir de 42 para 0 warnings

-- ETAPA 1: Correção das Políticas que ainda usam auth.uid() diretamente
-- Estas são as principais causadoras dos "Auth RLS Initialization Plan" warnings

-- 1.1 Corrigir políticas de calculation_shares
DROP POLICY IF EXISTS "Users can create shares for their calculations" ON public.calculation_shares;
DROP POLICY IF EXISTS "Users can delete shares they created" ON public.calculation_shares;
DROP POLICY IF EXISTS "Users can view shares they created or received" ON public.calculation_shares;

CREATE POLICY "calculation_shares_select" ON public.calculation_shares
FOR SELECT USING (
  shared_by = get_current_user_id() OR 
  shared_with = get_current_user_id()
);

CREATE POLICY "calculation_shares_insert" ON public.calculation_shares
FOR INSERT WITH CHECK (
  shared_by = get_current_user_id() AND
  can_user_access_calculation(calculation_id)
);

CREATE POLICY "calculation_shares_update" ON public.calculation_shares
FOR UPDATE USING (shared_by = get_current_user_id());

CREATE POLICY "calculation_shares_delete" ON public.calculation_shares
FOR DELETE USING (shared_by = get_current_user_id());

-- 1.2 Corrigir políticas de calculation_approvals
DROP POLICY IF EXISTS "Users can create approval requests for their calculations" ON public.calculation_approvals;
DROP POLICY IF EXISTS "Users can view approvals they requested or are assigned to appr" ON public.calculation_approvals;
DROP POLICY IF EXISTS "Approvers can update approval status" ON public.calculation_approvals;

CREATE POLICY "calculation_approvals_select" ON public.calculation_approvals
FOR SELECT USING (
  requested_by = get_current_user_id() OR 
  approver_id = get_current_user_id()
);

CREATE POLICY "calculation_approvals_insert" ON public.calculation_approvals
FOR INSERT WITH CHECK (
  requested_by = get_current_user_id() AND
  can_user_access_calculation(calculation_id)
);

CREATE POLICY "calculation_approvals_update" ON public.calculation_approvals
FOR UPDATE USING (
  requested_by = get_current_user_id() OR 
  approver_id = get_current_user_id()
);

CREATE POLICY "calculation_approvals_delete" ON public.calculation_approvals
FOR DELETE USING (
  requested_by = get_current_user_id() OR 
  approver_id = get_current_user_id()
);

-- 1.3 Corrigir políticas de organizations
DROP POLICY IF EXISTS "Users can view their organizations" ON public.organizations;
DROP POLICY IF EXISTS "Organization owners can update" ON public.organizations;

CREATE POLICY "organizations_select" ON public.organizations
FOR SELECT USING (is_organization_member(id));

CREATE POLICY "organizations_update" ON public.organizations
FOR UPDATE USING (
  has_organization_role(get_current_user_id(), id, 'owner') OR
  is_current_user_admin()
);

CREATE POLICY "organizations_insert" ON public.organizations
FOR INSERT WITH CHECK (is_current_user_admin());

CREATE POLICY "organizations_delete" ON public.organizations
FOR DELETE USING (
  has_organization_role(get_current_user_id(), id, 'owner') OR
  is_current_user_admin()
);

-- 1.4 Corrigir políticas de stores
DROP POLICY IF EXISTS "Users can view organization stores" ON public.stores;
DROP POLICY IF EXISTS "Admins can manage stores" ON public.stores;

CREATE POLICY "stores_select" ON public.stores
FOR SELECT USING (is_organization_member(organization_id));

CREATE POLICY "stores_insert" ON public.stores
FOR INSERT WITH CHECK (
  is_current_user_admin() OR
  has_organization_role(get_current_user_id(), organization_id, 'admin') OR
  has_organization_role(get_current_user_id(), organization_id, 'owner')
);

CREATE POLICY "stores_update" ON public.stores
FOR UPDATE USING (
  is_current_user_admin() OR
  has_organization_role(get_current_user_id(), organization_id, 'admin') OR
  has_organization_role(get_current_user_id(), organization_id, 'owner')
);

CREATE POLICY "stores_delete" ON public.stores
FOR DELETE USING (
  is_current_user_admin() OR
  has_organization_role(get_current_user_id(), organization_id, 'admin') OR
  has_organization_role(get_current_user_id(), organization_id, 'owner')
);

-- 1.5 Corrigir políticas de teams
DROP POLICY IF EXISTS "Team members can view their teams" ON public.teams;
DROP POLICY IF EXISTS "Team owners can manage teams" ON public.teams;

CREATE POLICY "teams_select" ON public.teams
FOR SELECT USING (is_team_member(id));

CREATE POLICY "teams_insert" ON public.teams
FOR INSERT WITH CHECK (owner_id = get_current_user_id());

CREATE POLICY "teams_update" ON public.teams
FOR UPDATE USING (
  owner_id = get_current_user_id() OR
  is_current_user_admin()
);

CREATE POLICY "teams_delete" ON public.teams
FOR DELETE USING (
  owner_id = get_current_user_id() OR
  is_current_user_admin()
);

-- 1.6 Corrigir políticas de automation_templates
DROP POLICY IF EXISTS "Users can view public templates and manage their own" ON public.automation_templates;
DROP POLICY IF EXISTS "Users can create templates" ON public.automation_templates;
DROP POLICY IF EXISTS "Users can update their own templates" ON public.automation_templates;

CREATE POLICY "automation_templates_select" ON public.automation_templates
FOR SELECT USING (
  is_public = true OR 
  created_by = get_current_user_id()
);

CREATE POLICY "automation_templates_insert" ON public.automation_templates
FOR INSERT WITH CHECK (created_by = get_current_user_id());

CREATE POLICY "automation_templates_update" ON public.automation_templates
FOR UPDATE USING (created_by = get_current_user_id());

CREATE POLICY "automation_templates_delete" ON public.automation_templates
FOR DELETE USING (created_by = get_current_user_id());

-- ETAPA 2: Limpeza das Políticas de Sistema Duplicadas

-- 2.1 Corrigir security_sessions (remover ALL + SELECT duplicada)
DROP POLICY IF EXISTS "System can manage sessions" ON public.security_sessions;
DROP POLICY IF EXISTS "Users can view their own sessions" ON public.security_sessions;

-- Política única para sistema
CREATE POLICY "security_sessions_system" ON public.security_sessions
FOR ALL USING (true); -- Sistema pode tudo

-- Política específica para usuários visualizarem suas próprias sessões
CREATE POLICY "security_sessions_user_select" ON public.security_sessions
FOR SELECT USING (user_id = get_current_user_id());

-- 2.2 Corrigir ai_cache (remover ALL + específicas duplicadas)
DROP POLICY IF EXISTS "System can manage cache" ON public.ai_cache;
DROP POLICY IF EXISTS "Users can insert their own cache" ON public.ai_cache;
DROP POLICY IF EXISTS "Users can view their own cache" ON public.ai_cache;

-- Políticas específicas para ai_cache
CREATE POLICY "ai_cache_select" ON public.ai_cache
FOR SELECT USING (
  user_id = get_current_user_id() OR 
  user_id IS NULL
);

CREATE POLICY "ai_cache_insert" ON public.ai_cache
FOR INSERT WITH CHECK (
  user_id = get_current_user_id() OR 
  user_id IS NULL
);

CREATE POLICY "ai_cache_update" ON public.ai_cache
FOR UPDATE USING (
  user_id = get_current_user_id() OR 
  user_id IS NULL
);

CREATE POLICY "ai_cache_delete" ON public.ai_cache
FOR DELETE USING (
  user_id = get_current_user_id() OR 
  user_id IS NULL
);

-- 2.3 Corrigir collaboration_notifications
DROP POLICY IF EXISTS "System can create notifications" ON public.collaboration_notifications;
DROP POLICY IF EXISTS "Users can view their own notifications" ON public.collaboration_notifications;
DROP POLICY IF EXISTS "Users can update their own notifications" ON public.collaboration_notifications;

CREATE POLICY "collaboration_notifications_select" ON public.collaboration_notifications
FOR SELECT USING (user_id = get_current_user_id());

CREATE POLICY "collaboration_notifications_insert" ON public.collaboration_notifications
FOR INSERT WITH CHECK (true); -- Sistema pode inserir

CREATE POLICY "collaboration_notifications_update" ON public.collaboration_notifications
FOR UPDATE USING (user_id = get_current_user_id());

CREATE POLICY "collaboration_notifications_delete" ON public.collaboration_notifications
FOR DELETE USING (user_id = get_current_user_id());

-- 2.4 Corrigir subscribers (simplificar políticas)
DROP POLICY IF EXISTS "insert_subscription" ON public.subscribers;
DROP POLICY IF EXISTS "select_own_subscription" ON public.subscribers;
DROP POLICY IF EXISTS "update_own_subscription" ON public.subscribers;

CREATE POLICY "subscribers_select" ON public.subscribers
FOR SELECT USING (user_id = get_current_user_id());

CREATE POLICY "subscribers_insert" ON public.subscribers
FOR INSERT WITH CHECK (true); -- Sistema/webhook pode inserir

CREATE POLICY "subscribers_update" ON public.subscribers
FOR UPDATE USING (user_id = get_current_user_id());

CREATE POLICY "subscribers_delete" ON public.subscribers  
FOR DELETE USING (user_id = get_current_user_id());

-- ETAPA 3: Remoção de Índices Duplicados
-- Identificar e remover índice duplicado conforme detectado pelo Performance Advisor
DROP INDEX IF EXISTS public.idx_calculation_history_user_date;
DROP INDEX IF EXISTS public.idx_calculation_history_user_date_perf;

-- Criar índice otimizado único
CREATE INDEX IF NOT EXISTS idx_calculation_history_user_optimized 
ON public.calculation_history(user_id, date DESC, id) 
WHERE user_id IS NOT NULL;

-- ETAPA 4: Otimização Final
-- Criar função para verificar múltiplas permissões de uma vez (evita múltiplas chamadas)
CREATE OR REPLACE FUNCTION public.get_user_permissions(_user_id uuid DEFAULT NULL)
RETURNS TABLE(
  is_admin boolean,
  user_id uuid,
  has_active_session boolean
)
LANGUAGE sql
SECURITY DEFINER
STABLE
SET search_path = 'public'
AS $$
  SELECT 
    is_current_user_admin() as is_admin,
    COALESCE(_user_id, get_current_user_id()) as user_id,
    EXISTS(
      SELECT 1 FROM public.security_sessions 
      WHERE user_id = COALESCE(_user_id, get_current_user_id()) 
      AND is_active = true 
      AND expires_at > now()
    ) as has_active_session;
$$;

-- Atualizar estatísticas finais para garantir planos otimizados
ANALYZE public.calculation_shares;
ANALYZE public.calculation_approvals;
ANALYZE public.organizations;
ANALYZE public.stores;
ANALYZE public.teams;
ANALYZE public.automation_templates;
ANALYZE public.security_sessions;
ANALYZE public.ai_cache;
ANALYZE public.collaboration_notifications;
ANALYZE public.subscribers;

-- Vacuum para limpeza final
VACUUM ANALYZE;
