
-- Tabela para regras de negócio personalizadas
CREATE TABLE public.automation_rules (
  id UUID NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
  user_id UUID NOT NULL,
  name TEXT NOT NULL,
  description TEXT,
  is_active BOOLEAN NOT NULL DEFAULT true,
  rule_type TEXT NOT NULL CHECK (rule_type IN ('pricing', 'alert', 'workflow', 'notification')),
  conditions JSONB NOT NULL DEFAULT '[]'::jsonb,
  actions JSONB NOT NULL DEFAULT '[]'::jsonb,
  schedule JSONB,
  priority INTEGER NOT NULL DEFAULT 1 CHECK (priority BETWEEN 1 AND 5),
  tags TEXT[],
  version INTEGER NOT NULL DEFAULT 1,
  created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(),
  updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(),
  last_executed_at TIMESTAMP WITH TIME ZONE,
  execution_count INTEGER NOT NULL DEFAULT 0
);

-- Tabela para histórico de execuções de automações
CREATE TABLE public.automation_executions (
  id UUID NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
  rule_id UUID NOT NULL REFERENCES public.automation_rules(id) ON DELETE CASCADE,
  user_id UUID NOT NULL,
  status TEXT NOT NULL CHECK (status IN ('success', 'failed', 'pending', 'cancelled')),
  input_data JSONB,
  output_data JSONB,
  error_message TEXT,
  execution_time_ms INTEGER,
  started_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(),
  completed_at TIMESTAMP WITH TIME ZONE,
  metadata JSONB
);

-- Tabela para alertas avançados
CREATE TABLE public.automation_alerts (
  id UUID NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
  user_id UUID NOT NULL,
  rule_id UUID REFERENCES public.automation_rules(id) ON DELETE CASCADE,
  alert_type TEXT NOT NULL CHECK (alert_type IN ('margin_alert', 'cost_change', 'competitor_price', 'seasonal', 'performance', 'opportunity')),
  title TEXT NOT NULL,
  message TEXT NOT NULL,
  severity TEXT NOT NULL CHECK (severity IN ('low', 'medium', 'high', 'critical')),
  data JSONB,
  is_read BOOLEAN NOT NULL DEFAULT false,
  is_resolved BOOLEAN NOT NULL DEFAULT false,
  notification_channels TEXT[] DEFAULT ARRAY['app'],
  created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(),
  resolved_at TIMESTAMP WITH TIME ZONE,
  expires_at TIMESTAMP WITH TIME ZONE
);

-- Tabela para workflows automatizados
CREATE TABLE public.automation_workflows (
  id UUID NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
  user_id UUID NOT NULL,
  name TEXT NOT NULL,
  description TEXT,
  is_active BOOLEAN NOT NULL DEFAULT true,
  trigger_type TEXT NOT NULL CHECK (trigger_type IN ('schedule', 'event', 'manual', 'condition')),
  trigger_config JSONB NOT NULL,
  steps JSONB NOT NULL DEFAULT '[]'::jsonb,
  approval_required BOOLEAN NOT NULL DEFAULT false,
  approval_users UUID[],
  tags TEXT[],
  created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(),
  updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(),
  last_run_at TIMESTAMP WITH TIME ZONE,
  next_run_at TIMESTAMP WITH TIME ZONE,
  run_count INTEGER NOT NULL DEFAULT 0
);

-- Tabela para aprovações de workflows
CREATE TABLE public.workflow_approvals (
  id UUID NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
  workflow_id UUID NOT NULL REFERENCES public.automation_workflows(id) ON DELETE CASCADE,
  execution_id UUID,
  requested_by UUID NOT NULL,
  approver_id UUID,
  status TEXT NOT NULL CHECK (status IN ('pending', 'approved', 'rejected', 'expired')) DEFAULT 'pending',
  request_data JSONB,
  comment TEXT,
  requested_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(),
  responded_at TIMESTAMP WITH TIME ZONE,
  expires_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT (now() + interval '24 hours')
);

