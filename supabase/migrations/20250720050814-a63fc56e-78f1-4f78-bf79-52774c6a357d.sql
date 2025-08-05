
-- LIMPEZA COMPLETA DE POLÍTICAS RLS DUPLICADAS
-- Objetivo: Eliminar todos os warnings de "Multiple Permissive Policies"

-- 1. LIMPEZA COMPLETA DA TABELA organization_members
-- Remover TODAS as políticas existentes
DROP POLICY IF EXISTS "Members can view organization members" ON public.organization_members;
DROP POLICY IF EXISTS "Optimized organization members - MANAGE" ON public.organization_members;
DROP POLICY IF EXISTS "Optimized organization members - SELECT" ON public.organization_members;
DROP POLICY IF EXISTS "Owners and admins can manage members" ON public.organization_members;

-- Criar apenas políticas essenciais e não conflitantes
CREATE POLICY "organization_members_select" ON public.organization_members
FOR SELECT USING (is_organization_member(organization_id));

CREATE POLICY "organization_members_insert" ON public.organization_members
FOR INSERT WITH CHECK (
  is_current_user_admin() OR 
  has_organization_role(get_current_user_id(), organization_id, 'admin') OR 
  has_organization_role(get_current_user_id(), organization_id, 'owner')
);

CREATE POLICY "organization_members_update" ON public.organization_members
FOR UPDATE USING (
  is_current_user_admin() OR 
  has_organization_role(get_current_user_id(), organization_id, 'admin') OR 
  has_organization_role(get_current_user_id(), organization_id, 'owner')
);

CREATE POLICY "organization_members_delete" ON public.organization_members
FOR DELETE USING (
  is_current_user_admin() OR 
  has_organization_role(get_current_user_id(), organization_id, 'admin') OR 
  has_organization_role(get_current_user_id(), organization_id, 'owner')
);

-- 2. LIMPEZA COMPLETA DA TABELA team_members
-- Remover TODAS as políticas existentes
DROP POLICY IF EXISTS "Team members can view team members" ON public.team_members;
DROP POLICY IF EXISTS "Team owners and admins can manage members" ON public.team_members;
DROP POLICY IF EXISTS "Optimized team members - MANAGE" ON public.team_members;
DROP POLICY IF EXISTS "Optimized team members - SELECT" ON public.team_members;

-- Criar apenas políticas essenciais e não conflitantes
CREATE POLICY "team_members_select" ON public.team_members
FOR SELECT USING (is_team_member(team_id));

CREATE POLICY "team_members_insert" ON public.team_members
FOR INSERT WITH CHECK (
  is_current_user_admin() OR 
  has_team_role(get_current_user_id(), team_id, 'admin') OR 
  has_team_role(get_current_user_id(), team_id, 'owner')
);

CREATE POLICY "team_members_update" ON public.team_members
FOR UPDATE USING (
  is_current_user_admin() OR 
  has_team_role(get_current_user_id(), team_id, 'admin') OR 
  has_team_role(get_current_user_id(), team_id, 'owner')
);

CREATE POLICY "team_members_delete" ON public.team_members
FOR DELETE USING (
  is_current_user_admin() OR 
  has_team_role(get_current_user_id(), team_id, 'admin') OR 
  has_team_role(get_current_user_id(), team_id, 'owner')
);

-- 3. LIMPEZA DA TABELA template_reviews
-- Remover políticas ALL conflitantes
DROP POLICY IF EXISTS "Users can manage their own reviews" ON public.template_reviews;
DROP POLICY IF EXISTS "Reviews são públicas" ON public.template_reviews;

-- Criar políticas específicas não conflitantes
CREATE POLICY "template_reviews_select" ON public.template_reviews
FOR SELECT USING (true); -- Reviews são públicas

CREATE POLICY "template_reviews_insert" ON public.template_reviews
FOR INSERT WITH CHECK (user_id = get_current_user_id());

CREATE POLICY "template_reviews_update" ON public.template_reviews
FOR UPDATE USING (user_id = get_current_user_id());

CREATE POLICY "template_reviews_delete" ON public.template_reviews
FOR DELETE USING (user_id = get_current_user_id());

