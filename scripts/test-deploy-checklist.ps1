#!/usr/bin/env pwsh

<#
.SYNOPSIS
    Script de teste para demonstrar o checklist de deploy

.DESCRIPTION
    Este script demonstra o funcionamento do checklist de deploy
    sem aguardar input do usuário, para fins de teste.
#>

param(
    [Parameter()]
    [string]$Domain = "staging.precifica.app",
    
    [Parameter()]
    [ValidateSet("staging", "production")]
    [string]$Environment = "staging"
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

function Test-Step {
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
    
    # Simular processamento
    Write-ColorOutput "[EXECUTANDO] Validacao de $Title" $Blue
    Start-Sleep -Seconds 1
    
    # Simular resultado (aleatório para demonstração)
    $success = (Get-Random -Minimum 1 -Maximum 10) -gt 3
    
    if ($success) {
        Write-ColorOutput "[OK] $Title - SUCESSO" $Green
        return @{ Success = $true; Message = "Concluido com sucesso" }
    } else {
        Write-ColorOutput "[ERRO] $Title - FALHOU" $Red
        return @{ Success = $false; Message = "Erro simulado para demonstracao" }
    }
}

function Show-TestSummary {
    param(
        [hashtable]$Results,
        [string]$Domain,
        [string]$Environment
    )
    
    Write-ColorOutput "\n" $Reset
    Write-ColorOutput "$('=' * 60)" $Cyan
    Write-ColorOutput "[RESUMO DO TESTE DE CHECKLIST]" $Cyan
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
        
        if ($result.Value.Success) {
            $passedSteps++
        }
    }
    
    Write-ColorOutput "\n[SCORE] $passedSteps/$totalSteps etapas concluidas" $Blue
    
    if ($passedSteps -eq $totalSteps) {
        Write-ColorOutput "\n[SUCESSO] TESTE APROVADO!" $Green
        Write-ColorOutput "[OK] Todas as validacoes passaram" $Green
        Write-ColorOutput "[DEPLOY] Sistema funcionando corretamente" $Green
    } elseif ($passedSteps -ge ($totalSteps * 0.8)) {
        Write-ColorOutput "\n[AVISO] TESTE PARCIALMENTE APROVADO" $Yellow
        Write-ColorOutput "[INFO] $passedSteps de $totalSteps etapas passaram" $Yellow
        Write-ColorOutput "[ACAO] Algumas melhorias podem ser necessarias" $Yellow
    } else {
        Write-ColorOutput "\n[FALHA] TESTE REPROVADO" $Red
        Write-ColorOutput "[AVISO] $($totalSteps - $passedSteps) etapa(s) falharam" $Red
        Write-ColorOutput "[ACAO] Corrija os problemas antes do deploy" $Yellow
    }
}

function Main {
    Write-ColorOutput "[TESTE DO CHECKLIST DE DEPLOY]" $Cyan
    Write-ColorOutput "==============================" $Cyan
    Write-ColorOutput "Dominio: $Domain" $Yellow
    Write-ColorOutput "Ambiente: $Environment" $Yellow
    Write-ColorOutput "Modo: DEMONSTRACAO" $Yellow
    
    # Executar todas as etapas de teste
    $results = [ordered]@{}
    
    # Etapa 1: Variáveis de Ambiente
    $results["1. Variaveis de Ambiente"] = Test-Step -Step 1 -Title "VARIAVEIS DE AMBIENTE" -Description "Validando todas as chaves e configuracoes necessarias"
    
    # Etapa 2: Build de Produção
    $results["2. Build de Producao"] = Test-Step -Step 2 -Title "BUILD DE PRODUCAO" -Description "Executando testes e build, analisando bundle e validando saida"
    
    # Etapa 3: Configuração de Domínios
    $results["3. Configuracao de Dominios"] = Test-Step -Step 3 -Title "CONFIGURACAO DE DOMINIOS" -Description "Configurando URLs de callback e validando dominio"
    
    # Etapa 4: Monitoramento
    $results["4. Monitoramento e Metricas"] = Test-Step -Step 4 -Title "MONITORAMENTO E METRICAS" -Description "Configurando ferramentas de monitoramento e alertas"
    
    # Etapa 5: SSL/HTTPS
    $results["5. SSL/HTTPS"] = Test-Step -Step 5 -Title "SSL/HTTPS" -Description "Validando certificados SSL e configuracoes de seguranca"
    
    # Mostrar resumo final
    Show-TestSummary -Results $results -Domain $Domain -Environment $Environment
    
    Write-ColorOutput "\n[INFO] Este foi um teste de demonstracao" $Blue
    Write-ColorOutput "[INFO] Para executar o checklist real, use: .\scripts\deploy-checklist.ps1" $Blue
    
    # Contar sucessos para exit code
    $successCount = ($results.Values | Where-Object { $_.Success }).Count
    $totalCount = $results.Count
    
    if ($successCount -eq $totalCount) {
        exit 0
    } elseif ($successCount -ge ($totalCount * 0.8)) {
        exit 0  # Parcialmente aprovado ainda é sucesso
    } else {
        exit 1
    }
}

# Executar teste
Main