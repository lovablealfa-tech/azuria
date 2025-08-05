# 🚀 Guia Completo de Deploy no Vercel - Precifica+

Este guia te ajudará a fazer o deploy do Precifica+ no Vercel de forma rápida e segura.

## 📋 Pré-requisitos

- ✅ Conta no [Vercel](https://vercel.com)
- ✅ Conta no [Supabase](https://supabase.com)
- ✅ Repositório no GitHub/GitLab/Bitbucket
- ✅ Node.js 18+ instalado localmente

## 🎯 Passo a Passo

### 1. 📁 Preparação do Projeto

```bash
# Clone o repositório (se ainda não fez)
git clone <seu-repositorio>
cd Azuria

# Instale as dependências
npm install

# Teste o build local
npm run build
```

### 2. 🗄️ Configuração do Supabase

#### 2.1 Criar Projeto no Supabase

1. Acesse [supabase.com/dashboard](https://supabase.com/dashboard)
2. Clique em **"New Project"**
3. Escolha sua organização
4. Configure:
   - **Name**: `precifica-plus-prod`
   - **Database Password**: Use uma senha forte
   - **Region**: Escolha a região mais próxima dos seus usuários
5. Clique em **"Create new project"**

#### 2.2 Obter Credenciais

1. No dashboard do projeto, vá em **Settings > API**
2. Copie:
   - **Project URL** (VITE_SUPABASE_URL)
   - **anon public** key (VITE_SUPABASE_ANON_KEY)

#### 2.3 Configurar Database

```sql
-- Execute no SQL Editor do Supabase
-- Copie e cole o conteúdo dos arquivos em supabase/migrations/
```

#### 2.4 Configurar Authentication

1. Vá em **Authentication > Settings**
2. Configure **Site URL**: `https://seu-dominio.vercel.app`
3. Adicione **Redirect URLs**:
   ```
   https://seu-dominio.vercel.app/auth/callback
   https://seu-dominio.vercel.app/
   ```

### 3. 🚀 Deploy no Vercel

#### Opção A: Via Dashboard (Recomendado)

1. **Conectar Repositório**:
   - Acesse [vercel.com/dashboard](https://vercel.com/dashboard)
   - Clique em **"New Project"**
   - Importe seu repositório do GitHub/GitLab/Bitbucket

2. **Configurar Projeto**:
   - **Project Name**: `precifica-plus`
   - **Framework Preset**: Vite (detectado automaticamente)
   - **Root Directory**: `./` (padrão)
   - **Build Command**: `npm run build` (padrão)
   - **Output Directory**: `dist` (padrão)
   - **Install Command**: `npm install` (padrão)

3. **Configurar Variáveis de Ambiente**:
   - Clique em **"Environment Variables"**
   - Adicione as seguintes variáveis:

   ```env
   # Supabase (OBRIGATÓRIO)
   VITE_SUPABASE_URL=https://seu-projeto.supabase.co
   VITE_SUPABASE_ANON_KEY=sua-chave-anon-aqui
   
   # App Config
   VITE_APP_ENV=production
   VITE_APP_VERSION=1.0.0
   
   # Analytics (OPCIONAL)
   VITE_GA_MEASUREMENT_ID=G-XXXXXXXXXX
   
   # OpenAI (OPCIONAL - apenas se usar IA)
   VITE_OPENAI_API_KEY=sk-sua-chave-openai
   ```

4. **Deploy**:
   - Clique em **"Deploy"**
   - Aguarde o build completar (2-5 minutos)

#### Opção B: Via CLI

```bash
# Instalar Vercel CLI
npm i -g vercel

# Login no Vercel
vercel login

# Deploy
vercel --prod

# Configurar variáveis de ambiente
vercel env add VITE_SUPABASE_URL
vercel env add VITE_SUPABASE_ANON_KEY
# ... adicione outras variáveis

# Redeploy com as novas variáveis
vercel --prod
```

### 4. 🌐 Configurar Domínio Personalizado (Opcional)

1. **No Dashboard do Vercel**:
   - Vá em **Settings > Domains**
   - Clique em **"Add"**
   - Digite seu domínio: `precifica.app`

2. **Configurar DNS**:
   ```dns
   # Para domínio raiz
   A Record: @ -> 76.76.19.61
   
   # Para subdomínio
   CNAME: app -> cname.vercel-dns.com
   ```

3. **Atualizar Supabase**:
   - Volte ao Supabase > Authentication > Settings
   - Atualize **Site URL** para `https://precifica.app`
   - Atualize **Redirect URLs**

### 5. ✅ Verificação Pós-Deploy

#### 5.1 Checklist Técnico

- [ ] **Site carrega**: Acesse sua URL e verifique se carrega
- [ ] **Autenticação**: Teste login/logout
- [ ] **Calculadora**: Teste as funcionalidades principais
- [ ] **Responsivo**: Teste em mobile
- [ ] **Performance**: Use Lighthouse para verificar scores
- [ ] **Console**: Verifique se não há erros no console

#### 5.2 Testes de Funcionalidade

```bash
# Teste local do build de produção
npm run build
npm run preview

# Acesse http://localhost:4173 e teste:
# - Navegação
# - Autenticação
# - Calculadora
# - Responsividade
```

#### 5.3 Monitoramento

1. **Vercel Analytics**:
   - Ative no dashboard: Settings > Analytics
   - Monitore Core Web Vitals

2. **Supabase Monitoring**:
   - Dashboard > Logs
   - Monitore queries e erros

## 🔧 Configurações Avançadas

### Headers de Segurança

O arquivo `vercel.json` já inclui headers de segurança:

```json
{
  "headers": [
    {
      "source": "/(.*)",
      "headers": [
        {
          "key": "X-Frame-Options",
          "value": "DENY"
        },
        {
          "key": "X-Content-Type-Options",
          "value": "nosniff"
        }
      ]
    }
  ]
}
```

### Redirects e Rewrites

Para SPA (Single Page Application):

```json
{
  "rewrites": [
    {
      "source": "/(.*)",
      "destination": "/index.html"
    }
  ]
}
```

### Cache Optimization

```json
{
  "headers": [
    {
      "source": "/assets/(.*)",
      "headers": [
        {
          "key": "Cache-Control",
          "value": "public, max-age=31536000, immutable"
        }
      ]
    }
  ]
}
```

## 🚨 Troubleshooting

### Problemas Comuns

#### 1. Build Failure

```bash
# Erro: "Module not found"
# Solução: Verificar imports e dependências
npm install
npm run build

# Erro: "Out of memory"
# Solução: Aumentar memória do Node
export NODE_OPTIONS="--max-old-space-size=4096"
npm run build
```

#### 2. Environment Variables

```bash
# Verificar se variáveis estão sendo carregadas
console.log('Supabase URL:', import.meta.env.VITE_SUPABASE_URL);

# Lembrar: variáveis devem começar com VITE_
# ❌ SUPABASE_URL
# ✅ VITE_SUPABASE_URL
```

#### 3. Supabase Connection

```typescript
// Testar conexão
const testConnection = async () => {
  try {
    const { data, error } = await supabase
      .from('user_profiles')
      .select('count');
    
    if (error) throw error;
    console.log('✅ Supabase conectado');
  } catch (error) {
    console.error('❌ Erro Supabase:', error);
  }
};
```

#### 4. 404 em Refresh

```json
// Verificar se vercel.json tem rewrites
{
  "rewrites": [
    { "source": "/(.*)", "destination": "/index.html" }
  ]
}
```

### Logs e Debug

```bash
# Ver logs do Vercel
vercel logs https://seu-projeto.vercel.app

# Ver logs em tempo real
vercel logs --follow

# Ver logs de uma função específica
vercel logs --function=api/hello
```

## 📊 Otimização de Performance

### Bundle Analysis

```bash
# Analisar tamanho do bundle
npm run build
npx vite-bundle-analyzer dist
```

### Core Web Vitals

```bash
# Lighthouse audit
npx lighthouse https://seu-site.vercel.app --view

# Metas recomendadas:
# - LCP < 2.5s
# - FID < 100ms
# - CLS < 0.1
```

### Lazy Loading

```typescript
// Componentes já configurados com lazy loading
const LazyComponent = lazy(() => import('./Component'));

// Imagens com lazy loading
<img loading="lazy" src="..." alt="..." />
```

## 🔄 CI/CD Automático

### GitHub Actions (Opcional)

```yaml
# .github/workflows/deploy.yml
name: Deploy to Vercel

on:
  push:
    branches: [main]

jobs:
  deploy:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      - uses: actions/setup-node@v3
        with:
          node-version: 18
      - run: npm ci
      - run: npm run build
      - run: npm test
```

### Auto-Deploy

O Vercel já faz deploy automático quando você:
- Faz push para a branch principal
- Merge um Pull Request
- Faz commit direto no repositório

## 📞 Suporte

### Recursos Úteis

- 📖 [Documentação Vercel](https://vercel.com/docs)
- 📖 [Documentação Supabase](https://supabase.com/docs)
- 🐛 [GitHub Issues](https://github.com/seu-repo/issues)
- 💬 [Discord da Comunidade](https://discord.gg/supabase)

### Contato

- 📧 Email: suporte@precifica.app
- 💬 Discord: [Link do servidor]
- 🐛 Issues: [GitHub Issues]

---

## ✅ Checklist Final

### Antes do Deploy
- [ ] Código commitado e pushed
- [ ] Build local funciona
- [ ] Testes passam
- [ ] Variáveis de ambiente configuradas
- [ ] Supabase configurado

### Após o Deploy
- [ ] Site carrega corretamente
- [ ] Funcionalidades principais funcionam
- [ ] Mobile responsivo
- [ ] Performance OK (Lighthouse > 90)
- [ ] Sem erros no console
- [ ] Analytics configurado
- [ ] Monitoramento ativo

**🎉 Parabéns! Seu Precifica+ está no ar! 🚀**

---

*Última atualização: Janeiro 2025*