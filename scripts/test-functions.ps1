# Script para Testar Funções Serverless do Supabase
# Execute este script para validar todas as Edge Functions

param(
    [Parameter(Mandatory=$false)]
    [string]$SupabaseUrl = "http://localhost:54321",
    
    [Parameter(Mandatory=$false)]
    [string]$AnonKey = "",
    
    [Parameter(Mandatory=$false)]
    [switch]$Production,
    
    [Parameter(Mandatory=$false)]
    [switch]$Verbose
)

# Cores para output
$Green = "Green"
$Red = "Red"
$Yellow = "Yellow"
$Blue = "Blue"
$Cyan = "Cyan"

function Write-ColorOutput {
    param(
        [string]$Message,
        [string]$Color = "White"
    )
    Write-Host $Message -ForegroundColor $Color
}

function Get-SupabaseConfig {
    if ($Production) {
        # Ler configurações do .env para produção
        if (Test-Path ".env.local") {
            $envContent = Get-Content ".env.local"
            foreach ($line in $envContent) {
                if ($line -match "VITE_SUPABASE_URL=(.+)") {
                    $script:SupabaseUrl = $matches[1]
                }
                if ($line -match "VITE_SUPABASE_ANON_KEY=(.+)") {
                    $script:AnonKey = $matches[1]
                }
            }
        }
    } else {
        # Configurações locais
        $script:SupabaseUrl = "http://localhost:54321"
        # Obter chave anon local
        try {
            $status = supabase status --output json | ConvertFrom-Json
            $script:AnonKey = $status.anon_key
        }
        catch {
            Write-ColorOutput "⚠️  Não foi possível obter a chave anon automaticamente" $Yellow
        }
    }
    
    Write-ColorOutput "🔧 Configuração:" $Blue
    Write-ColorOutput "   URL: $SupabaseUrl" $Cyan
    Write-ColorOutput "   Anon Key: $($AnonKey.Substring(0, 20))..." $Cyan
}

function Test-Function {
    param(
        [string]$FunctionName,
        [hashtable]$TestData,
        [string]$ExpectedField = ""
    )
    
    Write-ColorOutput "\n🧪 Testando função: $FunctionName" $Blue
    
    $url = "$SupabaseUrl/functions/v1/$FunctionName"
    $headers = @{
        "Authorization" = "Bearer $AnonKey"
        "Content-Type" = "application/json"
    }
    
    $body = $TestData | ConvertTo-Json -Depth 10
    
    if ($Verbose) {
        Write-ColorOutput "📤 Request URL: $url" $Cyan
        Write-ColorOutput "📤 Request Body: $body" $Cyan
    }
    
    try {
        $response = Invoke-RestMethod -Uri $url -Method POST -Headers $headers -Body $body -TimeoutSec 30
        
        if ($Verbose) {
            Write-ColorOutput "📥 Response: $($response | ConvertTo-Json -Depth 5)" $Cyan
        }
        
        # Verificar se a resposta contém o campo esperado
        if ($ExpectedField -and $response.$ExpectedField) {
            Write-ColorOutput "✅ $FunctionName: SUCESSO" $Green
            Write-ColorOutput "   $ExpectedField: $($response.$ExpectedField)" $Cyan
        } elseif (-not $ExpectedField) {
            Write-ColorOutput "✅ $FunctionName: SUCESSO" $Green
        } else {
            Write-ColorOutput "⚠️  $FunctionName: Resposta inesperada" $Yellow
        }
        
        return $true
    }
    catch {
        Write-ColorOutput "❌ $FunctionName: ERRO" $Red
        Write-ColorOutput "   Erro: $($_.Exception.Message)" $Red
        
        if ($Verbose) {
            Write-ColorOutput "   Detalhes: $($_.Exception)" $Red
        }
        
        return $false
    }
}

function Test-AIPriceAnalysis {
    Write-ColorOutput "\n🤖 Testando AI Price Analysis" $Blue
    
    $testData = @{
        productName = "Smartphone Samsung Galaxy"
        cost = 800.00
        currentPrice = 1200.00
        category = "eletrônicos"
        targetMargin = 35
        competitors = @(
            @{ name = "Loja A"; price = 1150.00 },
            @{ name = "Loja B"; price = 1300.00 }
        )
    }
    
    return Test-Function -FunctionName "ai-price-analysis" -TestData $testData -ExpectedField "suggestedPrice"
}

function Test-AIGeminiChat {
    Write-ColorOutput "\n💬 Testando AI Gemini Chat" $Blue
    
    $testData = @{
        message = "Qual é a melhor estratégia de precificação para um produto eletrônico?"
        context = "Sou um empreendedor iniciante"
    }
    
    return Test-Function -FunctionName "ai-gemini-chat" -TestData $testData -ExpectedField "response"
}

