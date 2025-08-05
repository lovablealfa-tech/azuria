# ✅ Checklist de Configuração do Supabase

Use este checklist para garantir que o Supabase está configurado corretamente no projeto Azuria.

## 🎯 Configuração Inicial

### Pré-requisitos
- [ ] Conta criada no [Supabase](https://supabase.com)
- [ ] Projeto Supabase criado
- [ ] Node.js 18+ instalado
- [ ] PowerShell 5.1+ disponível
- [ ] Docker Desktop instalado (para desenvolvimento local)

### Instalação de Ferramentas
- [ ] Supabase CLI instalado (`npm install -g supabase`)
- [ ] CLI funcionando (`supabase --version`)
- [ ] Login realizado (`supabase login`)

## 🗄️ Configuração do Banco de Dados

### Migrações
- [ ] Projeto inicializado (`supabase init`)
- [ ] Projeto linkado (`supabase link --project-ref SEU_PROJECT_ID`)
- [ ] Supabase local iniciado (`supabase start`)
- [ ] Migrações aplicadas localmente (`supabase db reset`)
- [ ] Migrações aplicadas em produção (`supabase db push --linked`)

### Verificação das Tabelas
- [ ] `user_profiles` criada e com RLS
- [ ] `business_settings` criada e com RLS
- [ ] `business_metrics` criada e com RLS
- [ ] `sales_data` criada e com RLS
- [ ] `product_performance` criada e com RLS
- [ ] `dashboard_configurations` criada e com RLS

### Funções de Segurança
- [ ] `get_current_user_id()` criada
- [ ] `user_can_access_organization()` criada
- [ ] `has_organization_role()` criada
- [ ] `has_team_role()` criada
- [ ] `update_modified_column()` criada

## 🔒 Políticas de Segurança (RLS)

### Row Level Security
- [ ] RLS habilitado em `user_profiles`
- [ ] RLS habilitado em `business_settings`
- [ ] RLS habilitado em `business_metrics`
- [ ] RLS habilitado em `sales_data`
- [ ] RLS habilitado em `product_performance`
- [ ] RLS habilitado em `dashboard_configurations`

### Políticas de Acesso
- [ ] Usuários podem ler apenas seus próprios dados
- [ ] Usuários podem inserir apenas seus próprios dados
- [ ] Usuários podem atualizar apenas seus próprios dados
- [ ] Usuários podem deletar apenas seus próprios dados

### Validação RLS
- [ ] Script `validate-rls.sql` executado
- [ ] Testes de acesso passaram
- [ ] Relatório de segurança gerado
- [ ] Índices de performance verificados

## ⚡ Funções Serverless (Edge Functions)

### Deploy das Funções
- [ ] `ai-price-analysis` deployada
- [ ] `ai-gemini-chat` deployada
- [ ] `check-subscription` deployada
- [ ] `create-checkout` deployada
- [ ] `customer-portal` deployada

### Variáveis de Ambiente
- [ ] `GEMINI_API_KEY` configurada
- [ ] `OPENAI_API_KEY` configurada (se necessário)
- [ ] `STRIPE_SECRET_KEY` configurada
- [ ] `STRIPE_WEBHOOK_SECRET` configurada

### Teste das Funções
- [ ] `ai-price-analysis` testada e funcionando
- [ ] `ai-gemini-chat` testada e funcionando
- [ ] `check-subscription` testada e funcionando
- [ ] `create-checkout` testada e funcionando
- [ ] `customer-portal` testada e funcionando

## 🔧 Configuração do Projeto

### Arquivos de Configuração
- [ ] `supabase/config.toml` configurado
- [ ] `.env.local` criado com variáveis locais
- [ ] `.env.example` atualizado
- [ ] `vercel.json` configurado (se usando Vercel)

### Variáveis de Ambiente do Projeto
- [ ] `VITE_SUPABASE_URL` configurada
- [ ] `VITE_SUPABASE_ANON_KEY` configurada
- [ ] `SUPABASE_SERVICE_ROLE_KEY` configurada (produção)

## 🧪 Testes e Validação

### Testes Automatizados
- [ ] Script `setup-supabase.ps1` executado com sucesso
- [ ] Script `test-functions.ps1` executado com sucesso
- [ ] Todos os testes de função passaram
- [ ] Logs das funções verificados

### Testes Manuais
- [ ] Login de usuário funcionando
- [ ] Criação de perfil funcionando
- [ ] Salvamento de configurações funcionando
- [ ] Análise de preços com IA funcionando
- [ ] Chat com IA funcionando

## 🚀 Deploy e Produção

### Configuração de Produção
- [ ] Migrações aplicadas em produção
- [ ] Funções deployadas em produção
- [ ] Variáveis de ambiente configuradas em produção
- [ ] SSL/TLS configurado
- [ ] Domínio customizado configurado (se aplicável)

### Monitoramento
- [ ] Logs de produção configurados
- [ ] Alertas de erro configurados
- [ ] Métricas de performance monitoradas
- [ ] Backup automático configurado

## 🔐 Segurança Final

### Auditoria de Segurança
- [ ] Todas as chaves de API são seguras
- [ ] RLS testado com diferentes usuários
- [ ] Políticas de acesso validadas
- [ ] Logs de auditoria configurados

### Backup e Recuperação
- [ ] Estratégia de backup definida
- [ ] Processo de recuperação testado
- [ ] Documentação de emergência criada

## 📊 Performance e Otimização

### Índices de Banco
- [ ] Índices criados para queries frequentes
- [ ] Performance de queries verificada
- [ ] Planos de execução analisados

### Otimização de Funções
- [ ] Tempo de resposta das funções otimizado
- [ ] Uso de memória monitorado
- [ ] Cache implementado onde necessário

## 📚 Documentação

### Documentação Técnica
- [ ] `SUPABASE_CONFIG_GUIDE.md` revisado
- [ ] `scripts/README.md` atualizado
- [ ] Comentários no código atualizados
- [ ] Diagramas de arquitetura criados

### Documentação para Equipe
- [ ] Guia de desenvolvimento criado
- [ ] Procedimentos de deploy documentados
- [ ] Troubleshooting documentado
- [ ] Contatos de emergência definidos

## 🎉 Finalização

### Checklist Final
- [ ] Todos os itens acima verificados
- [ ] Testes end-to-end realizados
- [ ] Equipe treinada nos procedimentos
- [ ] Monitoramento ativo
- [ ] Documentação completa

---

## 📋 Comandos de Verificação Rápida

### Status do Projeto
```bash
# Verificar status local
supabase status

# Verificar migrações
supabase migration list

# Testar conexão
supabase db ping
```

### Teste Rápido das Funções
```powershell
# Testar todas as funções
.\scripts\test-functions.ps1

# Verificar logs
supabase functions logs
```

### Validação de Segurança
```sql
-- Execute no SQL Editor
\i scripts/validate-rls.sql
```

## 🚨 Troubleshooting Rápido

### Problemas Comuns

**Erro de RLS:**
```sql
SELECT auth.uid(); -- Verificar usuário atual
```

**Função não responde:**
```bash
supabase functions logs nome-da-funcao
```

**Migração falha:**
```bash
supabase db reset --debug
```

**Conexão local falha:**
```bash
supabase stop
supabase start
```

---

**Data de Criação**: Janeiro 2025  
**Versão**: 1.0.0  
**Última Verificação**: ___/___/___  
**Responsável**: ________________