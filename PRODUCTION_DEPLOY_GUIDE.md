# 🚀 Guia de Deploy para Produção - Azuria

Este guia fornece um checklist completo para deploy seguro em produção.

## 📋 Checklist de Deploy

### ✅ 1. Variáveis de Ambiente

**Configurações Obrigatórias:**

```bash
# Supabase
VITE_SUPABASE_URL=https://yiornerygxhwfchnqslq.supabase.co
VITE_SUPABASE_ANON_KEY=sua_chave_anon_producao

# Aplicação
VITE_APP_URL=https://seu-dominio.com
VITE_APP_NAME="Azuria"
VITE_APP_VERSION=1.0.0

# APIs Externas
VITE_GEMINI_API_KEY=sua_chave_gemini
VITE_STRIPE_PUBLISHABLE_KEY=pk_live_...

# Analytics (Opcional)
VITE_GA_MEASUREMENT_ID=G-XXXXXXXXXX
VITE_HOTJAR_ID=sua_hotjar_id
```

**Verificação:**
```powershell
# Verificar se todas as variáveis estão definidas
.\scripts\validate-env.ps1 -Environment production
```

### ✅ 2. Build de Produção

**Teste Local:**
```bash
# 1. Instalar dependências
npm ci

# 2. Executar testes
npm run test
npm run test:e2e

# 3. Build de produção
npm run build

# 4. Preview local
npm run preview
```

**Verificações de Build:**
- [ ] Bundle size otimizado (< 2MB)
- [ ] Sem warnings críticos
- [ ] Assets comprimidos
- [ ] Source maps gerados
- [ ] PWA manifesto válido

**Script de Validação:**
```powershell
.\scripts\validate-build.ps1
```

### ✅ 3. Configuração de Domínios

**URLs de Callback no Supabase:**

1. **Acesse Supabase Dashboard:**
   - https://supabase.com/dashboard
   - Projeto: `yiornerygxhwfchnqslq`

2. **Authentication > URL Configuration:**
   ```
   Site URL: https://seu-dominio.com
   
   Redirect URLs:
   - https://seu-dominio.com/**
   - https://www.seu-dominio.com/**
   - https://precifica.app/**
   - https://app.precifica.com/**
   ```

3. **OAuth Providers:**
   - Google: Atualizar Authorized redirect URIs
   - GitHub: Atualizar Authorization callback URL

**Configuração DNS:**
```
# Registros necessários
A     @           IP_DO_SERVIDOR
CNAME www         seu-dominio.com
CNAME api         seu-dominio.com
```

### ✅ 4. Monitoramento

**Logs e Métricas:**

1. **Supabase Logs:**
   - Dashboard > Logs
   - Configurar alertas para erros
   - Monitorar performance de queries

2. **Vercel Analytics (se usando Vercel):**
   ```json
   {
     "analytics": {
       "enabled": true
     },
     "speed-insights": {
       "enabled": true
     }
   }
   ```

3. **Error Tracking:**
   ```typescript
   // Configurar Sentry ou similar
   import * as Sentry from "@sentry/react";
   
   Sentry.init({
     dsn: "YOUR_SENTRY_DSN",
     environment: "production"
   });
   ```

4. **Health Checks:**
   ```typescript
   // /api/health endpoint
   export async function GET() {
     return Response.json({
       status: 'ok',
       timestamp: new Date().toISOString(),
       version: process.env.VITE_APP_VERSION
     });
   }
   ```

### ✅ 5. SSL/HTTPS

**Certificados SSL:**

1. **Vercel (Automático):**
   - SSL automático para domínios customizados
   - Renovação automática

2. **Cloudflare (Recomendado):**
   ```
   SSL/TLS: Full (strict)
   Always Use HTTPS: On
   HSTS: Enabled
   ```

3. **Verificação SSL:**
   ```bash
   # Testar certificado
   curl -I https://seu-dominio.com
   
   # Verificar grade SSL
   # https://www.ssllabs.com/ssltest/
   ```

**Headers de Segurança:**
```typescript
// vercel.json
{
  "headers": [
    {
      "source": "/(.*)",
      "headers": [
        {
          "key": "Strict-Transport-Security",
          "value": "max-age=31536000; includeSubDomains"
        },
        {
          "key": "X-Content-Type-Options",
          "value": "nosniff"
        },
        {
          "key": "X-Frame-Options",
          "value": "DENY"
        },
        {
          "key": "X-XSS-Protection",
          "value": "1; mode=block"
        }
      ]
    }
  ]
}
```

## 🔧 Scripts de Deploy

### Deploy Automatizado
```powershell
# Script completo de deploy
.\scripts\deploy-production.ps1 -Domain "seu-dominio.com" -Validate
```

### Rollback
```powershell
# Em caso de problemas
.\scripts\rollback.ps1 -Version "v1.0.0"
```

## 🧪 Testes Pós-Deploy

### Testes Funcionais
```bash
# 1. Teste de autenticação
curl -X POST https://seu-dominio.com/api/auth/login

# 2. Teste de APIs
curl https://seu-dominio.com/api/health

# 3. Teste de funções Supabase
.\scripts\test-functions.ps1 -Environment production
```

### Testes de Performance
```bash
# Lighthouse CI
npx lhci autorun

# WebPageTest
# https://www.webpagetest.org/
```

### Checklist de Validação
- [ ] Login/logout funcionando
- [ ] Calculadora de preços operacional
- [ ] Integração com Stripe ativa
- [ ] Funções AI respondendo
- [ ] PWA instalável
- [ ] Performance > 90 (Lighthouse)
- [ ] Acessibilidade > 95
- [ ] SEO otimizado

## 🚨 Troubleshooting

### Problemas Comuns

**1. Erro de CORS:**
```typescript
// Verificar configuração no Supabase
// Dashboard > Settings > API
```

**2. Variáveis de Ambiente:**
```bash
# Verificar se todas estão definidas
echo $VITE_SUPABASE_URL
```

**3. Build Falha:**
```bash
# Limpar cache
npm run clean
rm -rf node_modules
npm ci
```

**4. SSL Issues:**
```bash
# Verificar certificado
openssl s_client -connect seu-dominio.com:443
```

## 📊 Monitoramento Contínuo

### Métricas Importantes
- Uptime > 99.9%
- Response time < 200ms
- Error rate < 0.1%
- Core Web Vitals verdes

### Alertas
```yaml
# Configurar alertas para:
- Erro 5xx > 5 em 5 minutos
- Response time > 1s
- Uso de CPU > 80%
- Uso de memória > 85%
```

## 🔄 Processo de Deploy

### 1. Pré-Deploy
```bash
# Executar checklist completo
.\scripts\pre-deploy-check.ps1
```

### 2. Deploy
```bash
# Deploy para staging primeiro
git push origin staging

# Após validação, deploy para produção
git push origin main
```

### 3. Pós-Deploy
```bash
# Validação automática
.\scripts\post-deploy-validation.ps1
```

## 📚 Recursos Adicionais

- [Supabase Production Checklist](https://supabase.com/docs/guides/platform/going-to-prod)
- [Vercel Deployment Guide](https://vercel.com/docs/deployments/overview)
- [Web Performance Best Practices](https://web.dev/fast/)
- [Security Headers Guide](https://securityheaders.com/)

---

**⚠️ Importante:** Sempre teste em ambiente de staging antes do deploy em produção!

**🆘 Suporte:** Em caso de problemas, consulte o [TROUBLESHOOTING.md](docs/TROUBLESHOOTING.md)