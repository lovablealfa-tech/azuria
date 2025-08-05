-- Create business metrics table
CREATE TABLE public.business_metrics (
  id UUID NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
  user_id UUID NOT NULL,
  metric_type TEXT NOT NULL, -- 'revenue', 'profit', 'ticket_medio', 'despesas', 'roi', 'cac', 'conversao', 'clientes_ativos', 'recompra'
  metric_value NUMERIC NOT NULL,
  period_type TEXT NOT NULL, -- 'daily', 'weekly', 'monthly', 'yearly'
  period_date DATE NOT NULL,
  metadata JSONB DEFAULT '{}',
  created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(),
  updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now()
);

-- Create sales data table
CREATE TABLE public.sales_data (
  id UUID NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
  user_id UUID NOT NULL,
  channel_name TEXT NOT NULL, -- 'mercado_livre', 'shopee', 'amazon', 'magalu', 'loja_fisica', 'site_proprio'
  product_name TEXT,
  product_id TEXT,
  sale_value NUMERIC NOT NULL,
  cost_value NUMERIC,
  profit_margin NUMERIC,
  commission_fee NUMERIC DEFAULT 0,
  advertising_cost NUMERIC DEFAULT 0,
  shipping_cost NUMERIC DEFAULT 0,
  sale_date DATE NOT NULL,
  metadata JSONB DEFAULT '{}',
  created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now()
);

-- Create product performance table
CREATE TABLE public.product_performance (
  id UUID NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
  user_id UUID NOT NULL,
  product_name TEXT NOT NULL,
  product_sku TEXT,
  total_sales NUMERIC DEFAULT 0,
  total_revenue NUMERIC DEFAULT 0,
  avg_margin NUMERIC DEFAULT 0,
  conversion_rate NUMERIC DEFAULT 0,
  units_sold INTEGER DEFAULT 0,
  views INTEGER DEFAULT 0,
  clicks INTEGER DEFAULT 0,
  period_start DATE NOT NULL,
  period_end DATE NOT NULL,
  channel_breakdown JSONB DEFAULT '{}', -- sales per channel
  performance_status TEXT DEFAULT 'good', -- 'excellent', 'good', 'average', 'poor'
  created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(),
  updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now()
);

-- Create dashboard configurations table
CREATE TABLE public.dashboard_configurations (
  id UUID NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
  user_id UUID NOT NULL,
  dashboard_name TEXT NOT NULL DEFAULT 'Meu Dashboard',
  is_default BOOLEAN DEFAULT false,
  widget_layout JSONB NOT NULL DEFAULT '[]', -- array of widget configs with positions
  template_type TEXT DEFAULT 'custom', -- 'ecommerce', 'services', 'retail', 'custom'
  sharing_settings JSONB DEFAULT '{"is_public": false, "shared_with": []}',
  created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(),
  updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now()
);

-- Enable RLS on all tables
ALTER TABLE public.business_metrics ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.sales_data ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.product_performance ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.dashboard_configurations ENABLE ROW LEVEL SECURITY;

-- Create RLS policies for business_metrics
CREATE POLICY "Users can manage their own business metrics"
ON public.business_metrics
FOR ALL
USING (user_id = get_current_user_id());

-- Create RLS policies for sales_data
CREATE POLICY "Users can manage their own sales data"
ON public.sales_data
FOR ALL
USING (user_id = get_current_user_id());

-- Create RLS policies for product_performance
CREATE POLICY "Users can manage their own product performance"
ON public.product_performance
FOR ALL
USING (user_id = get_current_user_id());

-- Create RLS policies for dashboard_configurations
CREATE POLICY "Users can manage their own dashboard configs"
ON public.dashboard_configurations
FOR ALL
USING (user_id = get_current_user_id());

-- Create indexes for better performance
CREATE INDEX idx_business_metrics_user_type_date ON public.business_metrics(user_id, metric_type, period_date);
CREATE INDEX idx_sales_data_user_channel_date ON public.sales_data(user_id, channel_name, sale_date);
CREATE INDEX idx_product_performance_user_status ON public.product_performance(user_id, performance_status);
CREATE INDEX idx_dashboard_configurations_user_default ON public.dashboard_configurations(user_id, is_default);

-- Create triggers for updated_at
CREATE TRIGGER update_business_metrics_updated_at
BEFORE UPDATE ON public.business_metrics
FOR EACH ROW
EXECUTE FUNCTION public.update_modified_column();

CREATE TRIGGER update_product_performance_updated_at
BEFORE UPDATE ON public.product_performance
FOR EACH ROW
EXECUTE FUNCTION public.update_modified_column();

CREATE TRIGGER update_dashboard_configurations_updated_at
BEFORE UPDATE ON public.dashboard_configurations
FOR EACH ROW
EXECUTE FUNCTION public.update_modified_column();