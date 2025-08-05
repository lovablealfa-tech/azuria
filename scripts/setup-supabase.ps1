# Script de Configuração Automatizada do Supabase
# Execute este script para configurar o Supabase automaticamente

param(
    [Parameter(Mandatory=$true)]
    [string]$ProjectId,
    
    [Parameter(Mandatory=$false)]
    [switch]$Local,
    
    [Parameter(Mandatory=$false)]
    [switch]$Production,
    
    [Parameter(Mandatory=$false)]
    [switch]$Reset
)

# Cores para output
$Green = "Green"
$Red = "Red"
$Yellow = "Yellow"
$Blue = "Blue"

function Write-ColorOutput {
    param(
        [string]$Message,
        [string]$Color = "White"
    )
    Write-Host $Message -ForegroundColor $Color
}

function Test-SupabaseCLI {
    try {
        $version = supabase --version 2>$null
        if ($version) {
            Write-ColorOutput "✅ Supabase CLI encontrado: $version" $Green
            return $true
        }
    }
    catch {
        Write-ColorOutput "❌ Supabase CLI não encontrado" $Red
        Write-ColorOutput "📦 Instalando Supabase CLI..." $Yellow
        npm install -g supabase
        return $false
    }
}

function Initialize-SupabaseProject {
    Write-ColorOutput "🚀 Inicializando projeto Supabase..." $Blue
    
    # Verificar se já está inicializado
    if (Test-Path "supabase/config.toml") {
        Write-ColorOutput "✅ Projeto já inicializado" $Green
    } else {
        supabase init
        Write-ColorOutput "✅ Projeto inicializado" $Green
    }
    
    # Linkar com projeto remoto
    Write-ColorOutput "🔗 Linkando com projeto remoto: $ProjectId" $Blue
    supabase link --project-ref $ProjectId
    
    if ($LASTEXITCODE -eq 0) {
        Write-ColorOutput "✅ Projeto linkado com sucesso" $Green
    } else {
        Write-ColorOutput "❌ Erro ao linkar projeto" $Red
        exit 1
    }
}

function Start-LocalSupabase {
    Write-ColorOutput "🏠 Iniciando Supabase local..." $Blue
    supabase start
    
    if ($LASTEXITCODE -eq 0) {
        Write-ColorOutput "✅ Supabase local iniciado" $Green
        Write-ColorOutput "📊 Dashboard: http://localhost:54323" $Yellow
        Write-ColorOutput "🔑 API URL: http://localhost:54321" $Yellow
    } else {
        Write-ColorOutput "❌ Erro ao iniciar Supabase local" $Red
        exit 1
    }
}

function Apply-Migrations {
    param([bool]$IsLocal = $true)
    
    if ($IsLocal) {
        Write-ColorOutput "📊 Aplicando migrações localmente..." $Blue
        if ($Reset) {
            supabase db reset
        } else {
            supabase db push
        }
    } else {
        Write-ColorOutput "🌐 Aplicando migrações em produção..." $Blue
        supabase db push --linked
    }
    
    if ($LASTEXITCODE -eq 0) {
        Write-ColorOutput "✅ Migrações aplicadas com sucesso" $Green
    } else {
        Write-ColorOutput "❌ Erro ao aplicar migrações" $Red
        exit 1
    }
}

function Deploy-Functions {
    Write-ColorOutput "⚡ Fazendo deploy das funções..." $Blue
    
    # Lista de funções
    $functions = @(
        "ai-price-analysis",
        "ai-gemini-chat",
        "check-subscription",
        "create-checkout",
        "customer-portal"
    )
    
    foreach ($func in $functions) {
        Write-ColorOutput "📦 Deploying $func..." $Yellow
        supabase functions deploy $func
        
        if ($LASTEXITCODE -eq 0) {
            Write-ColorOutput "✅ $func deployed" $Green
        } else {
            Write-ColorOutput "❌ Erro ao fazer deploy de $func" $Red
        }
    }
}

function Test-DatabaseConnection {
    Write-ColorOutput "🔍 Testando conexão com banco..." $Blue
    supabase db ping
    
    if ($LASTEXITCODE -eq 0) {
        Write-ColorOutput "✅ Conexão com banco OK" $Green
    } else {
        Write-ColorOutput "❌ Erro de conexão com banco" $Red
        exit 1
    }
}

function Show-ProjectInfo {
    Write-ColorOutput "📋 Informações do projeto:" $Blue
    supabase status
    
    Write-ColorOutput "\n📊 Migrações:" $Blue
    supabase migration list
}

function Set-EnvironmentVariables {
    Write-ColorOutput "🔧 Configurando variáveis de ambiente..." $Blue
    
    # Verificar se .env.local existe
    if (Test-Path ".env.local") {
        Write-ColorOutput "✅ Arquivo .env.local encontrado" $Green
    } else {
        Write-ColorOutput "⚠️  Arquivo .env.local não encontrado" $Yellow
        Write-ColorOutput "📝 Criando .env.local baseado em .env.example..." $Yellow
        
        if (Test-Path ".env.example") {
            Copy-Item ".env.example" ".env.local"
            Write-ColorOutput "✅ Arquivo .env.local criado" $Green
            Write-ColorOutput "⚠️  Configure as variáveis em .env.local" $Yellow
        } else {
            Write-ColorOutput "❌ Arquivo .env.example não encontrado" $Red
        }
    }
}

function Main {
    Write-ColorOutput "🗄️  Configuração do Supabase - Azuria" $Blue
    Write-ColorOutput "================================================" $Blue
    
    # Verificar CLI
    if (-not (Test-SupabaseCLI)) {
        Write-ColorOutput "⚠️  Reinicie o terminal após a instalação" $Yellow
        exit 1
    }
    
    # Inicializar projeto
    Initialize-SupabaseProject
    
    # Configurar variáveis de ambiente
    Set-EnvironmentVariables
    
    if ($Local) {
        # Configuração local
        Start-LocalSupabase
        Apply-Migrations -IsLocal $true
        Test-DatabaseConnection
        Show-ProjectInfo
        
        Write-ColorOutput "\n🎉 Configuração local concluída!" $Green
        Write-ColorOutput "📊 Dashboard: http://localhost:54323" $Yellow
        Write-ColorOutput "🔑 API URL: http://localhost:54321" $Yellow
        
    } elseif ($Production) {
        # Configuração produção
        Apply-Migrations -IsLocal $false
        Deploy-Functions
        Test-DatabaseConnection
        Show-ProjectInfo
        
        Write-ColorOutput "\n🎉 Deploy em produção concluído!" $Green
        
    } else {
        Write-ColorOutput "\n⚠️  Especifique -Local ou -Production" $Yellow
        Write-ColorOutput "\nExemplos de uso:" $Blue
        Write-ColorOutput "  .\setup-supabase.ps1 -ProjectId 'seu-project-id' -Local" $Yellow
        Write-ColorOutput "  .\setup-supabase.ps1 -ProjectId 'seu-project-id' -Production" $Yellow
        Write-ColorOutput "  .\setup-supabase.ps1 -ProjectId 'seu-project-id' -Local -Reset" $Yellow
    }
}

# Executar script principal
try {
    Main
}
catch {
    Write-ColorOutput "❌ Erro durante execução: $($_.Exception.Message)" $Red
    exit 1
}