#!/usr/bin/env pwsh

<#
.SYNOPSIS
    Script principal para checklist completo de deploy

.DESCRIPTION
    Este script executa todas as validações necessárias para deploy em produção,
    seguindo o checklist completo: variáveis de ambiente, build, domínios,
    monitoramento e SSL/HTTPS.

.PARAMETER Domain
    Domínio principal da aplicação

.PARAMETER Environment
    Ambiente (staging, production)

.PARAMETER SkipTests
    Pular testes durante validação de build

.PARAMETER SkipBuild
    Pular build (assumir que já foi executado)

.PARAMETER AutoFix
    Tentar corrigir problemas automaticamente

.PARAMETER VerboseOutput
    Output detalhado

.EXAMPLE
    .\deploy-checklist.ps1 -Domain "precifica.app" -Environment production
    .\deploy-checklist.ps1 -Domain "precifica.app" -Environment staging -AutoFix
#>

param(
    [Parameter(Mandatory=$true)]
    [string]$Domain,
    
    [Parameter()]
    [ValidateSet("staging", "production")]
    [string]$Environment = "production",
    
    [Parameter()]
    [switch]$SkipTests,
    
    [Parameter()]
    [switch]$SkipBuild,
    
    [Parameter()]
    [switch]$AutoFix,
    
    [Parameter()]
    [switch]$VerboseOutput
)

# Cores para output
$Red = "\033[31m"
$Green = "\033[32m"
$Yellow = "\033[33m"
$Blue = "\033[34m"
$Cyan = "\033[36m"
$Reset = "\033[0m"

function Write-ColorOutput {
    param(
        [string]$Message,
        [string]$Color = $Reset
    )
    Write-Host "${Color}${Message}${Reset}"
}

function Write-Step {
    param(
        [int]$Step,
        [string]$Title,
        [string]$Description
    )
    
    Write-ColorOutput "\n" $Reset
    Write-ColorOutput "$('=' * 60)" $Cyan
    Write-ColorOutput "[ETAPA ${Step}] ${Title}" $Cyan
    Write-ColorOutput "$('=' * 60)" $Cyan
    Write-ColorOutput "$Description" $Blue
    Write-ColorOutput "" $Reset
}

function Test-ScriptExists {
    param([string]$ScriptPath)
    
    if (-not (Test-Path $ScriptPath)) {
        Write-ColorOutput "[ERRO] Script não encontrado: $ScriptPath" $Red
        return $false
    }
    return $true
}

function Run-ChecklistStep {
    param(
        [string]$ScriptPath,
        [array]$Arguments,
        [string]$StepName
    )
    
    if (-not (Test-ScriptExists -ScriptPath $ScriptPath)) {
        return @{ Success = $false; Message = "Script não encontrado" }
    }
    
    try {
        Write-ColorOutput "[EXECUTANDO] $StepName" $Blue
        
        if ($VerboseOutput) {
            Write-ColorOutput "   Comando: $ScriptPath $($Arguments -join ' ')" $Yellow
        }
        
        $result = & $ScriptPath @Arguments
        $exitCode = $LASTEXITCODE
        
        if ($exitCode -eq 0) {
            Write-ColorOutput "[OK] ${StepName} - SUCESSO" $Green
            return @{ Success = $true; Message = "Concluído com sucesso"; ExitCode = $exitCode }
        } else {
            Write-ColorOutput "[ERRO] ${StepName} - FALHOU (Exit Code: $exitCode)" $Red
            return @{ Success = $false; Message = "Falhou com exit code $exitCode"; ExitCode = $exitCode }
        }
    }
    catch {
        Write-ColorOutput "[ERRO] ${StepName} - $($_.Exception.Message)" $Red
        return @{ Success = $false; Message = $_.Exception.Message; ExitCode = -1 }
    }
}

