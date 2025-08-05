
-- FASE 2: Otimização Avançada de Performance
-- FASE 3: Reestruturação de Segurança com Sistema de Roles

-- 1. Criar sistema de roles adequado
CREATE TYPE IF NOT EXISTS public.app_role AS ENUM ('owner', 'admin', 'manager', 'member', 'viewer');

-- 2. Criar tabela de roles de usuário
CREATE TABLE IF NOT EXISTS public.user_roles (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id uuid REFERENCES auth.users(id) ON DELETE CASCADE NOT NULL,
    role app_role NOT NULL,
    organization_id uuid REFERENCES public.organizations(id) ON DELETE CASCADE,
    team_id uuid REFERENCES public.teams(id) ON DELETE CASCADE,
    granted_by uuid REFERENCES auth.users(id),
    granted_at timestamp with time zone DEFAULT now(),
    expires_at timestamp with time zone,
    is_active boolean DEFAULT true,
    created_at timestamp with time zone DEFAULT now(),
    UNIQUE (user_id, role, organization_id, team_id)
);

-- Habilitar RLS
ALTER TABLE public.user_roles ENABLE ROW LEVEL SECURITY;

-- 3. Criar funções SECURITY DEFINER otimizadas para verificação de roles
CREATE OR REPLACE FUNCTION public.has_role(_user_id uuid, _role app_role)
RETURNS boolean
LANGUAGE sql
SECURITY DEFINER
STABLE
AS $$
  SELECT EXISTS (
    SELECT 1 FROM public.user_roles
    WHERE user_id = _user_id
      AND role = _role
      AND is_active = true
      AND (expires_at IS NULL OR expires_at > now())
  );
$$;

CREATE OR REPLACE FUNCTION public.has_organization_role(_user_id uuid, _organization_id uuid, _role app_role)
RETURNS boolean
LANGUAGE sql
SECURITY DEFINER
STABLE
AS $$
  SELECT EXISTS (
    SELECT 1 FROM public.user_roles
    WHERE user_id = _user_id
      AND organization_id = _organization_id
      AND role = _role
      AND is_active = true
      AND (expires_at IS NULL OR expires_at > now())
  );
$$;

CREATE OR REPLACE FUNCTION public.has_team_role(_user_id uuid, _team_id uuid, _role app_role)
RETURNS boolean
LANGUAGE sql
SECURITY DEFINER
STABLE
AS $$
  SELECT EXISTS (
    SELECT 1 FROM public.user_roles
    WHERE user_id = _user_id
      AND team_id = _team_id
      AND role = _role
      AND is_active = true
      AND (expires_at IS NULL OR expires_at > now())
  );
$$;

-- 4. Função para verificar se usuário é admin (global ou de organização)
CREATE OR REPLACE FUNCTION public.is_admin_or_owner(_user_id uuid DEFAULT auth.uid())
RETURNS boolean
LANGUAGE sql
SECURITY DEFINER
STABLE
AS $$
  SELECT EXISTS (
    SELECT 1 FROM public.user_roles
    WHERE user_id = _user_id
      AND role IN ('admin', 'owner')
      AND is_active = true
      AND (expires_at IS NULL OR expires_at > now())
  ) OR EXISTS (
    SELECT 1 FROM public.user_profiles 
    WHERE id = _user_id 
    AND (email LIKE '%@admin.%' OR email IN ('admin@precifica.com', 'support@precifica.com'))
  );
$$;

-- 5. Políticas RLS para user_roles
CREATE POLICY "Users can view roles in their organizations" ON public.user_roles
FOR SELECT USING (
  user_id = auth.uid() OR
  public.is_admin_or_owner() OR
  EXISTS (
    SELECT 1 FROM public.organization_members om
    WHERE om.organization_id = user_roles.organization_id
      AND om.user_id = auth.uid()
      AND om.is_active = true
  )
);

