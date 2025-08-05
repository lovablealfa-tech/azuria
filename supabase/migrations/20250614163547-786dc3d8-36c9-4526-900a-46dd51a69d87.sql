
-- Criar enum para categorias de templates
CREATE TYPE template_category AS ENUM (
  'ecommerce',
  'restaurante',
  'servicos',
  'artesanal',
  'saas',
  'varejo',
  'industria',
  'consultoria',
  'outros'
);

-- Criar enum para status de templates
CREATE TYPE template_status AS ENUM (
  'draft',
  'published',
  'archived'
);

-- Tabela principal de templates
CREATE TABLE public.calculation_templates (
  id UUID NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
  name TEXT NOT NULL,
  description TEXT,
  category template_category NOT NULL,
  sector_specific_config JSONB NOT NULL DEFAULT '{}',
  default_values JSONB NOT NULL DEFAULT '{}',
  custom_formulas JSONB DEFAULT '{}',
  image_url TEXT,
  price DECIMAL(10,2) DEFAULT 0,
  is_premium BOOLEAN DEFAULT false,
  is_public BOOLEAN DEFAULT true,
  status template_status DEFAULT 'published',
  created_by UUID REFERENCES auth.users(id) ON DELETE CASCADE,
  downloads_count INTEGER DEFAULT 0,
  rating DECIMAL(3,2) DEFAULT 0,
  created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(),
  updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now()
);

-- Tabela de compras de templates
CREATE TABLE public.template_purchases (
  id UUID NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
  user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE NOT NULL,
  template_id UUID REFERENCES public.calculation_templates(id) ON DELETE CASCADE NOT NULL,
  purchase_price DECIMAL(10,2) NOT NULL,
  purchased_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(),
  UNIQUE(user_id, template_id)
);

-- Tabela de avaliações de templates
CREATE TABLE public.template_reviews (
  id UUID NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
  user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE NOT NULL,
  template_id UUID REFERENCES public.calculation_templates(id) ON DELETE CASCADE NOT NULL,
  rating INTEGER CHECK (rating >= 1 AND rating <= 5) NOT NULL,
  comment TEXT,
  created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(),
  UNIQUE(user_id, template_id)
);

-- Tabela de templates favoritos
CREATE TABLE public.template_favorites (
  id UUID NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
  user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE NOT NULL,
  template_id UUID REFERENCES public.calculation_templates(id) ON DELETE CASCADE NOT NULL,
  created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(),
  UNIQUE(user_id, template_id)
);

-- Habilitar RLS em todas as tabelas
ALTER TABLE public.calculation_templates ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.template_purchases ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.template_reviews ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.template_favorites ENABLE ROW LEVEL SECURITY;

-- Políticas RLS para calculation_templates
CREATE POLICY "Templates públicos são visíveis para todos" 
  ON public.calculation_templates 
  FOR SELECT 
  USING (is_public = true AND status = 'published');

CREATE POLICY "Usuários podem ver seus próprios templates" 
  ON public.calculation_templates 
  FOR SELECT 
  USING (auth.uid() = created_by);

CREATE POLICY "Usuários autenticados podem criar templates" 
  ON public.calculation_templates 
  FOR INSERT 
  WITH CHECK (auth.uid() = created_by);

CREATE POLICY "Usuários podem atualizar seus próprios templates" 
  ON public.calculation_templates 
  FOR UPDATE 
  USING (auth.uid() = created_by);

CREATE POLICY "Usuários podem deletar seus próprios templates" 
  ON public.calculation_templates 
  FOR DELETE 
  USING (auth.uid() = created_by);

-- Políticas RLS para template_purchases
CREATE POLICY "Usuários podem ver suas próprias compras" 
  ON public.template_purchases 
  FOR SELECT 
  USING (auth.uid() = user_id);

CREATE POLICY "Usuários podem registrar suas compras" 
  ON public.template_purchases 
  FOR INSERT 
  WITH CHECK (auth.uid() = user_id);

