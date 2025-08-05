# 📜 Scripts de Configuração do Supabase

Esta pasta contém scripts automatizados para configurar e validar o Supabase no projeto Azuria.

## 📁 Arquivos Disponíveis

### 1. `setup-supabase.ps1`
**Configuração automatizada do Supabase**

Script PowerShell para configurar o Supabase automaticamente, incluindo inicialização, migrações e deploy de funções.

#### Uso:
```powershell
# Configuração local
.\scripts\setup-supabase.ps1 -ProjectId "seu-project-id" -Local

# Configuração de produção
.\scripts\setup-supabase.ps1 -ProjectId "seu-project-id" -Production

# Reset completo do banco local
.\scripts\setup-supabase.ps1 -ProjectId "seu-project-id" -Local -Reset
```

#### Funcionalidades:
- ✅ Verifica e instala Supabase CLI
- 🔗 Linka projeto local com remoto
- 🏠 Inicia Supabase local
- 📊 Aplica migrações
- ⚡ Deploy de funções serverless
- 🔍 Testa conexões
- 📋 Exibe informações do projeto

### 2. `validate-rls.sql`
**Validação das políticas RLS (Row Level Security)**

Script SQL para verificar se as políticas de segurança estão configuradas corretamente.

#### Uso:
```sql
-- Execute no Supabase SQL Editor ou via CLI
psql -h localhost -p 54322 -U postgres -d postgres -f scripts/validate-rls.sql
```

#### Verificações:
- 🔒 RLS habilitado em todas as tabelas
- 📋 Políticas existentes por tabela
- ⚙️ Funções de segurança
- 🧪 Testes de acesso de usuário
- 📊 Índices para performance
- 🔄 Triggers de atualização
- 📈 Relatório de segurança

### 3. `deploy-checklist.ps1`
**Checklist Completo de Deploy**

Script principal que executa todas as validações necessárias para deploy em produção.

**Funcionalidades:**
- ✅ Validação de variáveis de ambiente
- 🏗️ Validação de build de produção
- 🌐 Configuração de domínios e URLs de callback
- 📊 Configuração de monitoramento e métricas
- 🔒 Validação de SSL/HTTPS e headers de segurança
- 📋 Relatório completo com score de aprovação

**Uso:**
```powershell
# Checklist completo para produção
.\scripts\deploy-checklist.ps1 -Domain "precifica.app" -Environment production

# Checklist para staging com correções automáticas
.\scripts\deploy-checklist.ps1 -Domain "staging.precifica.app" -Environment staging -AutoFix

# Pular testes durante validação
.\scripts\deploy-checklist.ps1 -Domain "precifica.app" -Environment production -SkipTests

# Output detalhado
.\scripts\deploy-checklist.ps1 -Domain "precifica.app" -Environment production -Verbose
```

### 4. `setup-oauth-providers.ps1`
**Configuração de provedores OAuth (Google, GitHub)**

**Funcionalidades:**
- Configuração do Google OAuth (Google Cloud Console)
- Configuração do GitHub OAuth (GitHub Developer Settings)
- Atualização de URLs de callback no Supabase
- Validação de configurações OAuth
- Suporte para ambientes local e produção

**Uso:**
```powershell
# Configurar todos os provedores para produção
.\scripts\setup-oauth-providers.ps1 -Environment production -Domain "precifica.app"

# Configurar apenas Google para desenvolvimento
.\scripts\setup-oauth-providers.ps1 -Provider google -Environment local

# Validar configurações existentes
.\scripts\setup-oauth-providers.ps1 -ValidateOnly

# Configurar com URLs customizadas
.\.\scripts\setup-oauth-providers.ps1 -Environment production -Domain "precifica.app" -CallbackUrls @("https://app.precifica.com", "https://azuria.vercel.app")
```

### 5. `validate-env.ps1`
**Validação de Variáveis de Ambiente**

Script para validar e configurar variáveis de ambiente para diferentes ambientes.

**Funcionalidades:**
- ✅ Validação de variáveis obrigatórias
- 🔍 Verificação de formatos e padrões
- 📝 Criação de template .env
- 🔧 Correção automática de problemas
- 📊 Relatório de status das variáveis

**Uso:**
```powershell
# Validar ambiente de produção
.\scripts\validate-env.ps1 -Environment production

# Validar e corrigir problemas automaticamente
.\scripts\validate-env.ps1 -Environment staging -Fix

# Criar template .env
.\scripts\validate-env.ps1 -CreateTemplate
```

### 6. `validate-build.ps1`
**Validação de Build de Produção**

