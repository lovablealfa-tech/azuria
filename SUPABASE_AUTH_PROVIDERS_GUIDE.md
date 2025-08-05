# 🔐 Guia de Configuração de Provedores de Autenticação - Supabase

Este guia detalha como configurar provedores OAuth (Google, GitHub, etc.) e ajustar URLs de redirecionamento para produção no Supabase.

## 📋 Índice

1. [Pré-requisitos](#pré-requisitos)
2. [Configuração do Google OAuth](#configuração-do-google-oauth)
3. [Configuração do GitHub OAuth](#configuração-do-github-oauth)
4. [Configuração de URLs de Redirecionamento](#configuração-de-urls-de-redirecionamento)
5. [Implementação no Frontend](#implementação-no-frontend)
6. [Configuração de Produção](#configuração-de-produção)
7. [Testes e Validação](#testes-e-validação)
8. [Troubleshooting](#troubleshooting)

## 🚀 Pré-requisitos

- Projeto Supabase configurado
- Domínio de produção definido
- Acesso ao dashboard do Supabase
- Contas Google Cloud Console e GitHub (para OAuth)

## 🔧 Configuração do Google OAuth

### 1. Google Cloud Console

1. **Acesse o Google Cloud Console**:
   - Vá para [console.cloud.google.com](https://console.cloud.google.com)
   - Crie um novo projeto ou selecione um existente

2. **Habilite a Google+ API**:
   ```bash
   # No Cloud Console
   APIs & Services > Library > Google+ API > Enable
   ```

3. **Configure OAuth Consent Screen**:
   ```
   APIs & Services > OAuth consent screen
   
   User Type: External
   App name: Azuria
   User support email: seu@email.com
   Developer contact: seu@email.com
   
   Scopes:
   - email
   - profile
   - openid
   ```

4. **Crie Credenciais OAuth 2.0**:
   ```
   APIs & Services > Credentials > Create Credentials > OAuth 2.0 Client ID
   
   Application type: Web application
   Name: Azuria Auth
   
   Authorized JavaScript origins:
   - http://localhost:3000 (desenvolvimento)
   - https://seu-dominio.com (produção)
   
   Authorized redirect URIs:
   - https://yiornerygxhwfchnqslq.supabase.co/auth/v1/callback
   - http://localhost:54321/auth/v1/callback (local)
   ```

5. **Salve as Credenciais**:
   ```
   Client ID: 123456789-abcdef.apps.googleusercontent.com
   Client Secret: GOCSPX-abcdef123456
   ```

### 2. Configuração no Supabase

1. **Acesse o Dashboard do Supabase**:
   - Vá para [supabase.com/dashboard](https://supabase.com/dashboard)
   - Selecione seu projeto

2. **Configure Google Provider**:
   ```
   Authentication > Providers > Google
   
   Enable Google provider: ✅
   Client ID: [Cole o Client ID do Google]
   Client Secret: [Cole o Client Secret do Google]
   
   Redirect URL (para referência):
   https://yiornerygxhwfchnqslq.supabase.co/auth/v1/callback
   ```

## 🐙 Configuração do GitHub OAuth

### 1. GitHub OAuth App

1. **Acesse GitHub Settings**:
   - Vá para [github.com/settings/developers](https://github.com/settings/developers)
   - Clique em "New OAuth App"

2. **Configure a OAuth App**:
   ```
   Application name: Azuria
   Homepage URL: https://seu-dominio.com
   Application description: Sistema de precificação inteligente
   
   Authorization callback URL:
   https://yiornerygxhwfchnqslq.supabase.co/auth/v1/callback
   ```

3. **Salve as Credenciais**:
   ```
   Client ID: Iv1.abcdef123456
   Client Secret: abcdef123456789
   ```

### 2. Configuração no Supabase

```
Authentication > Providers > GitHub

Enable GitHub provider: ✅
Client ID: [Cole o Client ID do GitHub]
Client Secret: [Cole o Client Secret do GitHub]
```

## 🌐 Configuração de URLs de Redirecionamento

### 1. Atualizar config.toml

```toml
# supabase/config.toml
[auth]
enabled = true
site_url = "https://seu-dominio.com"  # URL de produção
additional_redirect_urls = [
  "http://localhost:3000",              # Desenvolvimento
  "https://lovable.dev",                # Preview Lovable
  "https://seu-dominio.com",            # Produção
  "https://www.seu-dominio.com"         # Produção com www
]
jwt_expiry = 3600
enable_signup = true
enable_email_confirmations = true
```

### 2. Configurar no Dashboard

```
Authentication > URL Configuration

Site URL: https://seu-dominio.com

Redirect URLs:
- http://localhost:3000/**
- https://lovable.dev/**
- https://seu-dominio.com/**
- https://www.seu-dominio.com/**
```

## 💻 Implementação no Frontend

### 1. Instalar Dependências

```bash
npm install @supabase/supabase-js
```

### 2. Configurar Cliente Supabase

```typescript
// src/integrations/supabase/client.ts
import { createClient } from '@supabase/supabase-js'

const supabaseUrl = import.meta.env.VITE_SUPABASE_URL
const supabaseAnonKey = import.meta.env.VITE_SUPABASE_ANON_KEY

export const supabase = createClient(supabaseUrl, supabaseAnonKey, {
  auth: {
    autoRefreshToken: true,
    persistSession: true,
    detectSessionInUrl: true,
    flowType: 'pkce'
  }
})
```

### 3. Implementar Login Social

```typescript
// src/hooks/auth/useAuthMethods.ts
import { supabase } from '@/integrations/supabase/client'

export const useAuthMethods = () => {
  // Login com Google
  const loginWithGoogle = async () => {
    try {
      const { data, error } = await supabase.auth.signInWithOAuth({
        provider: 'google',
        options: {
          redirectTo: `${window.location.origin}/auth/callback`,
          queryParams: {
            access_type: 'offline',
            prompt: 'consent',
          },
        },
      })
      
      if (error) throw error
      return data
    } catch (error) {
      console.error('Erro no login com Google:', error)
      throw error
    }
  }

  // Login com GitHub
  const loginWithGitHub = async () => {
    try {
      const { data, error } = await supabase.auth.signInWithOAuth({
        provider: 'github',
        options: {
          redirectTo: `${window.location.origin}/auth/callback`,
        },
      })
      
      if (error) throw error
      return data
    } catch (error) {
      console.error('Erro no login com GitHub:', error)
      throw error
    }
  }

  return {
    loginWithGoogle,
    loginWithGitHub,
  }
}
```

### 4. Componente de Login Social

```tsx
// src/components/auth/SocialLogin.tsx
import { Button } from '@/components/ui/button'
import { useAuthMethods } from '@/hooks/auth/useAuthMethods'
import { useToast } from '@/hooks/use-toast'
import { FaGoogle, FaGithub } from 'react-icons/fa'

export const SocialLogin = () => {
  const { loginWithGoogle, loginWithGitHub } = useAuthMethods()
  const { toast } = useToast()

  const handleGoogleLogin = async () => {
    try {
      await loginWithGoogle()
    } catch (error) {
      toast({
        title: 'Erro no login',
        description: 'Não foi possível fazer login com Google',
        variant: 'destructive',
      })
    }
  }

  const handleGitHubLogin = async () => {
    try {
      await loginWithGitHub()
    } catch (error) {
      toast({
        title: 'Erro no login',
        description: 'Não foi possível fazer login com GitHub',
        variant: 'destructive',
      })
    }
  }

  return (
    <div className="space-y-3">
      <div className="relative">
        <div className="absolute inset-0 flex items-center">
          <span className="w-full border-t" />
        </div>
        <div className="relative flex justify-center text-xs uppercase">
          <span className="bg-background px-2 text-muted-foreground">
            Ou continue com
          </span>
        </div>
      </div>
      
      <div className="grid grid-cols-2 gap-3">
        <Button
          variant="outline"
          onClick={handleGoogleLogin}
          className="w-full"
        >
          <FaGoogle className="mr-2 h-4 w-4" />
          Google
        </Button>
        
        <Button
          variant="outline"
          onClick={handleGitHubLogin}
          className="w-full"
        >
          <FaGithub className="mr-2 h-4 w-4" />
          GitHub
        </Button>
      </div>
    </div>
  )
}
```

### 5. Página de Callback

```tsx
// src/pages/AuthCallback.tsx
import { useEffect } from 'react'
import { useNavigate } from 'react-router-dom'
import { supabase } from '@/integrations/supabase/client'
import { Loader2 } from 'lucide-react'

export default function AuthCallback() {
  const navigate = useNavigate()

  useEffect(() => {
    const handleAuthCallback = async () => {
      try {
        const { data, error } = await supabase.auth.getSession()
        
        if (error) {
          console.error('Erro na autenticação:', error)
          navigate('/login?error=auth_error')
          return
        }

        if (data.session) {
          // Usuário autenticado com sucesso
          navigate('/calculadora-simples')
        } else {
          // Sem sessão, redirecionar para login
          navigate('/login')
        }
      } catch (error) {
        console.error('Erro no callback:', error)
        navigate('/login?error=callback_error')
      }
    }

    handleAuthCallback()
  }, [navigate])

  return (
    <div className="min-h-screen flex items-center justify-center">
      <div className="text-center">
        <Loader2 className="h-8 w-8 animate-spin mx-auto mb-4" />
        <p>Finalizando autenticação...</p>
      </div>
    </div>
  )
}
```

## 🚀 Configuração de Produção

### 1. Variáveis de Ambiente

```env
# .env.production
VITE_SUPABASE_URL=https://yiornerygxhwfchnqslq.supabase.co
VITE_SUPABASE_ANON_KEY=sua_anon_key_de_producao
VITE_APP_URL=https://seu-dominio.com
```

### 2. Configurar Domínio no Supabase

```
Settings > API

Project URL: https://yiornerygxhwfchnqslq.supabase.co
API URL: https://yiornerygxhwfchnqslq.supabase.co/rest/v1/
Auth URL: https://yiornerygxhwfchnqslq.supabase.co/auth/v1/
```

### 3. Atualizar Provedores OAuth

**Google Cloud Console:**
```
Authorized JavaScript origins:
+ https://seu-dominio.com
+ https://www.seu-dominio.com

Authorized redirect URIs:
+ https://yiornerygxhwfchnqslq.supabase.co/auth/v1/callback
```

**GitHub OAuth App:**
```
Homepage URL: https://seu-dominio.com
Authorization callback URL: https://yiornerygxhwfchnqslq.supabase.co/auth/v1/callback
```

## ✅ Testes e Validação

### 1. Script de Teste

```typescript
// scripts/test-auth-providers.ts
import { supabase } from '../src/integrations/supabase/client'

const testAuthProviders = async () => {
  console.log('🧪 Testando provedores de autenticação...')
  
  // Testar configuração do Google
  try {
    const { data: googleData, error: googleError } = await supabase.auth.signInWithOAuth({
      provider: 'google',
      options: { redirectTo: 'http://localhost:3000/auth/callback' }
    })
    
    if (googleError) {
      console.error('❌ Google OAuth não configurado:', googleError.message)
    } else {
      console.log('✅ Google OAuth configurado corretamente')
    }
  } catch (error) {
    console.error('❌ Erro ao testar Google OAuth:', error)
  }
  
  // Testar configuração do GitHub
  try {
    const { data: githubData, error: githubError } = await supabase.auth.signInWithOAuth({
      provider: 'github',
      options: { redirectTo: 'http://localhost:3000/auth/callback' }
    })
    
    if (githubError) {
      console.error('❌ GitHub OAuth não configurado:', githubError.message)
    } else {
      console.log('✅ GitHub OAuth configurado corretamente')
    }
  } catch (error) {
    console.error('❌ Erro ao testar GitHub OAuth:', error)
  }
}

testAuthProviders()
```

### 2. Checklist de Validação

- [ ] Google OAuth configurado no Google Cloud Console
- [ ] GitHub OAuth configurado no GitHub
- [ ] Provedores habilitados no Supabase Dashboard
- [ ] URLs de redirecionamento configuradas
- [ ] Variáveis de ambiente definidas
- [ ] Componente de login social implementado
- [ ] Página de callback criada
- [ ] Testes em desenvolvimento funcionando
- [ ] Testes em produção funcionando

## 🔧 Troubleshooting

### Problemas Comuns

#### 1. "redirect_uri_mismatch"
```
Erro: The redirect URI in the request does not match

Solução:
1. Verifique se a URL de callback está correta nos provedores OAuth
2. Confirme que as URLs estão exatamente iguais (incluindo protocolo)
3. Aguarde alguns minutos para propagação das mudanças
```

#### 2. "invalid_client"
```
Erro: Client authentication failed

Solução:
1. Verifique se Client ID e Client Secret estão corretos
2. Confirme que não há espaços extras nas credenciais
3. Regenere as credenciais se necessário
```

#### 3. "access_denied"
```
Erro: User denied access

Solução:
1. Usuário cancelou o login
2. Verifique se o OAuth Consent Screen está aprovado
3. Confirme que os escopos solicitados são válidos
```

#### 4. Callback não funciona
```
Erro: Página de callback não carrega

Solução:
1. Verifique se a rota /auth/callback existe
2. Confirme que o componente AuthCallback está implementado
3. Verifique se há erros no console do navegador
```

### Logs de Debug

```typescript
// Habilitar logs detalhados
supabase.auth.onAuthStateChange((event, session) => {
  console.log('Auth event:', event)
  console.log('Session:', session)
  
  if (event === 'SIGNED_IN') {
    console.log('✅ Usuário logado:', session?.user)
  }
  
  if (event === 'SIGNED_OUT') {
    console.log('👋 Usuário deslogado')
  }
  
  if (event === 'TOKEN_REFRESHED') {
    console.log('🔄 Token renovado')
  }
})
```

## 📚 Recursos Adicionais

- [Documentação Supabase Auth](https://supabase.com/docs/guides/auth)
- [Google OAuth 2.0](https://developers.google.com/identity/protocols/oauth2)
- [GitHub OAuth Apps](https://docs.github.com/en/developers/apps/building-oauth-apps)
- [Supabase Auth Helpers](https://supabase.com/docs/guides/auth/auth-helpers)

---

**Próximos Passos:**
1. Configure os provedores OAuth seguindo este guia
2. Teste em desenvolvimento
3. Configure URLs de produção
4. Teste em produção
5. Monitore logs de autenticação

**Suporte:**
- 📧 Email: suporte@precifica.app
- 💬 Discord: [Link do Discord]
- 📖 Documentação: [Link da Documentação]