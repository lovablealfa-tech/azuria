
-- Tabela para compartilhamentos de cálculos
CREATE TABLE public.calculation_shares (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  calculation_id UUID REFERENCES public.calculation_history(id) ON DELETE CASCADE,
  shared_by UUID REFERENCES auth.users(id) ON DELETE CASCADE,
  shared_with UUID REFERENCES auth.users(id) ON DELETE CASCADE,
  permission_level TEXT CHECK (permission_level IN ('view', 'comment', 'edit')) DEFAULT 'view',
  expires_at TIMESTAMP WITH TIME ZONE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  UNIQUE(calculation_id, shared_with)
);

-- Tabela para comentários em cálculos
CREATE TABLE public.calculation_comments (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  calculation_id UUID REFERENCES public.calculation_history(id) ON DELETE CASCADE,
  user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE,
  content TEXT NOT NULL,
  parent_id UUID REFERENCES public.calculation_comments(id) ON DELETE CASCADE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Tabela para aprovações de cálculos
CREATE TABLE public.calculation_approvals (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  calculation_id UUID REFERENCES public.calculation_history(id) ON DELETE CASCADE,
  requested_by UUID REFERENCES auth.users(id) ON DELETE CASCADE,
  approver_id UUID REFERENCES auth.users(id) ON DELETE CASCADE,
  status TEXT CHECK (status IN ('pending', 'approved', 'rejected')) DEFAULT 'pending',
  comment TEXT,
  approved_at TIMESTAMP WITH TIME ZONE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Tabela para notificações de colaboração
CREATE TABLE public.collaboration_notifications (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE,
  type TEXT CHECK (type IN ('share', 'comment', 'approval_request', 'approval_response', 'mention')) NOT NULL,
  title TEXT NOT NULL,
  message TEXT NOT NULL,
  related_id UUID, -- ID do cálculo, comentário ou aprovação relacionado
  is_read BOOLEAN DEFAULT FALSE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Habilitar RLS para todas as tabelas
ALTER TABLE public.calculation_shares ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.calculation_comments ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.calculation_approvals ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.collaboration_notifications ENABLE ROW LEVEL SECURITY;

-- Políticas RLS para calculation_shares
CREATE POLICY "Users can view shares they created or received"
  ON public.calculation_shares FOR SELECT
  USING (auth.uid() = shared_by OR auth.uid() = shared_with);

CREATE POLICY "Users can create shares for their calculations"
  ON public.calculation_shares FOR INSERT
  WITH CHECK (
    auth.uid() = shared_by AND 
    EXISTS (
      SELECT 1 FROM public.calculation_history 
      WHERE id = calculation_id AND user_id = auth.uid()
    )
  );

CREATE POLICY "Users can delete shares they created"
  ON public.calculation_shares FOR DELETE
  USING (auth.uid() = shared_by);

-- Políticas RLS para calculation_comments
CREATE POLICY "Users can view comments on calculations they have access to"
  ON public.calculation_comments FOR SELECT
  USING (
    EXISTS (
      SELECT 1 FROM public.calculation_history ch
      WHERE ch.id = calculation_id AND (
        ch.user_id = auth.uid() OR
        EXISTS (
          SELECT 1 FROM public.calculation_shares cs
          WHERE cs.calculation_id = ch.id AND cs.shared_with = auth.uid()
        )
      )
    )
  );

CREATE POLICY "Users can create comments on accessible calculations"
  ON public.calculation_comments FOR INSERT
  WITH CHECK (
    auth.uid() = user_id AND
    EXISTS (
      SELECT 1 FROM public.calculation_history ch
      WHERE ch.id = calculation_id AND (
        ch.user_id = auth.uid() OR
        EXISTS (
          SELECT 1 FROM public.calculation_shares cs
          WHERE cs.calculation_id = ch.id AND cs.shared_with = auth.uid()
          AND cs.permission_level IN ('comment', 'edit')
        )
      )
    )
  );

CREATE POLICY "Users can update their own comments"
  ON public.calculation_comments FOR UPDATE
  USING (auth.uid() = user_id);

CREATE POLICY "Users can delete their own comments"
  ON public.calculation_comments FOR DELETE
  USING (auth.uid() = user_id);

-- Políticas RLS para calculation_approvals
CREATE POLICY "Users can view approvals they requested or are assigned to approve"
  ON public.calculation_approvals FOR SELECT
  USING (auth.uid() = requested_by OR auth.uid() = approver_id);

CREATE POLICY "Users can create approval requests for their calculations"
  ON public.calculation_approvals FOR INSERT
  WITH CHECK (
    auth.uid() = requested_by AND
    EXISTS (
      SELECT 1 FROM public.calculation_history 
      WHERE id = calculation_id AND user_id = auth.uid()
    )
  );

CREATE POLICY "Approvers can update approval status"
  ON public.calculation_approvals FOR UPDATE
  USING (auth.uid() = approver_id);

-- Políticas RLS para collaboration_notifications
CREATE POLICY "Users can view their own notifications"
  ON public.collaboration_notifications FOR SELECT
  USING (auth.uid() = user_id);

CREATE POLICY "System can create notifications"
  ON public.collaboration_notifications FOR INSERT
  WITH CHECK (TRUE);

CREATE POLICY "Users can update their own notifications"
  ON public.collaboration_notifications FOR UPDATE
  USING (auth.uid() = user_id);

-- Trigger para atualizar updated_at em comentários
CREATE OR REPLACE FUNCTION update_calculation_comments_updated_at()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER update_calculation_comments_updated_at_trigger
  BEFORE UPDATE ON public.calculation_comments
  FOR EACH ROW
  EXECUTE FUNCTION update_calculation_comments_updated_at();

-- Função para criar notificações automaticamente
CREATE OR REPLACE FUNCTION create_collaboration_notification(
  _user_id UUID,
  _type TEXT,
  _title TEXT,
  _message TEXT,
  _related_id UUID DEFAULT NULL
)
RETURNS UUID AS $$
DECLARE
  notification_id UUID;
BEGIN
  INSERT INTO public.collaboration_notifications (user_id, type, title, message, related_id)
  VALUES (_user_id, _type, _title, _message, _related_id)
  RETURNING id INTO notification_id;
  
  RETURN notification_id;
END;
$$ LANGUAGE plpgsql;
