-- Inserir templates pré-configurados para diferentes setores

-- Templates para E-commerce
INSERT INTO public.calculation_templates (
  name, 
  category, 
  description, 
  default_values, 
  sector_specific_config, 
  is_premium, 
  is_public,
  status,
  downloads_count,
  rating
) VALUES 
(
  'E-commerce Básico',
  'ecommerce',
  'Template para lojas virtuais com margem padrão e taxas de marketplace.',
  '{
    "cost": "",
    "margin": 35,
    "tax": "12",
    "cardFee": "4.5",
    "otherCosts": "5",
    "shipping": "15",
    "includeShipping": true
  }',
  '{
    "marketplace_fees": {
      "mercado_livre": 16.5,
      "shopee": 12.0,
      "amazon": 15.0
    },
    "recommended_margin": "35-45%",
    "sector_notes": "Considere taxas de marketplace e frete grátis"
  }',
  false,
  true,
  'published',
  0,
  4.5
),
(
  'E-commerce Premium',
  'ecommerce', 
  'Template avançado para grandes volumes com otimizações de margem.',
  '{
    "cost": "",
    "margin": 40,
    "tax": "8.5",
    "cardFee": "3.5",
    "otherCosts": "3",
    "shipping": "12",
    "includeShipping": true
  }',
  '{
    "volume_discounts": true,
    "bulk_shipping": true,
    "premium_features": ["advanced_analytics", "competitor_monitoring"],
    "recommended_margin": "40-50%"
  }',
  true,
  true,
  'published',
  0,
  4.8
),

-- Templates para Restaurante
(
  'Restaurante Delivery',
  'restaurante',
  'Precificação para delivery com taxas de aplicativos incluídas.',
  '{
    "cost": "",
    "margin": 60,
    "tax": "6",
    "cardFee": "4.99",
    "otherCosts": "8",
    "shipping": "0",
    "includeShipping": false
  }',
  '{
    "delivery_apps": {
      "ifood": 27,
      "uber_eats": 25,
      "rappi": 23
    },
    "food_cost_percentage": "30-35%",
    "recommended_margin": "60-70%",
    "sector_notes": "Margem alta devido às taxas de delivery"
  }',
  false,
  true,
  'published',
  0,
  4.6
),
(
  'Restaurante Balcão',
  'restaurante',
  'Template para vendas presenciais com menor margem.',
  '{
    "cost": "",
    "margin": 45,
    "tax": "6",
    "cardFee": "3.2",
    "otherCosts": "5",
    "shipping": "0",
    "includeShipping": false
  }',
  '{
    "table_service": true,
    "food_cost_percentage": "30-35%",
    "recommended_margin": "45-55%",
    "overhead_costs": ["rent", "staff", "utilities"]
  }',
  false,
  true,
  'published',
  0,
  4.4
),

-- Templates para Serviços
(
  'Serviços Digitais',
  'servicos',
  'Precificação para consultorias e serviços online.',
  '{
    "cost": "",
    "margin": 70,
    "tax": "15",
    "cardFee": "4.99",
    "otherCosts": "10",
    "shipping": "0",
    "includeShipping": false
  }',
  '{
    "hourly_rate_base": true,
    "expertise_multiplier": "1.5-3.0",
    "recommended_margin": "70-80%",
    "pricing_model": "value_based"
  }',
  false,
  true,
  'published',
  0,
  4.7
),

-- Templates para Artesanal
(
  'Produtos Artesanais',
  'artesanal',
  'Template para produtos feitos à mão com valor agregado.',
  '{
    "cost": "",
    "margin": 55,
    "tax": "8",
    "cardFee": "4.5",
    "otherCosts": "12",
    "shipping": "18",
    "includeShipping": true
  }',
  '{
    "handmade_premium": 1.3,
    "time_investment": "high",
    "recommended_margin": "55-70%",
    "pricing_factors": ["materials", "time", "uniqueness", "skill"]
  }',
  false,
  true,
  'published',
  0,
  4.3
),

-- Templates para Varejo
(
  'Varejo Físico',
  'varejo',
  'Template para lojas físicas com custos operacionais.',
  '{
    "cost": "",
    "margin": 40,
    "tax": "12",
    "cardFee": "3.8",
    "otherCosts": "15",
    "shipping": "0",
    "includeShipping": false
  }',
  '{
    "store_overhead": "high",
    "inventory_turnover": "medium",
    "recommended_margin": "40-50%",
    "fixed_costs": ["rent", "staff", "utilities", "security"]
  }',
  false,
  true,
  'published',
  0,
  4.2
),

-- Templates Premium
(
  'SaaS Avançado',
  'saas',
  'Precificação para software com múltiplos planos.',
  '{
    "cost": "",
    "margin": 80,
    "tax": "15",
    "cardFee": "2.9",
    "otherCosts": "20",
    "shipping": "0",
    "includeShipping": false
  }',
  '{
    "recurring_revenue": true,
    "development_costs": "high",
    "recommended_margin": "80-90%",
    "pricing_tiers": ["basic", "professional", "enterprise"]
  }',
  true,
  true,
  'published',
  0,
  4.9
);