-- 4. LIMPEZA DA TABELA template_favorites
-- Remover política ALL
DROP POLICY IF EXISTS "Users can manage their own favorites" ON public.template_favorites;

-- Criar políticas específicas
CREATE POLICY "template_favorites_select" ON public.template_favorites
FOR SELECT USING (user_id = get_current_user_id());

CREATE POLICY "template_favorites_insert" ON public.template_favorites
FOR INSERT WITH CHECK (user_id = get_current_user_id());

CREATE POLICY "template_favorites_update" ON public.template_favorites
FOR UPDATE USING (user_id = get_current_user_id());

CREATE POLICY "template_favorites_delete" ON public.template_favorites
FOR DELETE USING (user_id = get_current_user_id());

-- 5. LIMPEZA DA TABELA template_purchases
-- Remover política ALL
DROP POLICY IF EXISTS "Users can manage their own purchases" ON public.template_purchases;

-- Criar políticas específicas
CREATE POLICY "template_purchases_select" ON public.template_purchases
FOR SELECT USING (user_id = get_current_user_id());

CREATE POLICY "template_purchases_insert" ON public.template_purchases
FOR INSERT WITH CHECK (user_id = get_current_user_id());

CREATE POLICY "template_purchases_update" ON public.template_purchases
FOR UPDATE USING (user_id = get_current_user_id());

CREATE POLICY "template_purchases_delete" ON public.template_purchases
FOR DELETE USING (user_id = get_current_user_id());

-- 6. LIMPEZA DA TABELA calculation_templates
-- Remover políticas conflitantes
DROP POLICY IF EXISTS "Users can manage their own templates" ON public.calculation_templates;
DROP POLICY IF EXISTS "Templates públicos são visíveis para todos" ON public.calculation_templates;

-- Criar políticas específicas não conflitantes
CREATE POLICY "calculation_templates_select" ON public.calculation_templates
FOR SELECT USING (
  (is_public = true AND status = 'published'::template_status) OR 
  created_by = get_current_user_id()
);

CREATE POLICY "calculation_templates_insert" ON public.calculation_templates
FOR INSERT WITH CHECK (created_by = get_current_user_id());

CREATE POLICY "calculation_templates_update" ON public.calculation_templates
FOR UPDATE USING (created_by = get_current_user_id());

CREATE POLICY "calculation_templates_delete" ON public.calculation_templates
FOR DELETE USING (created_by = get_current_user_id());

-- 7. LIMPEZA DA TABELA workflow_approvals
-- Remover política ALL
DROP POLICY IF EXISTS "Users can manage workflow approvals they're involved in" ON public.workflow_approvals;

-- Criar políticas específicas
CREATE POLICY "workflow_approvals_select" ON public.workflow_approvals
FOR SELECT USING (
  requested_by = get_current_user_id() OR 
  approver_id = get_current_user_id()
);

CREATE POLICY "workflow_approvals_insert" ON public.workflow_approvals
FOR INSERT WITH CHECK (requested_by = get_current_user_id());

CREATE POLICY "workflow_approvals_update" ON public.workflow_approvals
FOR UPDATE USING (
  requested_by = get_current_user_id() OR 
  approver_id = get_current_user_id()
);

CREATE POLICY "workflow_approvals_delete" ON public.workflow_approvals
FOR DELETE USING (
  requested_by = get_current_user_id() OR 
  approver_id = get_current_user_id()
);

-- 8. LIMPEZA DE OUTRAS TABELAS COM POLÍTICAS ALL POTENCIALMENTE CONFLITANTES

-- automation_rules
DROP POLICY IF EXISTS "Users can manage their own automation rules" ON public.automation_rules;
CREATE POLICY "automation_rules_select" ON public.automation_rules
FOR SELECT USING (user_id = get_current_user_id());
CREATE POLICY "automation_rules_insert" ON public.automation_rules
FOR INSERT WITH CHECK (user_id = get_current_user_id());
CREATE POLICY "automation_rules_update" ON public.automation_rules
FOR UPDATE USING (user_id = get_current_user_id());
CREATE POLICY "automation_rules_delete" ON public.automation_rules
FOR DELETE USING (user_id = get_current_user_id());