Script para validar build, testes e bundle da aplicação.

**Funcionalidades:**
- 🧪 Execução de testes unitários e E2E
- 🏗️ Validação do processo de build
- 📦 Análise de tamanho do bundle
- ✅ Verificação de arquivos de saída
- 📊 Relatório de performance

**Uso:**
```powershell
# Build completo com testes
.\scripts\validate-build.ps1

# Pular testes
.\scripts\validate-build.ps1 -SkipTests

# Apenas validar build existente
.\scripts\validate-build.ps1 -SkipBuild
```

### 7. `configure-domains.ps1`
**Configuração de Domínios e URLs**

Script para configurar domínios, DNS e URLs de callback.

**Funcionalidades:**
- 🌐 Configuração de URLs para diferentes ambientes
- 🔍 Validação de DNS e SSL
- 📝 Atualização de config.toml
- ✅ Teste de acessibilidade de URLs
- 📋 Instruções para Supabase e OAuth

**Uso:**
```powershell
# Configurar domínio de produção
.\scripts\configure-domains.ps1 -Domain "precifica.app" -Environment production

# Validar configuração existente
.\scripts\configure-domains.ps1 -Domain "precifica.app" -ValidateOnly

# Configurar staging
.\scripts\configure-domains.ps1 -Domain "staging.precifica.app" -Environment staging
```

### 8. `setup-monitoring.ps1`
**Configuração de Monitoramento**

Script para configurar ferramentas de monitoramento e métricas.

**Funcionalidades:**
- 📊 Configuração do Vercel Analytics
- 🐛 Setup do Sentry para error tracking
- 📈 Configuração de Web Vitals
- 🔍 Monitoramento do Supabase
- ⚡ Health checks automáticos

**Uso:**
```powershell
# Configurar todos os serviços
.\scripts\setup-monitoring.ps1 -Service all -Environment production -Setup

# Configurar apenas Sentry
.\scripts\setup-monitoring.ps1 -Service sentry -Setup

# Testar configuração
.\scripts\setup-monitoring.ps1 -Service all -Test
```

### 9. `test-functions.ps1`
**Teste das funções serverless**

Script PowerShell para testar todas as Edge Functions do Supabase.

#### Uso:
```powershell
# Teste local
.\scripts\test-functions.ps1

# Teste em produção
.\scripts\test-functions.ps1 -Production

# Teste com logs detalhados
.\scripts\test-functions.ps1 -Verbose

# Teste com configuração manual
.\scripts\test-functions.ps1 -SupabaseUrl "https://seu-projeto.supabase.co" -AnonKey "sua-chave"
```

#### Funções Testadas:
- 🤖 **ai-price-analysis** - Análise de preços com IA
- 💬 **ai-gemini-chat** - Chat com Gemini AI
- 📋 **check-subscription** - Verificação de assinatura
- 💳 **create-checkout** - Criação de checkout
- 👤 **customer-portal** - Portal do cliente

## 🚀 Fluxo de Configuração Recomendado

### 1. Primeira Configuração
```powershell
# 1. Configure o projeto local
.\scripts\setup-supabase.ps1 -ProjectId "seu-project-id" -Local

# 2. Valide as políticas RLS
# Execute validate-rls.sql no SQL Editor

# 3. Teste as funções
.\scripts\test-functions.ps1 -Verbose
```

### 2. Deploy para Produção
```powershell
# 1. Deploy para produção
.\scripts\setup-supabase.ps1 -ProjectId "seu-project-id" -Production

# 2. Teste funções em produção
.\scripts\test-functions.ps1 -Production
```

### 3. Manutenção Regular
```powershell
# Validar RLS periodicamente
# Execute validate-rls.sql

# Testar funções após mudanças
.\scripts\test-functions.ps1
```

## 🔧 Pré-requisitos

### Software Necessário:
- **PowerShell 5.1+** (Windows)
- **Node.js 18+**
- **Supabase CLI**
- **Git**