function Show-PreDeployInstructions {
    Write-ColorOutput "\n[INSTRUCOES PRE-DEPLOY]" $Blue
    Write-ColorOutput "========================" $Blue
    
    Write-ColorOutput "\nAntes de executar o deploy, certifique-se de que:" $Yellow
    Write-ColorOutput "\n[CONFIGURACOES]" $Blue
    Write-ColorOutput "   [OK] Projeto Supabase configurado" $Reset
    Write-ColorOutput "   [OK] Variaveis de ambiente definidas" $Reset
    Write-ColorOutput "   [OK] Dominio DNS configurado" $Reset
    Write-ColorOutput "   [OK] Certificado SSL valido" $Reset
    
    Write-ColorOutput "\n[CREDENCIAIS NECESSARIAS]" $Blue
    Write-ColorOutput "   [OK] VITE_SUPABASE_URL" $Reset
    Write-ColorOutput "   [OK] VITE_SUPABASE_ANON_KEY" $Reset
    Write-ColorOutput "   [OK] VITE_GEMINI_API_KEY" $Reset
    Write-ColorOutput "   [OK] VITE_STRIPE_PUBLISHABLE_KEY" $Reset
    
    Write-ColorOutput "\n[OAUTH PROVIDERS]" $Blue
    Write-ColorOutput "   [OK] Google OAuth configurado" $Reset
    Write-ColorOutput "   [OK] GitHub OAuth configurado" $Reset
    Write-ColorOutput "   [OK] URLs de callback atualizadas" $Reset
    
    Write-ColorOutput "\nPressione Enter para continuar ou Ctrl+C para cancelar..." $Yellow
    Read-Host
}

function Step1-ValidateEnvironment {
    Write-Step -Step 1 -Title "VARIÁVEIS DE AMBIENTE" -Description "Validando todas as chaves e configurações necessárias"
    
    $arguments = @("-Environment", $Environment)
    if ($AutoFix) {
        $arguments += "-Fix"
    }
    
    return Run-ChecklistStep -ScriptPath ".\scripts\validate-env.ps1" -Arguments $arguments -StepName "Validação de Ambiente"
}

function Step2-ValidateBuild {
    Write-Step -Step 2 -Title "BUILD DE PRODUÇÃO" -Description "Executando testes e build, analisando bundle e validando saída"
    
    $arguments = @()
    if ($SkipTests) {
        $arguments += "-SkipTests"
    }
    if ($SkipBuild) {
        $arguments += "-SkipBuild"
    }
    if ($VerboseOutput) {
        $arguments += "-Verbose"
    }
    
    return Run-ChecklistStep -ScriptPath ".\scripts\validate-build.ps1" -Arguments $arguments -StepName "Validação de Build"
}

function Step3-ConfigureDomains {
    Write-Step -Step 3 -Title "CONFIGURAÇÃO DE DOMÍNIOS" -Description "Configurando URLs de callback e validando domínio"
    
    $arguments = @("-Domain", $Domain, "-Environment", $Environment)
    
    return Run-ChecklistStep -ScriptPath ".\scripts\configure-domains.ps1" -Arguments $arguments -StepName "Configuração de Domínios"
}

function Step4-SetupMonitoring {
    Write-Step -Step 4 -Title "MONITORAMENTO E MÉTRICAS" -Description "Configurando ferramentas de monitoramento e alertas"
    
    $arguments = @("-Service", "all", "-Environment", $Environment, "-Setup")
    
    return Run-ChecklistStep -ScriptPath ".\scripts\setup-monitoring.ps1" -Arguments $arguments -StepName "Configuração de Monitoramento"
}

function Step5-ValidateSSL {
    Write-Step -Step 5 -Title "SSL/HTTPS" -Description "Validando certificados SSL e configurações de segurança"
    
    Write-ColorOutput "[SSL] Validando SSL para $Domain..." $Blue
    
    try {
        # Testar HTTPS
        $response = Invoke-WebRequest -Uri "https://$Domain" -TimeoutSec 30 -UseBasicParsing -ErrorAction Stop
        
        if ($response.StatusCode -eq 200) {
            Write-ColorOutput "[OK] HTTPS funcionando (Status: $($response.StatusCode))" $Green
            
            # Verificar headers de segurança
            $securityHeaders = @(
                "Strict-Transport-Security",
                "X-Content-Type-Options",
                "X-Frame-Options",
                "X-XSS-Protection"
            )
            
            $headersOk = 0
            foreach ($header in $securityHeaders) {
                if ($response.Headers[$header]) {
                    $headersOk++
                    if ($VerboseOutput) {
                        Write-ColorOutput "   [OK] ${header} - $($response.Headers[$header])" $Green
                    }
                } else {
                    if ($VerboseOutput) {
                        Write-ColorOutput "   [AVISO] ${header} - Nao configurado" $Yellow
                    }
                }
            }
            
            Write-ColorOutput "[SEGURANCA] Headers de seguranca: $headersOk/$($securityHeaders.Count)" $Blue
            
            if ($headersOk -ge 3) {
                return @{ Success = $true; Message = "SSL e headers de segurança OK" }
            } else {
                return @{ Success = $false; Message = "Headers de segurança insuficientes" }
            }
        } else {
            return @{ Success = $false; Message = "Status HTTP inválido: $($response.StatusCode)" }
        }
    }
    catch {
        Write-ColorOutput "[ERRO] Erro ao validar SSL: $($_.Exception.Message)" $Red
        return @{ Success = $false; Message = "Erro SSL: $($_.Exception.Message)" }
    }
}

