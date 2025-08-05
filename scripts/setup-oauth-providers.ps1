#!/usr/bin/env pwsh

<#
.SYNOPSIS
    Script para configurar provedores OAuth no Supabase

.DESCRIPTION
    Este script ajuda a configurar provedores de autenticação OAuth (Google, GitHub)
    no Supabase e valida as configurações.

.PARAMETER Provider
    Provedor OAuth a configurar (google, github, all)

.PARAMETER Environment
    Ambiente (local, production)

.PARAMETER Validate
    Apenas validar configurações existentes

.EXAMPLE
    .\setup-oauth-providers.ps1 -Provider google -Environment production
    .\setup-oauth-providers.ps1 -Provider all -Environment local
    .\setup-oauth-providers.ps1 -Validate
#>

param(
    [Parameter()]
    [ValidateSet("google", "github", "all")]
    [string]$Provider = "all",
    
    [Parameter()]
    [ValidateSet("local", "production")]
    [string]$Environment = "local",
    
    [Parameter()]
    [switch]$Validate
)

# Cores para output
$Red = "\033[31m"
$Green = "\033[32m"
$Yellow = "\033[33m"
$Blue = "\033[34m"
$Reset = "\033[0m"

function Write-ColorOutput {
    param(
        [string]$Message,
        [string]$Color = $Reset
    )
    Write-Host "${Color}${Message}${Reset}"
}

function Test-SupabaseCLI {
    Write-ColorOutput "🔍 Verificando Supabase CLI..." $Blue
    
    try {
        $version = supabase --version 2>$null
        if ($LASTEXITCODE -eq 0) {
            Write-ColorOutput "✅ Supabase CLI encontrado: $version" $Green
            return $true
        }
    }
    catch {
        # Comando não encontrado
    }
    
    Write-ColorOutput "❌ Supabase CLI não encontrado" $Red
    Write-ColorOutput "📥 Instale com: npm install -g supabase" $Yellow
    return $false
}

function Get-ProjectInfo {
    Write-ColorOutput "📋 Obtendo informações do projeto..." $Blue
    
    try {
        $status = supabase status 2>$null
        if ($LASTEXITCODE -eq 0) {
            Write-ColorOutput "✅ Projeto Supabase ativo" $Green
            return $true
        }
    }
    catch {
        # Erro ao obter status
    }
    
    Write-ColorOutput "❌ Projeto Supabase não encontrado ou não iniciado" $Red
    Write-ColorOutput "🚀 Inicie com: supabase start" $Yellow
    return $false
}

function Show-GoogleSetupInstructions {
    Write-ColorOutput "\n🔧 CONFIGURAÇÃO DO GOOGLE OAUTH" $Blue
    Write-ColorOutput "================================" $Blue
    
    Write-ColorOutput "\n1. Acesse Google Cloud Console:" $Yellow
    Write-ColorOutput "   https://console.cloud.google.com"
    
    Write-ColorOutput "\n2. Crie/Selecione um projeto"
    
    Write-ColorOutput "\n3. Habilite Google+ API:" $Yellow
    Write-ColorOutput "   APIs & Services > Library > Google+ API > Enable"
    
    Write-ColorOutput "\n4. Configure OAuth Consent Screen:" $Yellow
    Write-ColorOutput "   - User Type: External"
    Write-ColorOutput "   - App name: Azuria"
    Write-ColorOutput "   - Scopes: email, profile, openid"
    
    Write-ColorOutput "\n5. Crie Credenciais OAuth 2.0:" $Yellow
    Write-ColorOutput "   - Application type: Web application"
    Write-ColorOutput "   - Name: Azuria Auth"
    
    if ($Environment -eq "local") {
        Write-ColorOutput "\n   📍 URLs para DESENVOLVIMENTO:" $Green
        Write-ColorOutput "   Authorized JavaScript origins:"
        Write-ColorOutput "   - http://localhost:3000"
        Write-ColorOutput "   - http://127.0.0.1:3000"
        Write-ColorOutput "\n   Authorized redirect URIs:"
        Write-ColorOutput "   - http://localhost:54321/auth/v1/callback"
    } else {
        Write-ColorOutput "\n   📍 URLs para PRODUÇÃO:" $Green
        Write-ColorOutput "   Authorized JavaScript origins:"
        Write-ColorOutput "   - https://seu-dominio.com"
        Write-ColorOutput "   - https://www.seu-dominio.com"
        Write-ColorOutput "\n   Authorized redirect URIs:"
        Write-ColorOutput "   - https://yiornerygxhwfchnqslq.supabase.co/auth/v1/callback"
    }
    
    Write-ColorOutput "\n6. Configure no Supabase Dashboard:" $Yellow
    Write-ColorOutput "   Authentication > Providers > Google"
    Write-ColorOutput "   - Enable Google provider: ✅"
    Write-ColorOutput "   - Cole Client ID e Client Secret"
}

