# 🚀 Guia Rápido de Deploy - Azuria

## 📋 Checklist Automático

Este projeto inclui um sistema completo de validação para deploy em produção. Execute o checklist automático para garantir que sua aplicação está pronta para produção.

## ⚡ Uso Rápido

### 1. Checklist Completo (Recomendado)

```powershell
# Execute todas as validações de uma vez
.\scripts\deploy-checklist.ps1 -Domain "precifica.app" -Environment production
```

### 2. Checklist com Correções Automáticas

```powershell
# Tenta corrigir problemas automaticamente
.\scripts\deploy-checklist.ps1 -Domain "precifica.app" -Environment production -AutoFix
```

### 3. Checklist para Staging

```powershell
# Validações para ambiente de staging
.\scripts\deploy-checklist.ps1 -Domain "staging.precifica.app" -Environment staging
```

## 📊 O que é Validado

### ✅ 1. Variáveis de Ambiente
- `VITE_SUPABASE_URL`
- `VITE_SUPABASE_ANON_KEY`
- `VITE_GEMINI_API_KEY`
- `VITE_STRIPE_PUBLISHABLE_KEY`
- Validação de formatos e padrões

### 🏗️ 2. Build de Produção
- Execução de testes unitários
- Execução de testes E2E
- Build da aplicação
- Análise de tamanho do bundle
- Validação de arquivos de saída

### 🌐 3. Configuração de Domínios
- Validação de DNS
- Teste de conectividade
- URLs de callback do Supabase
- Configuração de OAuth providers

### 📊 4. Monitoramento
- Vercel Analytics
- Sentry (Error Tracking)
- Web Vitals
- Health Checks
- Logs do Supabase

### 🔒 5. SSL/HTTPS
- Certificado SSL válido
- Headers de segurança
- HTTPS funcionando
- Redirecionamentos seguros

## 🎯 Resultados

### ✅ Deploy Aprovado
```
🎉 DEPLOY APROVADO!
✅ Todas as validações passaram
🚀 Aplicação pronta para produção

📋 Próximos passos:
1. Execute o deploy: git push origin main
2. Monitore logs durante deploy
3. Teste funcionalidades críticas
4. Configure alertas de monitoramento
```

### ❌ Deploy Reprovado
```
❌ DEPLOY REPROVADO
⚠️ 2 etapa(s) falharam
🔧 Corrija os problemas antes do deploy

🆘 Problemas encontrados:
   • 1. Variáveis de Ambiente: VITE_GEMINI_API_KEY não configurada
   • 4. Monitoramento e Métricas: Sentry não configurado
```

## 🔧 Scripts Individuais

Se preferir executar validações específicas:

```powershell
# Apenas variáveis de ambiente
.\scripts\validate-env.ps1 -Environment production

# Apenas build e testes
.\scripts\validate-build.ps1

# Apenas configuração de domínios
.\scripts\configure-domains.ps1 -Domain "precifica.app" -Environment production

# Apenas monitoramento
.\scripts\setup-monitoring.ps1 -Service all -Environment production -Setup

# Apenas OAuth providers
.\scripts\setup-oauth-providers.ps1 -Environment production -Domain "precifica.app"
```

## 🚨 Pré-requisitos

Antes de executar o checklist, certifique-se de ter:

### 🔑 Credenciais
- [ ] Projeto Supabase criado
- [ ] Google Cloud Console configurado
- [ ] GitHub OAuth App criada
- [ ] Conta Vercel configurada
- [ ] Conta Sentry criada (opcional)

### 🌐 Domínio
- [ ] Domínio registrado
- [ ] DNS configurado
- [ ] Certificado SSL válido

### 📦 Dependências
- [ ] Node.js instalado
- [ ] PowerShell 5+ ou PowerShell Core
- [ ] Git configurado

## 🆘 Solução de Problemas

### Erro: "Script não encontrado"
```powershell
# Certifique-se de estar no diretório correto
cd Azuria
pwd  # Deve mostrar o caminho do projeto
```

### Erro: "Execution Policy"
```powershell
# Permitir execução de scripts (uma vez)
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
```

### Erro: "Variáveis de ambiente não encontradas"
```powershell
# Criar arquivo .env baseado no template
.\scripts\validate-env.ps1 -CreateTemplate
# Editar .env com suas credenciais
notepad .env
```

### Erro: "Build falhou"
```powershell
# Instalar dependências
npm install
# Executar build manualmente
npm run build
```

## 📚 Documentação Completa

- [Guia de Deploy Completo](./PRODUCTION_DEPLOY_GUIDE.md)
- [Configuração OAuth](./SUPABASE_AUTH_PROVIDERS_GUIDE.md)
- [Scripts Disponíveis](./scripts/README.md)
- [Arquitetura do Sistema](./docs/ARCHITECTURE.md)

## 🤝 Suporte

Se encontrar problemas:

1. Verifique os logs detalhados com `-Verbose`
2. Execute scripts individuais para isolar o problema
3. Consulte a documentação específica
4. Verifique as configurações no Supabase Dashboard

---

**💡 Dica:** Execute o checklist sempre antes de fazer deploy em produção para evitar problemas e garantir a melhor experiência para seus usuários.