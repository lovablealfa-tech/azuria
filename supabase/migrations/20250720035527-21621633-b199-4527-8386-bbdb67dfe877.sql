
-- FASE 1: Consolidação de Políticas RLS
-- Objetivo: Remover duplicatas e consolidar políticas similares

-- 1. Consolidar políticas duplicadas em calculation_history
DROP POLICY IF EXISTS "Usuários inserem apenas seus próprios cálculos" ON public.calculation_history;
DROP POLICY IF EXISTS "Usuários veem apenas seus próprios cálculos" ON public.calculation_history;

-- 2. Consolidar políticas de template_reviews para usar uma única política ALL
DROP POLICY IF EXISTS "Usuários podem criar reviews" ON public.template_reviews;
DROP POLICY IF EXISTS "Usuários podem atualizar suas próprias reviews" ON public.template_reviews;
DROP POLICY IF EXISTS "Usuários podem deletar suas próprias reviews" ON public.template_reviews;

CREATE POLICY "Users can manage their own reviews" ON public.template_reviews
FOR ALL USING (auth.uid() = user_id);

-- 3. Consolidar políticas de template_favorites
DROP POLICY IF EXISTS "Usuários podem adicionar favoritos" ON public.template_favorites;
DROP POLICY IF EXISTS "Usuários podem remover favoritos" ON public.template_favorites;
DROP POLICY IF EXISTS "Usuários podem ver seus favoritos" ON public.template_favorites;

CREATE POLICY "Users can manage their own favorites" ON public.template_favorites
FOR ALL USING (auth.uid() = user_id);

-- 4. Consolidar políticas de calculation_templates (manter SELECT separado para public access)
DROP POLICY IF EXISTS "Usuários podem atualizar seus próprios templates" ON public.calculation_templates;
DROP POLICY IF EXISTS "Usuários podem deletar seus próprios templates" ON public.calculation_templates;
DROP POLICY IF EXISTS "Usuários autenticados podem criar templates" ON public.calculation_templates;
DROP POLICY IF EXISTS "Usuários podem ver seus próprios templates" ON public.calculation_templates;

-- Manter política pública de SELECT
-- Criar política consolidada para operações privadas
CREATE POLICY "Users can manage their own templates" ON public.calculation_templates
FOR ALL USING (auth.uid() = created_by);

-- 5. Consolidar políticas de template_purchases
DROP POLICY IF EXISTS "Usuários podem registrar suas compras" ON public.template_purchases;
DROP POLICY IF EXISTS "Usuários podem ver suas próprias compras" ON public.template_purchases;

CREATE POLICY "Users can manage their own purchases" ON public.template_purchases
FOR ALL USING (auth.uid() = user_id);

-- 6. Otimizar política problemática de audit_logs que usa pattern matching
DROP POLICY IF EXISTS "Admins can view all audit logs" ON public.audit_logs;

-- Criar função SECURITY DEFINER para verificar se usuário é admin
CREATE OR REPLACE FUNCTION public.is_admin_user()
RETURNS boolean
LANGUAGE sql
SECURITY DEFINER
STABLE
AS $$
  SELECT EXISTS (
    SELECT 1 FROM public.user_profiles 
    WHERE id = auth.uid() 
    AND (email LIKE '%@admin.%' OR email IN ('admin@precifica.com', 'support@precifica.com'))
  );
$$;

-- Recriar política de admin usando função otimizada
CREATE POLICY "Admins can view all audit logs" ON public.audit_logs
FOR SELECT USING (public.is_admin_user());

-- 7. Criar índices para otimizar performance das políticas RLS
CREATE INDEX IF NOT EXISTS idx_calculation_history_user_id ON public.calculation_history(user_id);
CREATE INDEX IF NOT EXISTS idx_business_settings_user_id ON public.business_settings(user_id);
CREATE INDEX IF NOT EXISTS idx_user_profiles_email ON public.user_profiles(email);
CREATE INDEX IF NOT EXISTS idx_template_reviews_user_id ON public.template_reviews(user_id);
CREATE INDEX IF NOT EXISTS idx_template_favorites_user_id ON public.template_favorites(user_id);
CREATE INDEX IF NOT EXISTS idx_template_purchases_user_id ON public.template_purchases(user_id);
CREATE INDEX IF NOT EXISTS idx_calculation_templates_created_by ON public.calculation_templates(created_by);
CREATE INDEX IF NOT EXISTS idx_automation_rules_user_id ON public.automation_rules(user_id);
CREATE INDEX IF NOT EXISTS idx_automation_executions_user_id ON public.automation_executions(user_id);
CREATE INDEX IF NOT EXISTS idx_automation_alerts_user_id ON public.automation_alerts(user_id);
CREATE INDEX IF NOT EXISTS idx_automation_workflows_user_id ON public.automation_workflows(user_id);
CREATE INDEX IF NOT EXISTS idx_collaboration_notifications_user_id ON public.collaboration_notifications(user_id);
CREATE INDEX IF NOT EXISTS idx_calculation_shares_shared_by ON public.calculation_shares(shared_by);
CREATE INDEX IF NOT EXISTS idx_calculation_shares_shared_with ON public.calculation_shares(shared_with);
CREATE INDEX IF NOT EXISTS idx_calculation_comments_user_id ON public.calculation_comments(user_id);
CREATE INDEX IF NOT EXISTS idx_calculation_approvals_requested_by ON public.calculation_approvals(requested_by);
CREATE INDEX IF NOT EXISTS idx_calculation_approvals_approver_id ON public.calculation_approvals(approver_id);
CREATE INDEX IF NOT EXISTS idx_organization_members_user_id ON public.organization_members(user_id);
CREATE INDEX IF NOT EXISTS idx_organization_members_organization_id ON public.organization_members(organization_id);
CREATE INDEX IF NOT EXISTS idx_team_members_user_id ON public.team_members(user_id);
CREATE INDEX IF NOT EXISTS idx_team_members_team_id ON public.team_members(team_id);

-- 8. Otimizar políticas complexas com múltiplas subconsultas
-- Criar função para verificar acesso a cálculo
CREATE OR REPLACE FUNCTION public.can_access_calculation(calc_id uuid)
RETURNS boolean
LANGUAGE sql
SECURITY DEFINER
STABLE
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

-- Atualizar política de comentários para usar função otimizada
DROP POLICY IF EXISTS "Users can view comments on calculations they have access to" ON public.calculation_comments;
DROP POLICY IF EXISTS "Users can create comments on accessible calculations" ON public.calculation_comments;

CREATE POLICY "Users can view comments on accessible calculations" ON public.calculation_comments
FOR SELECT USING (public.can_access_calculation(calculation_id));

CREATE POLICY "Users can create comments on accessible calculations" ON public.calculation_comments
FOR INSERT WITH CHECK (
  auth.uid() = user_id AND 
  public.can_access_calculation(calculation_id)
);

-- 9. Remover políticas redundantes que já são cobertas por outras
-- Verificar se existem políticas ALL que já cobrem SELECT/INSERT/UPDATE/DELETE específicos