function Show-GitHubSetupInstructions {
    Write-ColorOutput "\n🔧 CONFIGURAÇÃO DO GITHUB OAUTH" $Blue
    Write-ColorOutput "=================================" $Blue
    
    Write-ColorOutput "\n1. Acesse GitHub Settings:" $Yellow
    Write-ColorOutput "   https://github.com/settings/developers"
    
    Write-ColorOutput "\n2. Clique em 'New OAuth App'"
    
    Write-ColorOutput "\n3. Configure a OAuth App:" $Yellow
    Write-ColorOutput "   - Application name: Azuria"
    
    if ($Environment -eq "local") {
        Write-ColorOutput "\n   📍 URLs para DESENVOLVIMENTO:" $Green
        Write-ColorOutput "   - Homepage URL: http://localhost:3000"
        Write-ColorOutput "   - Authorization callback URL: http://localhost:54321/auth/v1/callback"
    } else {
        Write-ColorOutput "\n   📍 URLs para PRODUÇÃO:" $Green
        Write-ColorOutput "   - Homepage URL: https://seu-dominio.com"
        Write-ColorOutput "   - Authorization callback URL: https://yiornerygxhwfchnqslq.supabase.co/auth/v1/callback"
    }
    
    Write-ColorOutput "\n4. Configure no Supabase Dashboard:" $Yellow
    Write-ColorOutput "   Authentication > Providers > GitHub"
    Write-ColorOutput "   - Enable GitHub provider: ✅"
    Write-ColorOutput "   - Cole Client ID e Client Secret"
}

function Show-SupabaseConfiguration {
    Write-ColorOutput "\n🔧 CONFIGURAÇÃO NO SUPABASE" $Blue
    Write-ColorOutput "============================" $Blue
    
    Write-ColorOutput "\n1. Acesse Supabase Dashboard:" $Yellow
    Write-ColorOutput "   https://supabase.com/dashboard"
    
    Write-ColorOutput "\n2. Selecione seu projeto: yiornerygxhwfchnqslq"
    
    Write-ColorOutput "\n3. Configure URLs de Redirecionamento:" $Yellow
    Write-ColorOutput "   Authentication > URL Configuration"
    
    if ($Environment -eq "local") {
        Write-ColorOutput "\n   📍 DESENVOLVIMENTO:" $Green
        Write-ColorOutput "   Site URL: http://localhost:3000"
        Write-ColorOutput "   Redirect URLs:"
        Write-ColorOutput "   - http://localhost:3000/**"
        Write-ColorOutput "   - http://127.0.0.1:3000/**"
    } else {
        Write-ColorOutput "\n   📍 PRODUÇÃO:" $Green
        Write-ColorOutput "   Site URL: https://seu-dominio.com"
        Write-ColorOutput "   Redirect URLs:"
        Write-ColorOutput "   - https://seu-dominio.com/**"
        Write-ColorOutput "   - https://www.seu-dominio.com/**"
        Write-ColorOutput "   - https://precifica.app/**"
        Write-ColorOutput "   - https://lovable.dev/**"
    }
}

