#!/usr/bin/env pwsh

<#
.SYNOPSIS
    Script para validar variáveis de ambiente

.DESCRIPTION
    Este script verifica se todas as variáveis de ambiente necessárias
    estão configuradas corretamente para o ambiente especificado.

.PARAMETER Environment
    Ambiente a validar (local, staging, production)

.PARAMETER Fix
    Tentar corrigir problemas automaticamente

.EXAMPLE
    .\validate-env.ps1 -Environment production
    .\validate-env.ps1 -Environment local -Fix
#>

param(
    [Parameter(Mandatory=$true)]
    [ValidateSet("local", "staging", "production")]
    [string]$Environment,
    
    [Parameter()]
    [switch]$Fix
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

# Variáveis obrigatórias por ambiente
$RequiredVars = @{
    "local" = @(
        @{ Name = "VITE_SUPABASE_URL"; Expected = "http://localhost:54321" },
        @{ Name = "VITE_SUPABASE_ANON_KEY"; Pattern = "^eyJ" },
        @{ Name = "VITE_APP_URL"; Expected = "http://localhost:3000" }
    )
    "staging" = @(
        @{ Name = "VITE_SUPABASE_URL"; Pattern = "https://.*\.supabase\.co" },
        @{ Name = "VITE_SUPABASE_ANON_KEY"; Pattern = "^eyJ" },
        @{ Name = "VITE_APP_URL"; Pattern = "https://.*-staging\." },
        @{ Name = "VITE_GEMINI_API_KEY"; Pattern = "^AIza" },
        @{ Name = "VITE_STRIPE_PUBLISHABLE_KEY"; Pattern = "^pk_test_" }
    )
    "production" = @(
        @{ Name = "VITE_SUPABASE_URL"; Expected = "https://yiornerygxhwfchnqslq.supabase.co" },
        @{ Name = "VITE_SUPABASE_ANON_KEY"; Pattern = "^eyJ" },
        @{ Name = "VITE_APP_URL"; Pattern = "https://[^-]*\.(com|app)" },
        @{ Name = "VITE_APP_NAME"; Expected = "Azuria" },
        @{ Name = "VITE_APP_VERSION"; Pattern = "^\d+\.\d+\.\d+" },
        @{ Name = "VITE_GEMINI_API_KEY"; Pattern = "^AIza" },
        @{ Name = "VITE_STRIPE_PUBLISHABLE_KEY"; Pattern = "^pk_live_" }
    )
}

# Variáveis opcionais
$OptionalVars = @(
    "VITE_GA_MEASUREMENT_ID",
    "VITE_HOTJAR_ID",
    "VITE_SENTRY_DSN"
)

function Get-EnvFile {
    param([string]$Environment)
    
    $envFiles = @{
        "local" = ".env.local"
        "staging" = ".env.staging"
        "production" = ".env.production"
    }
    
    return $envFiles[$Environment]
}

function Read-EnvFile {
    param([string]$FilePath)
    
    $envVars = @{}
    
    if (Test-Path $FilePath) {
        Get-Content $FilePath | ForEach-Object {
            if ($_ -match '^([^#][^=]+)=(.*)$') {
                $envVars[$matches[1]] = $matches[2]
            }
        }
    }
    
    return $envVars
}

function Test-Variable {
    param(
        [hashtable]$VarConfig,
        [hashtable]$EnvVars
    )
    
    $name = $VarConfig.Name
    $value = $EnvVars[$name]
    
    if (-not $value) {
        return @{ Status = "Missing"; Message = "Variável não definida" }
    }
    
    if ($VarConfig.Expected) {
        if ($value -ne $VarConfig.Expected) {
            return @{ Status = "Invalid"; Message = "Valor esperado: $($VarConfig.Expected)" }
        }
    }
    
    if ($VarConfig.Pattern) {
        if ($value -notmatch $VarConfig.Pattern) {
            return @{ Status = "Invalid"; Message = "Formato inválido (padrão: $($VarConfig.Pattern))" }
        }
    }
    
    return @{ Status = "Valid"; Message = "OK" }
}

function Show-ValidationResults {
    param(
        [array]$Results,
        [string]$Type = "Obrigatórias"
    )
    
    Write-ColorOutput "\n📋 Variáveis $Type:" $Blue
    Write-ColorOutput "$('=' * 50)" $Blue
    
    foreach ($result in $Results) {
        $icon = switch ($result.Status) {
            "Valid" { "✅" }
            "Missing" { "❌" }
            "Invalid" { "⚠️" }
            "Optional" { "ℹ️" }
        }
        
        $color = switch ($result.Status) {
            "Valid" { $Green }
            "Missing" { $Red }
            "Invalid" { $Yellow }
            "Optional" { $Blue }
        }
        
        Write-ColorOutput "$icon $($result.Name.PadRight(30)) $($result.Message)" $color
    }
}

function Create-EnvTemplate {
    param(
        [string]$Environment,
        [string]$FilePath
    )
    
    Write-ColorOutput "📝 Criando template para $Environment..." $Yellow
    
    $template = @"
# Configuração para $Environment
# Gerado automaticamente em $(Get-Date)

# Supabase
VITE_SUPABASE_URL=
VITE_SUPABASE_ANON_KEY=

# Aplicação
VITE_APP_URL=
VITE_APP_NAME=Azuria
VITE_APP_VERSION=1.0.0

# APIs Externas
VITE_GEMINI_API_KEY=
VITE_STRIPE_PUBLISHABLE_KEY=

# Analytics (Opcional)
# VITE_GA_MEASUREMENT_ID=
# VITE_HOTJAR_ID=
# VITE_SENTRY_DSN=
"@
    
    Set-Content -Path $FilePath -Value $template -Encoding UTF8
    Write-ColorOutput "✅ Template criado: $FilePath" $Green
}

function Main {
    Write-ColorOutput "🔍 VALIDADOR DE VARIÁVEIS DE AMBIENTE" $Blue
    Write-ColorOutput "====================================" $Blue
    Write-ColorOutput "Ambiente: $Environment" $Yellow
    
    $envFile = Get-EnvFile -Environment $Environment
    $envPath = Join-Path $PWD $envFile
    
    Write-ColorOutput "\n📁 Arquivo: $envFile" $Blue
    
    if (-not (Test-Path $envPath)) {
        Write-ColorOutput "❌ Arquivo $envFile não encontrado" $Red
        
        if ($Fix) {
            Create-EnvTemplate -Environment $Environment -FilePath $envPath
            Write-ColorOutput "\n⚠️ Configure as variáveis no arquivo criado e execute novamente" $Yellow
            return
        } else {
            Write-ColorOutput "💡 Use -Fix para criar um template" $Yellow
            return
        }
    }
    
    $envVars = Read-EnvFile -FilePath $envPath
    $requiredVars = $RequiredVars[$Environment]
    
    # Validar variáveis obrigatórias
    $results = @()
    $errors = 0
    $warnings = 0
    
    foreach ($varConfig in $requiredVars) {
        $test = Test-Variable -VarConfig $varConfig -EnvVars $envVars
        $results += @{
            Name = $varConfig.Name
            Status = $test.Status
            Message = $test.Message
        }
        
        if ($test.Status -eq "Missing") { $errors++ }
        if ($test.Status -eq "Invalid") { $warnings++ }
    }
    
    Show-ValidationResults -Results $results -Type "Obrigatórias"
    
    # Validar variáveis opcionais
    $optionalResults = @()
    foreach ($varName in $OptionalVars) {
        $value = $envVars[$varName]
        $status = if ($value) { "Valid" } else { "Optional" }
        $message = if ($value) { "Configurada" } else { "Não configurada (opcional)" }
        
        $optionalResults += @{
            Name = $varName
            Status = $status
            Message = $message
        }
    }
    
    Show-ValidationResults -Results $optionalResults -Type "Opcionais"
    
    # Resumo
    Write-ColorOutput "\n📊 RESUMO:" $Blue
    Write-ColorOutput "=========" $Blue
    
    $total = $requiredVars.Count
    $valid = $total - $errors - $warnings
    
    Write-ColorOutput "✅ Válidas: $valid/$total" $Green
    if ($warnings -gt 0) {
        Write-ColorOutput "⚠️ Inválidas: $warnings" $Yellow
    }
    if ($errors -gt 0) {
        Write-ColorOutput "❌ Ausentes: $errors" $Red
    }
    
    # Status final
    if ($errors -eq 0 -and $warnings -eq 0) {
        Write-ColorOutput "\n🎉 Todas as variáveis estão configuradas corretamente!" $Green
        exit 0
    } elseif ($errors -eq 0) {
        Write-ColorOutput "\n⚠️ Algumas variáveis precisam de correção" $Yellow
        exit 1
    } else {
        Write-ColorOutput "\n❌ Variáveis obrigatórias estão ausentes" $Red
        exit 2
    }
}

# Executar script principal
Main