function Show-DeploymentSummary {
    param(
        [hashtable]$Results,
        [string]$Domain,
        [string]$Environment
    )
    
    Write-ColorOutput "\n" $Reset
    Write-ColorOutput "$('=' * 60)" $Cyan
    Write-ColorOutput "[RESUMO DO CHECKLIST DE DEPLOY]" $Cyan
    Write-ColorOutput "$('=' * 60)" $Cyan
    
    Write-ColorOutput "\n[CONFIGURACAO]" $Blue
    Write-ColorOutput "   Dominio: $Domain" $Reset
    Write-ColorOutput "   Ambiente: $Environment" $Reset
    Write-ColorOutput "   Data: $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')" $Reset
    
    Write-ColorOutput "\n[RESULTADOS POR ETAPA]" $Blue
    
    $totalSteps = $Results.Count
    $passedSteps = 0
    
    foreach ($result in $Results.GetEnumerator()) {
        $icon = if ($result.Value.Success) { "[OK]" } else { "[ERRO]" }
        $color = if ($result.Value.Success) { $Green } else { $Red }
        
        Write-ColorOutput "   $icon $($result.Key)" $color
        
        if ($VerboseOutput -and $result.Value.Message) {
            Write-ColorOutput "      -> $($result.Value.Message)" $Reset
        }
        
        if ($result.Value.Success) {
            $passedSteps++
        }
    }
    
    Write-ColorOutput "\n[SCORE] $passedSteps/$totalSteps etapas concluidas" $Blue
    
    if ($passedSteps -eq $totalSteps) {
        Write-ColorOutput "\n[SUCESSO] DEPLOY APROVADO!" $Green
        Write-ColorOutput "[OK] Todas as validacoes passaram" $Green
        Write-ColorOutput "[DEPLOY] Aplicacao pronta para producao" $Green
        
        Write-ColorOutput "\n[PROXIMOS PASSOS]" $Yellow
        Write-ColorOutput "1. Execute o deploy: git push origin main" $Reset
        Write-ColorOutput "2. Monitore logs durante deploy" $Reset
        Write-ColorOutput "3. Teste funcionalidades criticas" $Reset
        Write-ColorOutput "4. Configure alertas de monitoramento" $Reset
        
        return $true
    } else {
        Write-ColorOutput "\n[FALHA] DEPLOY REPROVADO" $Red
        Write-ColorOutput "[AVISO] $($totalSteps - $passedSteps) etapa(s) falharam" $Red
        Write-ColorOutput "[ACAO] Corrija os problemas antes do deploy" $Yellow
        
        Write-ColorOutput "\n[PROBLEMAS ENCONTRADOS]" $Yellow
        foreach ($result in $Results.GetEnumerator()) {
            if (-not $result.Value.Success) {
                Write-ColorOutput "   - $($result.Key): $($result.Value.Message)" $Red
            }
        }
        
        return $false
    }
}

function Main {
    Write-ColorOutput "[CHECKLIST COMPLETO DE DEPLOY]" $Cyan
    Write-ColorOutput "===============================" $Cyan
    Write-ColorOutput "Dominio: $Domain" $Yellow
    Write-ColorOutput "Ambiente: $Environment" $Yellow
    
    # Mostrar instruções pré-deploy
    Show-PreDeployInstructions
    
    # Executar todas as etapas
    $results = [ordered]@{}
    
    # Etapa 1: Variáveis de Ambiente
    $results["1. Variáveis de Ambiente"] = Step1-ValidateEnvironment
    
    # Etapa 2: Build de Produção
    $results["2. Build de Produção"] = Step2-ValidateBuild
    
    # Etapa 3: Configuração de Domínios
    $results["3. Configuração de Domínios"] = Step3-ConfigureDomains
    
    # Etapa 4: Monitoramento
    $results["4. Monitoramento e Métricas"] = Step4-SetupMonitoring
    
    # Etapa 5: SSL/HTTPS
    $results["5. SSL/HTTPS"] = Step5-ValidateSSL
    
    # Mostrar resumo final
    $deployApproved = Show-DeploymentSummary -Results $results -Domain $Domain -Environment $Environment
    
    # Exit code baseado no resultado
    if ($deployApproved) {
        exit 0
    } else {
        exit 1
    }
}

# Executar script principal
Main