function Test-OAuthConfiguration {
    Write-ColorOutput "\n🧪 TESTANDO CONFIGURAÇÃO OAUTH" $Blue
    Write-ColorOutput "===============================" $Blue
    
    # Verificar se os provedores estão configurados
    Write-ColorOutput "\n📋 Checklist de Validação:" $Yellow
    
    $checks = @(
        "Google OAuth configurado no Google Cloud Console",
        "GitHub OAuth configurado no GitHub",
        "Provedores habilitados no Supabase Dashboard",
        "URLs de redirecionamento configuradas",
        "Variáveis de ambiente definidas",
        "Componente SocialLogin implementado",
        "Página AuthCallback criada",
        "Rotas de callback configuradas"
    )
    
    foreach ($check in $checks) {
        Write-ColorOutput "   ⏳ $check" $Yellow
    }
    
    Write-ColorOutput "\n💡 Para testar:" $Green
    Write-ColorOutput "   1. Inicie o projeto: npm run dev"
    Write-ColorOutput "   2. Acesse: http://localhost:3000/login"
    Write-ColorOutput "   3. Clique nos botões Google/GitHub"
    Write-ColorOutput "   4. Verifique se o redirecionamento funciona"
}

function Show-EnvironmentVariables {
    Write-ColorOutput "\n🔧 VARIÁVEIS DE AMBIENTE" $Blue
    Write-ColorOutput "=========================" $Blue
    
    if ($Environment -eq "local") {
        Write-ColorOutput "\n📁 .env.local:" $Yellow
        Write-ColorOutput "VITE_SUPABASE_URL=http://localhost:54321"
        Write-ColorOutput "VITE_SUPABASE_ANON_KEY=sua_anon_key_local"
        Write-ColorOutput "VITE_APP_URL=http://localhost:3000"
    } else {
        Write-ColorOutput "\n📁 .env.production:" $Yellow
        Write-ColorOutput "VITE_SUPABASE_URL=https://yiornerygxhwfchnqslq.supabase.co"
        Write-ColorOutput "VITE_SUPABASE_ANON_KEY=sua_anon_key_producao"
        Write-ColorOutput "VITE_APP_URL=https://seu-dominio.com"
    }
}

function Main {
    Write-ColorOutput "🔐 CONFIGURADOR DE PROVEDORES OAUTH - SUPABASE" $Blue
    Write-ColorOutput "===============================================" $Blue
    Write-ColorOutput "Provider: $Provider | Environment: $Environment" $Yellow
    
    # Verificações iniciais
    if (-not (Test-SupabaseCLI)) {
        return
    }
    
    if ($Environment -eq "local" -and -not (Get-ProjectInfo)) {
        return
    }
    
    if ($Validate) {
        Test-OAuthConfiguration
        return
    }
    
    # Mostrar instruções baseadas no provedor
    switch ($Provider) {
        "google" {
            Show-GoogleSetupInstructions
        }
        "github" {
            Show-GitHubSetupInstructions
        }
        "all" {
            Show-GoogleSetupInstructions
            Show-GitHubSetupInstructions
        }
    }
    
    # Configurações gerais
    Show-SupabaseConfiguration
    Show-EnvironmentVariables
    
    Write-ColorOutput "\n✅ PRÓXIMOS PASSOS:" $Green
    Write-ColorOutput "1. Siga as instruções acima para configurar os provedores"
    Write-ColorOutput "2. Configure as variáveis de ambiente"
    Write-ColorOutput "3. Execute: .\setup-oauth-providers.ps1 -Validate"
    Write-ColorOutput "4. Teste o login social na aplicação"
    
    Write-ColorOutput "\n📚 Documentação completa:" $Blue
    Write-ColorOutput "   SUPABASE_AUTH_PROVIDERS_GUIDE.md"
}

# Executar script principal
Main