-- Tabela para templates de regras
CREATE TABLE public.automation_templates (
  id UUID NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
  name TEXT NOT NULL,
  description TEXT,
  category TEXT NOT NULL,
  template_data JSONB NOT NULL,
  is_public BOOLEAN NOT NULL DEFAULT true,
  created_by UUID,
  usage_count INTEGER NOT NULL DEFAULT 0,
  rating NUMERIC DEFAULT 0,
  tags TEXT[],
  created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(),
  updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now()
);

-- Habilitar RLS em todas as tabelas
ALTER TABLE public.automation_rules ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.automation_executions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.automation_alerts ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.automation_workflows ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.workflow_approvals ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.automation_templates ENABLE ROW LEVEL SECURITY;

-- Políticas RLS para automation_rules
CREATE POLICY "Users can manage their own automation rules" 
  ON public.automation_rules 
  FOR ALL 
  USING (auth.uid() = user_id);

-- Políticas RLS para automation_executions
CREATE POLICY "Users can view their own automation executions" 
  ON public.automation_executions 
  FOR ALL 
  USING (auth.uid() = user_id);

-- Políticas RLS para automation_alerts
CREATE POLICY "Users can manage their own automation alerts" 
  ON public.automation_alerts 
  FOR ALL 
  USING (auth.uid() = user_id);

-- Políticas RLS para automation_workflows
CREATE POLICY "Users can manage their own automation workflows" 
  ON public.automation_workflows 
  FOR ALL 
  USING (auth.uid() = user_id);

-- Políticas RLS para workflow_approvals
CREATE POLICY "Users can manage workflow approvals they're involved in" 
  ON public.workflow_approvals 
  FOR ALL 
  USING (auth.uid() = requested_by OR auth.uid() = approver_id);

-- Políticas RLS para automation_templates
CREATE POLICY "Users can view public templates and manage their own" 
  ON public.automation_templates 
  FOR SELECT 
  USING (is_public = true OR auth.uid() = created_by);

CREATE POLICY "Users can create templates" 
  ON public.automation_templates 
  FOR INSERT 
  WITH CHECK (auth.uid() = created_by);

CREATE POLICY "Users can update their own templates" 
  ON public.automation_templates 
  FOR UPDATE 
  USING (auth.uid() = created_by);

-- Índices para performance
CREATE INDEX idx_automation_rules_user_id ON public.automation_rules(user_id);
CREATE INDEX idx_automation_rules_active ON public.automation_rules(is_active) WHERE is_active = true;
CREATE INDEX idx_automation_executions_rule_id ON public.automation_executions(rule_id);
CREATE INDEX idx_automation_executions_status ON public.automation_executions(status);
CREATE INDEX idx_automation_alerts_user_id ON public.automation_alerts(user_id);
CREATE INDEX idx_automation_alerts_unread ON public.automation_alerts(user_id, is_read) WHERE is_read = false;
CREATE INDEX idx_automation_workflows_user_id ON public.automation_workflows(user_id);
CREATE INDEX idx_automation_workflows_next_run ON public.automation_workflows(next_run_at) WHERE is_active = true;
CREATE INDEX idx_workflow_approvals_status ON public.workflow_approvals(status) WHERE status = 'pending';

-- Triggers para updated_at
CREATE OR REPLACE FUNCTION public.update_automation_updated_at()
RETURNS trigger
LANGUAGE plpgsql
AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$;

CREATE TRIGGER update_automation_rules_updated_at
  BEFORE UPDATE ON public.automation_rules
  FOR EACH ROW
  EXECUTE FUNCTION public.update_automation_updated_at();

CREATE TRIGGER update_automation_workflows_updated_at
  BEFORE UPDATE ON public.automation_workflows
  FOR EACH ROW
  EXECUTE FUNCTION public.update_automation_updated_at();

CREATE TRIGGER update_automation_templates_updated_at
  BEFORE UPDATE ON public.automation_templates
  FOR EACH ROW
  EXECUTE FUNCTION public.update_automation_updated_at();