CREATE POLICY "Admin can manage user roles" ON public.user_roles
FOR ALL USING (public.is_admin_or_owner());

-- 6. Índices adicionais para otimização
CREATE INDEX IF NOT EXISTS idx_user_roles_user_id ON public.user_roles(user_id);
CREATE INDEX IF NOT EXISTS idx_user_roles_organization_id ON public.user_roles(organization_id);
CREATE INDEX IF NOT EXISTS idx_user_roles_team_id ON public.user_roles(team_id);
CREATE INDEX IF NOT EXISTS idx_user_roles_role ON public.user_roles(role);
CREATE INDEX IF NOT EXISTS idx_user_roles_active ON public.user_roles(is_active, expires_at);

-- 7. Otimizar políticas complexas existentes usando o novo sistema de roles
-- Atualizar política de audit_logs para usar novo sistema
DROP POLICY IF EXISTS "Admins can view all audit logs" ON public.audit_logs;
CREATE POLICY "Admins can view all audit logs" ON public.audit_logs
FOR SELECT USING (public.is_admin_or_owner());

-- 8. Consolidar políticas de organization_members
DROP POLICY IF EXISTS "Members can view organization members" ON public.organization_members;
DROP POLICY IF EXISTS "Owners and admins can manage members" ON public.organization_members;

CREATE POLICY "Users can view their organization members" ON public.organization_members
FOR SELECT USING (
  EXISTS (
    SELECT 1 FROM public.organization_members om
    WHERE om.organization_id = organization_members.organization_id
      AND om.user_id = auth.uid()
      AND om.is_active = true
  )
);

CREATE POLICY "Admins can manage organization members" ON public.organization_members
FOR ALL USING (
  public.is_admin_or_owner() OR
  public.has_organization_role(auth.uid(), organization_id, 'admin') OR
  public.has_organization_role(auth.uid(), organization_id, 'owner')
);

-- 9. Otimizar políticas de team_members
DROP POLICY IF EXISTS "Team members can view team members" ON public.team_members;
DROP POLICY IF EXISTS "Team owners and admins can manage members" ON public.team_members;

CREATE POLICY "Users can view their team members" ON public.team_members
FOR SELECT USING (
  EXISTS (
    SELECT 1 FROM public.team_members tm
    WHERE tm.team_id = team_members.team_id
      AND tm.user_id = auth.uid()
  )
);

CREATE POLICY "Team admins can manage members" ON public.team_members
FOR ALL USING (
  public.is_admin_or_owner() OR
  public.has_team_role(auth.uid(), team_id, 'admin') OR
  public.has_team_role(auth.uid(), team_id, 'owner')
);

-- 10. Criar função para limpeza automática de roles expirados
CREATE OR REPLACE FUNCTION public.cleanup_expired_roles()
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
BEGIN
  UPDATE public.user_roles 
  SET is_active = false 
  WHERE expires_at < now() AND is_active = true;
END;
$$;

-- 11. Índices compostos para consultas complexas frequentes
CREATE INDEX IF NOT EXISTS idx_calculation_history_user_date ON public.calculation_history(user_id, date DESC);
CREATE INDEX IF NOT EXISTS idx_automation_executions_user_status ON public.automation_executions(user_id, status);
CREATE INDEX IF NOT EXISTS idx_collaboration_notifications_user_read ON public.collaboration_notifications(user_id, is_read);
CREATE INDEX IF NOT EXISTS idx_calculation_shares_calc_shared ON public.calculation_shares(calculation_id, shared_with);

-- 12. Trigger para atualização automática de timestamps
CREATE OR REPLACE FUNCTION public.update_user_roles_updated_at()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
BEGIN
  NEW.created_at = NOW();
  RETURN NEW;
END;
$$;

CREATE TRIGGER trigger_update_user_roles_timestamp
  BEFORE UPDATE ON public.user_roles
  FOR EACH ROW
  EXECUTE FUNCTION public.update_user_roles_updated_at();