-- automation_executions
DROP POLICY IF EXISTS "Users can view their own automation executions" ON public.automation_executions;
CREATE POLICY "automation_executions_select" ON public.automation_executions
FOR SELECT USING (user_id = get_current_user_id());
CREATE POLICY "automation_executions_insert" ON public.automation_executions
FOR INSERT WITH CHECK (user_id = get_current_user_id());
CREATE POLICY "automation_executions_update" ON public.automation_executions
FOR UPDATE USING (user_id = get_current_user_id());
CREATE POLICY "automation_executions_delete" ON public.automation_executions
FOR DELETE USING (user_id = get_current_user_id());

-- automation_workflows
DROP POLICY IF EXISTS "Users can manage their own automation workflows" ON public.automation_workflows;
CREATE POLICY "automation_workflows_select" ON public.automation_workflows
FOR SELECT USING (user_id = get_current_user_id());
CREATE POLICY "automation_workflows_insert" ON public.automation_workflows
FOR INSERT WITH CHECK (user_id = get_current_user_id());
CREATE POLICY "automation_workflows_update" ON public.automation_workflows
FOR UPDATE USING (user_id = get_current_user_id());
CREATE POLICY "automation_workflows_delete" ON public.automation_workflows
FOR DELETE USING (user_id = get_current_user_id());

-- business_kpis
DROP POLICY IF EXISTS "Users can manage their own business KPIs" ON public.business_kpis;
CREATE POLICY "business_kpis_select" ON public.business_kpis
FOR SELECT USING (user_id = get_current_user_id());
CREATE POLICY "business_kpis_insert" ON public.business_kpis
FOR INSERT WITH CHECK (user_id = get_current_user_id());
CREATE POLICY "business_kpis_update" ON public.business_kpis
FOR UPDATE USING (user_id = get_current_user_id());
CREATE POLICY "business_kpis_delete" ON public.business_kpis
FOR DELETE USING (user_id = get_current_user_id());

-- analytics_events
DROP POLICY IF EXISTS "Users can manage their own analytics events" ON public.analytics_events;
CREATE POLICY "analytics_events_select" ON public.analytics_events
FOR SELECT USING (user_id = get_current_user_id());
CREATE POLICY "analytics_events_insert" ON public.analytics_events
FOR INSERT WITH CHECK (user_id = get_current_user_id());
CREATE POLICY "analytics_events_update" ON public.analytics_events
FOR UPDATE USING (user_id = get_current_user_id());
CREATE POLICY "analytics_events_delete" ON public.analytics_events
FOR DELETE USING (user_id = get_current_user_id());

-- two_factor_auth
DROP POLICY IF EXISTS "Users can manage their own 2FA" ON public.two_factor_auth;
CREATE POLICY "two_factor_auth_select" ON public.two_factor_auth
FOR SELECT USING (user_id = get_current_user_id());
CREATE POLICY "two_factor_auth_insert" ON public.two_factor_auth
FOR INSERT WITH CHECK (user_id = get_current_user_id());
CREATE POLICY "two_factor_auth_update" ON public.two_factor_auth
FOR UPDATE USING (user_id = get_current_user_id());
CREATE POLICY "two_factor_auth_delete" ON public.two_factor_auth
FOR DELETE USING (user_id = get_current_user_id());

-- 9. VERIFICAÇÃO FINAL - Garantir que policies de sistema estão corretas
-- security_sessions (mantém políticas especiais para sistema)
-- ai_cache (mantém políticas especiais para sistema)
-- audit_logs (mantém políticas especiais para admin)
-- collaboration_notifications (mantém políticas especiais para sistema)
-- subscribers (mantém políticas especiais de negócio)

-- 10. LIMPEZA E OTIMIZAÇÃO FINAL
-- Atualizar estatísticas para garantir performance otimizada
ANALYZE public.organization_members;
ANALYZE public.team_members;
ANALYZE public.template_reviews;
ANALYZE public.template_favorites;
ANALYZE public.template_purchases;
ANALYZE public.calculation_templates;
ANALYZE public.workflow_approvals;
ANALYZE public.automation_rules;
ANALYZE public.automation_executions;
ANALYZE public.automation_workflows;
ANALYZE public.business_kpis;
ANALYZE public.analytics_events;
ANALYZE public.two_factor_auth;