### Configuração Inicial:
1. **Conta Supabase**: Crie em [supabase.com](https://supabase.com)
2. **Projeto Supabase**: Crie um novo projeto
3. **Variáveis de Ambiente**: Configure `.env.local`

## 📋 Variáveis de Ambiente Necessárias

### Para Desenvolvimento Local:
```env
VITE_SUPABASE_URL=http://localhost:54321
VITE_SUPABASE_ANON_KEY=sua-chave-local
```

### Para Produção:
```env
VITE_SUPABASE_URL=https://seu-projeto.supabase.co
VITE_SUPABASE_ANON_KEY=sua-chave-anon
SUPABASE_SERVICE_ROLE_KEY=sua-chave-service
```

### Para Funções Serverless:
```env
GEMINI_API_KEY=sua-chave-gemini
OPENAI_API_KEY=sua-chave-openai
STRIPE_SECRET_KEY=sua-chave-stripe
STRIPE_WEBHOOK_SECRET=seu-webhook-secret
```

## 🐛 Troubleshooting

### Problemas Comuns:

#### 1. Supabase CLI não encontrado
```powershell
# Instalar via npm
npm install -g supabase

# Verificar instalação
supabase --version
```

#### 2. Erro de conexão local
```powershell
# Verificar se Docker está rodando
docker ps

# Reiniciar Supabase local
supabase stop
supabase start
```

#### 3. Políticas RLS falhando
```sql
-- Verificar usuário atual
SELECT auth.uid(), current_user;

-- Verificar políticas
SELECT * FROM pg_policies WHERE schemaname = 'public';
```

#### 4. Funções não respondem
```powershell
# Verificar logs
supabase functions logs nome-da-funcao

# Verificar variáveis de ambiente
# No Supabase Dashboard > Settings > Environment Variables
```

### Logs e Debug:

```powershell
# Logs do Supabase local
supabase logs

# Logs específicos do banco
supabase logs db

# Status completo
supabase status
```

## 📚 Recursos Adicionais

- [Documentação Supabase](https://supabase.com/docs)
- [Guia de RLS](https://supabase.com/docs/guides/auth/row-level-security)
- [Edge Functions](https://supabase.com/docs/guides/functions)
- [CLI Reference](https://supabase.com/docs/reference/cli)

## 🚀 Como Usar

### 📋 Checklist Completo de Deploy

Para executar todas as validações de deploy de uma vez:

```powershell
# Navegue até o diretório do projeto
cd Azuria

# Execute o checklist completo
.\scripts\deploy-checklist.ps1 -Domain "precifica.app" -Environment production
```

O script irá executar automaticamente:
1. ✅ Validação de variáveis de ambiente
2. 🏗️ Build e testes
3. 🌐 Configuração de domínios
4. 📊 Setup de monitoramento
5. 🔒 Validação de SSL/HTTPS

### 🔧 Scripts Individuais

Para executar validações específicas:

```powershell
# 1. Validar apenas variáveis de ambiente
.\scripts\validate-env.ps1 -Environment production

# 2. Validar build e testes
.\scripts\validate-build.ps1

# 3. Configurar domínios e URLs
.\scripts\configure-domains.ps1 -Domain "precifica.app" -Environment production

# 4. Configurar monitoramento
.\scripts\setup-monitoring.ps1 -Service all -Environment production -Setup

# 5. Configurar OAuth providers
.\scripts\setup-oauth-providers.ps1 -Environment production -Domain "precifica.app"
```

### 📊 Exemplo de Output

```
🚀 CHECKLIST COMPLETO DE DEPLOY
===============================
Domínio: precifica.app
Ambiente: production

📋 ETAPA 1: VARIÁVEIS DE AMBIENTE
=================================
🚀 Executando: Validação de Ambiente
✅ Validação de Ambiente: SUCESSO

📋 ETAPA 2: BUILD DE PRODUÇÃO
=============================
🚀 Executando: Validação de Build
✅ Validação de Build: SUCESSO

📊 RESUMO DO CHECKLIST DE DEPLOY
================================
🎯 Configuração:
   Domínio: precifica.app
   Ambiente: production
   Data: 2024-01-15 14:30:00

📋 Resultados por Etapa:
   ✅ 1. Variáveis de Ambiente
   ✅ 2. Build de Produção
   ✅ 3. Configuração de Domínios
   ✅ 4. Monitoramento e Métricas
   ✅ 5. SSL/HTTPS

📈 Score: 5/5 etapas concluídas

🎉 DEPLOY APROVADO!
✅ Todas as validações passaram
🚀 Aplicação pronta para produção
```

## 🤝 Contribuição

Para melhorar os scripts:

1. **Teste** os scripts em diferentes cenários
2. **Reporte** bugs ou problemas
3. **Sugira** melhorias
4. **Documente** novos casos de uso

## 📝 Notas Importantes

- ⚠️ **Backup**: Sempre faça backup antes de executar migrações em produção
- 🔐 **Segurança**: Nunca commite chaves de API no repositório
- 🧪 **Teste**: Sempre teste em ambiente local antes de produção
- 📊 **Monitoramento**: Monitore logs após deploy em produção

---

**Última atualização**: Janeiro 2025
**Versão**: 1.0.0