function Test-CheckSubscription {
    Write-ColorOutput "\n📋 Testando Check Subscription" $Blue
    
    $testData = @{
        userId = "test-user-id"
    }
    
    return Test-Function -FunctionName "check-subscription" -TestData $testData -ExpectedField "subscription"
}

function Test-CreateCheckout {
    Write-ColorOutput "\n💳 Testando Create Checkout" $Blue
    
    $testData = @{
        priceId = "price_test_123"
        userId = "test-user-id"
        successUrl = "https://example.com/success"
        cancelUrl = "https://example.com/cancel"
    }
    
    return Test-Function -FunctionName "create-checkout" -TestData $testData -ExpectedField "url"
}

function Test-CustomerPortal {
    Write-ColorOutput "\n👤 Testando Customer Portal" $Blue
    
    $testData = @{
        customerId = "cus_test_123"
        returnUrl = "https://example.com/dashboard"
    }
    
    return Test-Function -FunctionName "customer-portal" -TestData $testData -ExpectedField "url"
}

function Test-AllFunctions {
    Write-ColorOutput "🧪 Iniciando testes de todas as funções..." $Blue
    Write-ColorOutput "================================================" $Blue
    
    $results = @{}
    
    # Testar cada função
    $results["ai-price-analysis"] = Test-AIPriceAnalysis
    $results["ai-gemini-chat"] = Test-AIGeminiChat
    $results["check-subscription"] = Test-CheckSubscription
    $results["create-checkout"] = Test-CreateCheckout
    $results["customer-portal"] = Test-CustomerPortal
    
    # Resumo dos resultados
    Write-ColorOutput "\n📊 RESUMO DOS TESTES" $Blue
    Write-ColorOutput "==================" $Blue
    
    $successCount = 0
    $totalCount = $results.Count
    
    foreach ($function in $results.Keys) {
        $status = if ($results[$function]) { "✅ PASSOU" } else { "❌ FALHOU" }
        $color = if ($results[$function]) { $Green } else { $Red }
        
        Write-ColorOutput "$function: $status" $color
        
        if ($results[$function]) {
            $successCount++
        }
    }
    
    Write-ColorOutput "\n📈 Taxa de Sucesso: $successCount/$totalCount ($([math]::Round(($successCount/$totalCount)*100, 1))%)" $Blue
    
    if ($successCount -eq $totalCount) {
        Write-ColorOutput "🎉 Todos os testes passaram!" $Green
    } elseif ($successCount -gt 0) {
        Write-ColorOutput "⚠️  Alguns testes falharam" $Yellow
    } else {
        Write-ColorOutput "❌ Todos os testes falharam" $Red
    }
}

function Show-FunctionLogs {
    param([string]$FunctionName)
    
    Write-ColorOutput "\n📋 Logs da função: $FunctionName" $Blue
    try {
        supabase functions logs $FunctionName --limit 10
    }
    catch {
        Write-ColorOutput "❌ Erro ao obter logs: $($_.Exception.Message)" $Red
    }
}

function Show-AllFunctionLogs {
    $functions = @(
        "ai-price-analysis",
        "ai-gemini-chat", 
        "check-subscription",
        "create-checkout",
        "customer-portal"
    )
    
    foreach ($func in $functions) {
        Show-FunctionLogs -FunctionName $func
    }
}

function Check-EnvironmentVariables {
    Write-ColorOutput "\n🔧 Verificando variáveis de ambiente..." $Blue
    
    $requiredVars = @(
        "GEMINI_API_KEY",
        "OPENAI_API_KEY", 
        "STRIPE_SECRET_KEY",
        "STRIPE_WEBHOOK_SECRET"
    )
    
    foreach ($var in $requiredVars) {
        # Nota: Em produção, você verificaria via Supabase Dashboard
        Write-ColorOutput "⚠️  Verifique $var no Supabase Dashboard" $Yellow
    }
}

function Main {
    Write-ColorOutput "⚡ Teste de Funções Serverless - Azuria" $Blue
    Write-ColorOutput "===============================================" $Blue
    
    # Obter configurações
    Get-SupabaseConfig
    
    if (-not $AnonKey) {
        Write-ColorOutput "❌ Chave anon não encontrada. Configure manualmente." $Red
        exit 1
    }
    
    # Verificar variáveis de ambiente
    Check-EnvironmentVariables
    
    # Executar testes
    Test-AllFunctions
    
    # Mostrar logs se verbose
    if ($Verbose) {
        Show-AllFunctionLogs
    }
    
    Write-ColorOutput "\n✨ Testes concluídos!" $Blue
}

# Executar script principal
try {
    Main
}
catch {
    Write-ColorOutput "❌ Erro durante execução: $($_.Exception.Message)" $Red
    exit 1
}