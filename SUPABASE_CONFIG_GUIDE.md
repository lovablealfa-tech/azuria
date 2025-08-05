# 🗄️ Guia de Configuração do Supabase

Este guia fornece instruções detalhadas para configurar o banco de dados Supabase, executar migrações, configurar políticas de segurança (RLS) e implementar funções serverless.

## 📋 Pré-requisitos

- [Supabase CLI](https://supabase.com/docs/guides/cli) instalado
- Conta no [Supabase](https://supabase.com)
- Node.js 18+ instalado
- Projeto Supabase criado

## 🚀 Configuração Inicial

### 1. Instalação do Supabase CLI

```bash
# Windows (via npm)
npm install -g supabase

# Verificar instalação
supabase --version
```

### 2. Login no Supabase

```bash
supabase login
```

### 3. Inicializar o Projeto Local

```bash
# No diretório do projeto
supabase init

# Linkar com projeto remoto
supabase link --project-ref SEU_PROJECT_ID
```

## 🗃️ Migrações do Banco de Dados

### Estrutura das Migrações

O projeto possui as seguintes migrações principais:

```
supabase/migrations/
├── 20240515_create_user_profiles.sql      # Perfis de usuário
├── 20240517_business_settings.sql         # Configurações de negócio
├── 20250720043248-ea510099-...sql         # Funções de segurança
├── 20250720045616-92a77234-...sql         # Políticas RLS avançadas
├── 20250804234355_e60b1312-...sql         # Métricas e dashboards
└── ...
```

### Executar Migrações

#### Desenvolvimento Local

```bash
# Iniciar Supabase local
supabase start

# Aplicar migrações localmente
supabase db reset

# Ou aplicar apenas novas migrações
supabase db push
```

#### Produção

```bash
# Aplicar migrações no projeto remoto
supabase db push --linked

# Verificar status das migrações
supabase migration list
```

### Principais Tabelas Criadas

1. **user_profiles** - Perfis de usuário
2. **business_settings** - Configurações de negócio
3. **business_metrics** - Métricas de negócio
4. **sales_data** - Dados de vendas
5. **product_performance** - Performance de produtos
6. **dashboard_configurations** - Configurações de dashboard

## 🔒 Políticas de Segurança (RLS)

### Row Level Security (RLS)

Todas as tabelas principais têm RLS habilitado:

```sql
-- Exemplo de política RLS
ALTER TABLE user_profiles ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Usuários podem ler seu próprio perfil"
  ON user_profiles FOR SELECT
  USING (auth.uid() = id);
```

### Funções de Segurança

O projeto utiliza funções personalizadas para RLS:

```sql
-- Função para obter ID do usuário atual
CREATE OR REPLACE FUNCTION public.get_current_user_id()
RETURNS uuid
LANGUAGE sql
SECURITY DEFINER
STABLE
AS $$
  SELECT auth.uid();
$$;
```

### Verificar Políticas RLS

```bash
# Listar políticas de uma tabela
supabase db inspect --schema public --table user_profiles

# Testar políticas
supabase db test
```

## ⚡ Funções Serverless (Edge Functions)

### Funções Disponíveis

1. **ai-price-analysis** - Análise de preços com IA
2. **ai-gemini-chat** - Chat com Gemini AI
3. **check-subscription** - Verificação de assinatura
4. **create-checkout** - Criação de checkout
5. **customer-portal** - Portal do cliente

### Configuração das Funções

#### 1. Variáveis de Ambiente

Configure as seguintes variáveis no Supabase Dashboard:

```bash
# Gemini AI
GEMINI_API_KEY=sua_chave_gemini

# OpenAI (se usado)
OPENAI_API_KEY=sua_chave_openai

# Stripe (para pagamentos)
STRIPE_SECRET_KEY=sua_chave_stripe
STRIPE_WEBHOOK_SECRET=seu_webhook_secret
```

#### 2. Deploy das Funções

```bash
# Deploy todas as funções
supabase functions deploy

# Deploy função específica
supabase functions deploy ai-price-analysis

# Verificar logs
supabase functions logs ai-price-analysis
```

#### 3. Testar Funções Localmente

```bash
# Servir funções localmente
supabase functions serve

# Testar função específica
curl -X POST 'http://localhost:54321/functions/v1/ai-price-analysis' \
  -H 'Authorization: Bearer YOUR_ANON_KEY' \
  -H 'Content-Type: application/json' \
  -d '{
    "productName": "Produto Teste",
    "cost": 100,
    "category": "eletrônicos",
    "targetMargin": 30
  }'
```

### Exemplo de Função: AI Price Analysis

```typescript
// supabase/functions/ai-price-analysis/index.ts
import { serve } from "https://deno.land/std@0.168.0/http/server.ts";

interface PriceAnalysisRequest {
  productName: string;
  cost: number;
  currentPrice?: number;
  category: string;
  targetMargin?: number;
}

serve(async (req) => {
  // Lógica da função...
});
```

## 🔧 Configurações Avançadas

### 1. Configuração do config.toml

```toml
project_id = "seu_project_id"

[api]
enabled = true
port = 54321
schemas = ["public", "graphql_public"]

[auth]
enabled = true
site_url = "http://localhost:3000"
enable_signup = true
enable_email_confirmations = false

[functions.ai-price-analysis]
verify_jwt = false
```

### 2. Backup e Restore

```bash
# Backup do banco
supabase db dump --file backup.sql

# Restore do banco
supabase db reset --file backup.sql
```

### 3. Monitoramento

```bash
# Logs do banco
supabase logs db

# Logs das funções
supabase functions logs

# Status do projeto
supabase status
```

## 🚨 Troubleshooting

### Problemas Comuns

1. **Erro de RLS**: Verificar se as políticas estão corretas
2. **Função não responde**: Verificar variáveis de ambiente
3. **Migração falha**: Verificar sintaxe SQL

### Comandos de Debug

```bash
# Verificar conexão
supabase db ping

# Verificar migrações
supabase migration list

# Logs detalhados
supabase logs --level debug
```

## 📊 Monitoramento de Performance

### Métricas Importantes

1. **Tempo de resposta das queries**
2. **Uso de CPU e memória**
3. **Número de conexões ativas**
4. **Taxa de erro das funções**

### Otimizações

1. **Índices**: Criar índices para queries frequentes
2. **Connection Pooling**: Configurar pool de conexões
3. **Cache**: Implementar cache para dados estáticos

## 🔐 Segurança

### Boas Práticas

1. **RLS sempre habilitado** em tabelas sensíveis
2. **Validação de entrada** nas funções
3. **Logs de auditoria** para operações críticas
4. **Rotação de chaves** API regularmente

### Checklist de Segurança

- [ ] RLS habilitado em todas as tabelas
- [ ] Políticas RLS testadas
- [ ] Variáveis de ambiente seguras
- [ ] Logs de auditoria configurados
- [ ] Backup automático configurado

## 📚 Recursos Adicionais

- [Documentação Supabase](https://supabase.com/docs)
- [Guia de RLS](https://supabase.com/docs/guides/auth/row-level-security)
- [Edge Functions](https://supabase.com/docs/guides/functions)
- [CLI Reference](https://supabase.com/docs/reference/cli)

---

**Nota**: Este guia assume que você já tem um projeto Supabase configurado. Para criar um novo projeto, acesse [supabase.com](https://supabase.com) e siga as instruções de criação de projeto.