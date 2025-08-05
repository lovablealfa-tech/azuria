#!/usr/bin/env pwsh

<#
.SYNOPSIS
    Script para validar build de produção

.DESCRIPTION
    Este script executa validações completas do build de produção,
    incluindo testes, análise de bundle e verificações de performance.

.PARAMETER SkipTests
    Pular execução de testes

.PARAMETER SkipBuild
    Pular build (assumir que já foi executado)

.PARAMETER Verbose
    Output detalhado

.EXAMPLE
    .\validate-build.ps1
    .\validate-build.ps1 -SkipTests -Verbose
#>

param(
    [Parameter()]
    [switch]$SkipTests,
    
    [Parameter()]
    [switch]$SkipBuild,
    
    [Parameter()]
    [switch]$Verbose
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

function Test-NodeModules {
    Write-ColorOutput "🔍 Verificando node_modules..." $Blue
    
    if (-not (Test-Path "node_modules")) {
        Write-ColorOutput "❌ node_modules não encontrado" $Red
        Write-ColorOutput "📥 Executando: npm ci" $Yellow
        
        npm ci
        if ($LASTEXITCODE -ne 0) {
            Write-ColorOutput "❌ Falha ao instalar dependências" $Red
            return $false
        }
    }
    
    Write-ColorOutput "✅ Dependências OK" $Green
    return $true
}

function Test-PackageJson {
    Write-ColorOutput "🔍 Validando package.json..." $Blue
    
    if (-not (Test-Path "package.json")) {
        Write-ColorOutput "❌ package.json não encontrado" $Red
        return $false
    }
    
    try {
        $package = Get-Content "package.json" | ConvertFrom-Json
        
        # Verificar scripts essenciais
        $requiredScripts = @("build", "dev", "preview")
        foreach ($script in $requiredScripts) {
            if (-not $package.scripts.$script) {
                Write-ColorOutput "⚠️ Script '$script' não encontrado" $Yellow
            }
        }
        
        Write-ColorOutput "✅ package.json válido" $Green
        return $true
    }
    catch {
        Write-ColorOutput "❌ package.json inválido: $($_.Exception.Message)" $Red
        return $false
    }
}

function Run-Tests {
    if ($SkipTests) {
        Write-ColorOutput "⏭️ Testes pulados" $Yellow
        return $true
    }
    
    Write-ColorOutput "🧪 Executando testes..." $Blue
    
    # Verificar se existem testes
    $testDirs = @("src/__tests__", "tests", "__tests__")
    $hasTests = $false
    
    foreach ($dir in $testDirs) {
        if (Test-Path $dir) {
            $hasTests = $true
            break
        }
    }
    
    if (-not $hasTests) {
        Write-ColorOutput "⚠️ Nenhum teste encontrado" $Yellow
        return $true
    }
    
    # Executar testes unitários
    Write-ColorOutput "🔬 Testes unitários..." $Blue
    npm run test -- --run 2>$null
    if ($LASTEXITCODE -ne 0) {
        Write-ColorOutput "❌ Testes unitários falharam" $Red
        return $false
    }
    
    # Executar testes E2E se existirem
    if (Test-Path "tests/e2e") {
        Write-ColorOutput "🎭 Testes E2E..." $Blue
        npm run test:e2e 2>$null
        if ($LASTEXITCODE -ne 0) {
            Write-ColorOutput "⚠️ Testes E2E falharam (não crítico)" $Yellow
        }
    }
    
    Write-ColorOutput "✅ Testes concluídos" $Green
    return $true
}

function Run-Build {
    if ($SkipBuild) {
        Write-ColorOutput "⏭️ Build pulado" $Yellow
        return $true
    }
    
    Write-ColorOutput "🏗️ Executando build de produção..." $Blue
    
    # Limpar build anterior
    if (Test-Path "dist") {
        Remove-Item -Recurse -Force "dist"
    }
    
    # Executar build
    npm run build
    if ($LASTEXITCODE -ne 0) {
        Write-ColorOutput "❌ Build falhou" $Red
        return $false
    }
    
    if (-not (Test-Path "dist")) {
        Write-ColorOutput "❌ Diretório dist não foi criado" $Red
        return $false
    }
    
    Write-ColorOutput "✅ Build concluído" $Green
    return $true
}

function Analyze-Bundle {
    Write-ColorOutput "📊 Analisando bundle..." $Blue
    
    if (-not (Test-Path "dist")) {
        Write-ColorOutput "❌ Diretório dist não encontrado" $Red
        return $false
    }
    
    # Calcular tamanho total
    $totalSize = (Get-ChildItem -Recurse "dist" | Measure-Object -Property Length -Sum).Sum
    $totalSizeMB = [math]::Round($totalSize / 1MB, 2)
    
    Write-ColorOutput "📦 Tamanho total: ${totalSizeMB}MB" $Blue
    
    # Verificar limites
    if ($totalSizeMB -gt 5) {
        Write-ColorOutput "⚠️ Bundle muito grande (> 5MB)" $Yellow
    } elseif ($totalSizeMB -gt 2) {
        Write-ColorOutput "⚠️ Bundle grande (> 2MB)" $Yellow
    } else {
        Write-ColorOutput "✅ Tamanho do bundle OK" $Green
    }
    
    # Analisar arquivos principais
    $jsFiles = Get-ChildItem -Recurse "dist" -Filter "*.js" | Sort-Object Length -Descending | Select-Object -First 5
    $cssFiles = Get-ChildItem -Recurse "dist" -Filter "*.css" | Sort-Object Length -Descending | Select-Object -First 3
    
    if ($Verbose) {
        Write-ColorOutput "\n📄 Maiores arquivos JS:" $Blue
        foreach ($file in $jsFiles) {
            $sizeMB = [math]::Round($file.Length / 1MB, 2)
            Write-ColorOutput "   $($file.Name): ${sizeMB}MB" $Reset
        }
        
        Write-ColorOutput "\n🎨 Maiores arquivos CSS:" $Blue
        foreach ($file in $cssFiles) {
            $sizeKB = [math]::Round($file.Length / 1KB, 2)
            Write-ColorOutput "   $($file.Name): ${sizeKB}KB" $Reset
        }
    }
    
    return $true
}

function Test-BuildOutput {
    Write-ColorOutput "🔍 Validando saída do build..." $Blue
    
    $requiredFiles = @(
        "dist/index.html",
        "dist/manifest.json"
    )
    
    $errors = 0
    foreach ($file in $requiredFiles) {
        if (-not (Test-Path $file)) {
            Write-ColorOutput "❌ Arquivo obrigatório ausente: $file" $Red
            $errors++
        }
    }
    
    # Verificar se index.html tem conteúdo
    if (Test-Path "dist/index.html") {
        $indexContent = Get-Content "dist/index.html" -Raw
        if ($indexContent.Length -lt 100) {
            Write-ColorOutput "❌ index.html parece estar vazio" $Red
            $errors++
        } elseif ($indexContent -notmatch "<div id=\"root\"") {
            Write-ColorOutput "⚠️ index.html pode estar malformado" $Yellow
        }
    }
    
    # Verificar assets
    $assetsDir = "dist/assets"
    if (Test-Path $assetsDir) {
        $assetCount = (Get-ChildItem $assetsDir).Count
        Write-ColorOutput "📁 Assets encontrados: $assetCount" $Blue
    } else {
        Write-ColorOutput "⚠️ Diretório assets não encontrado" $Yellow
    }
    
    if ($errors -eq 0) {
        Write-ColorOutput "✅ Saída do build válida" $Green
        return $true
    } else {
        Write-ColorOutput "❌ $errors erro(s) na saída do build" $Red
        return $false
    }
}

function Test-Preview {
    Write-ColorOutput "🌐 Testando preview..." $Blue
    
    # Iniciar preview em background
    $previewJob = Start-Job -ScriptBlock {
        Set-Location $using:PWD
        npm run preview 2>$null
    }
    
    # Aguardar alguns segundos
    Start-Sleep -Seconds 5
    
    # Testar se o servidor está respondendo
    try {
        $response = Invoke-WebRequest -Uri "http://localhost:4173" -TimeoutSec 10 -UseBasicParsing
        if ($response.StatusCode -eq 200) {
            Write-ColorOutput "✅ Preview funcionando" $Green
            $success = $true
        } else {
            Write-ColorOutput "⚠️ Preview retornou status $($response.StatusCode)" $Yellow
            $success = $false
        }
    }
    catch {
        Write-ColorOutput "⚠️ Não foi possível conectar ao preview" $Yellow
        $success = $false
    }
    
    # Parar o job
    Stop-Job $previewJob -ErrorAction SilentlyContinue
    Remove-Job $previewJob -ErrorAction SilentlyContinue
    
    return $success
}

function Show-Summary {
    param(
        [hashtable]$Results
    )
    
    Write-ColorOutput "\n📊 RESUMO DA VALIDAÇÃO" $Blue
    Write-ColorOutput "=====================" $Blue
    
    $total = $Results.Count
    $passed = ($Results.Values | Where-Object { $_ -eq $true }).Count
    $failed = $total - $passed
    
    foreach ($test in $Results.GetEnumerator()) {
        $icon = if ($test.Value) { "✅" } else { "❌" }
        $color = if ($test.Value) { $Green } else { $Red }
        Write-ColorOutput "$icon $($test.Key)" $color
    }
    
    Write-ColorOutput "\n📈 Resultado: $passed/$total testes passaram" $Blue
    
    if ($failed -eq 0) {
        Write-ColorOutput "\n🎉 Build válido para produção!" $Green
        return $true
    } else {
        Write-ColorOutput "\n❌ Build não está pronto para produção" $Red
        return $false
    }
}

function Main {
    Write-ColorOutput "🏗️ VALIDADOR DE BUILD DE PRODUÇÃO" $Blue
    Write-ColorOutput "=================================" $Blue
    
    $results = @{}
    
    # Executar validações
    $results["Dependências"] = Test-NodeModules
    $results["Package.json"] = Test-PackageJson
    $results["Testes"] = Run-Tests
    $results["Build"] = Run-Build
    $results["Análise Bundle"] = Analyze-Bundle
    $results["Saída Build"] = Test-BuildOutput
    $results["Preview"] = Test-Preview
    
    # Mostrar resumo
    $success = Show-Summary -Results $results
    
    if ($success) {
        Write-ColorOutput "\n🚀 Próximos passos:" $Green
        Write-ColorOutput "1. Configure variáveis de ambiente: .\validate-env.ps1 -Environment production" $Reset
        Write-ColorOutput "2. Configure domínios no Supabase" $Reset
        Write-ColorOutput "3. Execute deploy: npm run deploy" $Reset
        exit 0
    } else {
        Write-ColorOutput "\n🔧 Corrija os problemas antes do deploy" $Yellow
        exit 1
    }
}

# Executar script principal
Main