-- Políticas RLS para template_reviews
CREATE POLICY "Reviews são públicas" 
  ON public.template_reviews 
  FOR SELECT 
  USING (true);

CREATE POLICY "Usuários podem criar reviews" 
  ON public.template_reviews 
  FOR INSERT 
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Usuários podem atualizar suas próprias reviews" 
  ON public.template_reviews 
  FOR UPDATE 
  USING (auth.uid() = user_id);

CREATE POLICY "Usuários podem deletar suas próprias reviews" 
  ON public.template_reviews 
  FOR DELETE 
  USING (auth.uid() = user_id);

-- Políticas RLS para template_favorites
CREATE POLICY "Usuários podem ver seus favoritos" 
  ON public.template_favorites 
  FOR SELECT 
  USING (auth.uid() = user_id);

CREATE POLICY "Usuários podem adicionar favoritos" 
  ON public.template_favorites 
  FOR INSERT 
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Usuários podem remover favoritos" 
  ON public.template_favorites 
  FOR DELETE 
  USING (auth.uid() = user_id);

-- Função para atualizar rating médio dos templates
CREATE OR REPLACE FUNCTION update_template_rating()
RETURNS TRIGGER AS $$
BEGIN
  UPDATE public.calculation_templates 
  SET rating = (
    SELECT COALESCE(AVG(rating), 0)
    FROM public.template_reviews 
    WHERE template_id = COALESCE(NEW.template_id, OLD.template_id)
  )
  WHERE id = COALESCE(NEW.template_id, OLD.template_id);
  
  RETURN COALESCE(NEW, OLD);
END;
$$ LANGUAGE plpgsql;

-- Trigger para atualizar rating automaticamente
CREATE TRIGGER update_template_rating_trigger
  AFTER INSERT OR UPDATE OR DELETE ON public.template_reviews
  FOR EACH ROW EXECUTE FUNCTION update_template_rating();

-- Função para atualizar contador de downloads
CREATE OR REPLACE FUNCTION increment_template_downloads()
RETURNS TRIGGER AS $$
BEGIN
  UPDATE public.calculation_templates 
  SET downloads_count = downloads_count + 1
  WHERE id = NEW.template_id;
  
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Trigger para incrementar downloads
CREATE TRIGGER increment_downloads_trigger
  AFTER INSERT ON public.template_purchases
  FOR EACH ROW EXECUTE FUNCTION increment_template_downloads();

-- Inserir templates padrão para diferentes setores
INSERT INTO public.calculation_templates (name, description, category, default_values, sector_specific_config, is_public, created_by) VALUES
('E-commerce Básico', 'Template otimizado para lojas online com marketplace', 'ecommerce', 
 '{"margin": 40, "tax": "7", "cardFee": "3.5", "shipping": "15"}',
 '{"marketplaceFee": 12, "returnRate": 5, "packagingCost": 2}', 
 true, NULL),

('Restaurante', 'Cálculo de preços para pratos e bebidas', 'restaurante',
 '{"margin": 300, "tax": "7", "cardFee": "2.5", "shipping": "0"}',
 '{"foodCost": true, "laborCost": 30, "wastageRate": 8}',
 true, NULL),

('Serviços Profissionais', 'Template para consultoria e serviços', 'servicos',
 '{"margin": 60, "tax": "4.5", "cardFee": "2", "shipping": "0"}',
 '{"hourlyRate": 100, "overhead": 25, "expertise": "premium"}',
 true, NULL),

('Artesanal', 'Para produtos artesanais e handmade', 'artesanal',
 '{"margin": 100, "tax": "3", "cardFee": "4", "shipping": "12"}',
 '{"materialCost": true, "timeInvestment": 4, "uniqueness": "high"}',
 true, NULL),

('SaaS/Software', 'Precificação para produtos digitais', 'saas',
 '{"margin": 80, "tax": "6", "cardFee": "3", "shipping": "0"}',
 '{"recurringRevenue": true, "churnRate": 5, "supportCost": 20}',
 true, NULL);
