#!/usr/bin/env pwsh

<#
.SYNOPSIS
    Script para configurar monitoramento e métricas

.DESCRIPTION
    Este script configura ferramentas de monitoramento, logs e métricas
    para a aplicação em produção.

.PARAMETER Service
    Serviço de monitoramento (vercel, sentry, all)

.PARAMETER Environment
    Ambiente (staging, production)

.PARAMETER Setup
    Configurar monitoramento

.PARAMETER Test
    Testar configurações de monitoramento

.EXAMPLE
    .\setup-monitoring.ps1 -Service all -Environment production -Setup
    .\setup-monitoring.ps1 -Test
#>

param(
    [Parameter()]
    [ValidateSet("vercel", "sentry", "supabase", "all")]
    [string]$Service = "all",
    
    [Parameter()]
    [ValidateSet("staging", "production")]
    [string]$Environment = "production",
    
    [Parameter()]
    [switch]$Setup,
    
    [Parameter()]
    [switch]$Test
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

function Setup-VercelMonitoring {
    Write-ColorOutput "\n📊 CONFIGURANDO VERCEL ANALYTICS" $Blue
    Write-ColorOutput "================================" $Blue
    
    # Verificar se vercel.json existe
    if (-not (Test-Path "vercel.json")) {
        Write-ColorOutput "📝 Criando vercel.json..." $Yellow
        
        $vercelConfig = @{
            "analytics" = @{ "enabled" = $true }
            "speedInsights" = @{ "enabled" = $true }
            "headers" = @(
                @{
                    "source" = "/(.*)"
                    "headers" = @(
                        @{ "key" = "Strict-Transport-Security"; "value" = "max-age=31536000; includeSubDomains" },
                        @{ "key" = "X-Content-Type-Options"; "value" = "nosniff" },
                        @{ "key" = "X-Frame-Options"; "value" = "DENY" },
                        @{ "key" = "X-XSS-Protection"; "value" = "1; mode=block" },
                        @{ "key" = "Referrer-Policy"; "value" = "strict-origin-when-cross-origin" }
                    )
                }
            )
        }
        
        $vercelConfig | ConvertTo-Json -Depth 10 | Set-Content "vercel.json" -Encoding UTF8
        Write-ColorOutput "✅ vercel.json criado com analytics habilitado" $Green
    } else {
        Write-ColorOutput "📝 Atualizando vercel.json existente..." $Yellow
        
        try {
            $config = Get-Content "vercel.json" | ConvertFrom-Json
            
            # Adicionar analytics se não existir
            if (-not $config.analytics) {
                $config | Add-Member -NotePropertyName "analytics" -NotePropertyValue @{ "enabled" = $true }
            } else {
                $config.analytics.enabled = $true
            }
            
            # Adicionar speed insights se não existir
            if (-not $config.speedInsights) {
                $config | Add-Member -NotePropertyName "speedInsights" -NotePropertyValue @{ "enabled" = $true }
            } else {
                $config.speedInsights.enabled = $true
            }
            
            $config | ConvertTo-Json -Depth 10 | Set-Content "vercel.json" -Encoding UTF8
            Write-ColorOutput "✅ vercel.json atualizado" $Green
        }
        catch {
            Write-ColorOutput "❌ Erro ao atualizar vercel.json: $($_.Exception.Message)" $Red
        }
    }
    
    Write-ColorOutput "\n📋 Instruções Vercel:" $Yellow
    Write-ColorOutput "1. Acesse: https://vercel.com/dashboard" $Reset
    Write-ColorOutput "2. Selecione seu projeto" $Reset
    Write-ColorOutput "3. Vá para Analytics tab" $Reset
    Write-ColorOutput "4. Habilite Web Analytics" $Reset
    Write-ColorOutput "5. Configure alertas em Settings > Notifications" $Reset
}

function Setup-SentryMonitoring {
    Write-ColorOutput "\n🐛 CONFIGURANDO SENTRY" $Blue
    Write-ColorOutput "=====================" $Blue
    
    # Verificar se Sentry já está instalado
    $packageJson = Get-Content "package.json" | ConvertFrom-Json
    $hasSentry = $packageJson.dependencies."@sentry/react" -or $packageJson.devDependencies."@sentry/react"
    
    if (-not $hasSentry) {
        Write-ColorOutput "📦 Instalando Sentry..." $Yellow
        npm install @sentry/react @sentry/tracing
        
        if ($LASTEXITCODE -ne 0) {
            Write-ColorOutput "❌ Falha ao instalar Sentry" $Red
            return
        }
    }
    
    # Criar configuração do Sentry
    $sentryConfig = @"
// Configuração do Sentry
import * as Sentry from "@sentry/react";
import { BrowserTracing } from "@sentry/tracing";

Sentry.init({
  dsn: process.env.VITE_SENTRY_DSN,
  environment: process.env.NODE_ENV || "development",
  integrations: [
    new BrowserTracing(),
  ],
  tracesSampleRate: process.env.NODE_ENV === "production" ? 0.1 : 1.0,
  beforeSend(event) {
    // Filtrar erros conhecidos
    if (event.exception) {
      const error = event.exception.values?.[0];
      if (error?.value?.includes("Non-Error promise rejection")) {
        return null;
      }
    }
    return event;
  },
});

export default Sentry;
"@
    
    if (-not (Test-Path "src/config")) {
        New-Item -ItemType Directory -Path "src/config" -Force | Out-Null
    }
    
    Set-Content "src/config/sentry.ts" -Value $sentryConfig -Encoding UTF8
    Write-ColorOutput "✅ Configuração do Sentry criada" $Green
    
    Write-ColorOutput "\n📋 Instruções Sentry:" $Yellow
    Write-ColorOutput "1. Acesse: https://sentry.io" $Reset
    Write-ColorOutput "2. Crie um projeto React" $Reset
    Write-ColorOutput "3. Copie o DSN" $Reset
    Write-ColorOutput "4. Adicione VITE_SENTRY_DSN=seu_dsn ao .env" $Reset
    Write-ColorOutput "5. Importe em main.tsx: import './config/sentry'" $Reset
}

function Setup-SupabaseMonitoring {
    Write-ColorOutput "\n🗄️ CONFIGURANDO MONITORAMENTO SUPABASE" $Blue
    Write-ColorOutput "======================================" $Blue
    
    Write-ColorOutput "\n📋 Configurações no Dashboard:" $Yellow
    Write-ColorOutput "1. Acesse: https://supabase.com/dashboard" $Reset
    Write-ColorOutput "2. Selecione projeto: yiornerygxhwfchnqslq" $Reset
    Write-ColorOutput "3. Configure em Settings > API:" $Reset
    Write-ColorOutput "   - Rate limiting habilitado" $Reset
    Write-ColorOutput "   - CORS configurado" $Reset
    Write-ColorOutput "4. Em Logs:" $Reset
    Write-ColorOutput "   - Habilite log retention" $Reset
    Write-ColorOutput "   - Configure alertas para erros" $Reset
    Write-ColorOutput "5. Em Database > Logs:" $Reset
    Write-ColorOutput "   - Monitor slow queries" $Reset
    Write-ColorOutput "   - Configure performance insights" $Reset
    
    # Criar função de health check
    $healthCheck = @"
// Health check para Supabase
import { supabase } from '../integrations/supabase/client';

export interface HealthStatus {
  status: 'healthy' | 'degraded' | 'unhealthy';
  timestamp: string;
  services: {
    database: boolean;
    auth: boolean;
    storage: boolean;
    functions: boolean;
  };
  responseTime: number;
}

export async function checkHealth(): Promise<HealthStatus> {
  const startTime = Date.now();
  const services = {
    database: false,
    auth: false,
    storage: false,
    functions: false
  };
  
  try {
    // Test database
    const { error: dbError } = await supabase
      .from('user_profiles')
      .select('count')
      .limit(1);
    services.database = !dbError;
    
    // Test auth
    const { error: authError } = await supabase.auth.getSession();
    services.auth = !authError;
    
    // Test storage
    const { error: storageError } = await supabase.storage.listBuckets();
    services.storage = !storageError;
    
    // Test functions (opcional)
    try {
      const { error: funcError } = await supabase.functions.invoke('health');
      services.functions = !funcError;
    } catch {
      services.functions = false;
    }
    
  } catch (error) {
    console.error('Health check failed:', error);
  }
  
  const responseTime = Date.now() - startTime;
  const healthyServices = Object.values(services).filter(Boolean).length;
  const totalServices = Object.keys(services).length;
  
  let status: 'healthy' | 'degraded' | 'unhealthy';
  if (healthyServices === totalServices) {
    status = 'healthy';
  } else if (healthyServices >= totalServices / 2) {
    status = 'degraded';
  } else {
    status = 'unhealthy';
  }
  
  return {
    status,
    timestamp: new Date().toISOString(),
    services,
    responseTime
  };
}
"@
    
    if (-not (Test-Path "src/services")) {
        New-Item -ItemType Directory -Path "src/services" -Force | Out-Null
    }
    
    Set-Content "src/services/healthCheck.ts" -Value $healthCheck -Encoding UTF8
    Write-ColorOutput "✅ Health check criado" $Green
}

function Setup-WebVitalsMonitoring {
    Write-ColorOutput "\n⚡ CONFIGURANDO WEB VITALS" $Blue
    Write-ColorOutput "=========================" $Blue
    
    # Verificar se web-vitals está instalado
    $packageJson = Get-Content "package.json" | ConvertFrom-Json
    $hasWebVitals = $packageJson.dependencies."web-vitals" -or $packageJson.devDependencies."web-vitals"
    
    if (-not $hasWebVitals) {
        Write-ColorOutput "📦 Instalando web-vitals..." $Yellow
        npm install web-vitals
        
        if ($LASTEXITCODE -ne 0) {
            Write-ColorOutput "❌ Falha ao instalar web-vitals" $Red
            return
        }
    }
    
    # Criar configuração de Web Vitals
    $webVitalsConfig = @"
// Monitoramento de Web Vitals
import { getCLS, getFID, getFCP, getLCP, getTTFB } from 'web-vitals';

interface VitalMetric {
  name: string;
  value: number;
  rating: 'good' | 'needs-improvement' | 'poor';
  timestamp: number;
}

function sendToAnalytics(metric: VitalMetric) {
  // Enviar para Google Analytics
  if (typeof gtag !== 'undefined') {
    gtag('event', metric.name, {
      event_category: 'Web Vitals',
      event_label: metric.rating,
      value: Math.round(metric.value),
      non_interaction: true,
    });
  }
  
  // Enviar para Vercel Analytics
  if (typeof window !== 'undefined' && (window as any).va) {
    (window as any).va('track', 'Web Vital', {
      metric: metric.name,
      value: metric.value,
      rating: metric.rating
    });
  }
  
  // Log para desenvolvimento
  if (process.env.NODE_ENV === 'development') {
    console.log('Web Vital:', metric);
  }
}

function getRating(name: string, value: number): 'good' | 'needs-improvement' | 'poor' {
  const thresholds = {
    CLS: [0.1, 0.25],
    FID: [100, 300],
    FCP: [1800, 3000],
    LCP: [2500, 4000],
    TTFB: [800, 1800]
  };
  
  const [good, poor] = thresholds[name as keyof typeof thresholds] || [0, 0];
  
  if (value <= good) return 'good';
  if (value <= poor) return 'needs-improvement';
  return 'poor';
}

export function initWebVitals() {
  const handleMetric = (metric: any) => {
    const vitalMetric: VitalMetric = {
      name: metric.name,
      value: metric.value,
      rating: getRating(metric.name, metric.value),
      timestamp: Date.now()
    };
    
    sendToAnalytics(vitalMetric);
  };
  
  getCLS(handleMetric);
  getFID(handleMetric);
  getFCP(handleMetric);
  getLCP(handleMetric);
  getTTFB(handleMetric);
}
"@
    
    Set-Content "src/utils/webVitals.ts" -Value $webVitalsConfig -Encoding UTF8
    Write-ColorOutput "✅ Configuração de Web Vitals criada" $Green
    
    Write-ColorOutput "\n📋 Para usar:" $Yellow
    Write-ColorOutput "1. Importe em main.tsx: import { initWebVitals } from './utils/webVitals'" $Reset
    Write-ColorOutput "2. Chame: initWebVitals() após o render" $Reset
}

function Test-MonitoringSetup {
    Write-ColorOutput "\n🧪 TESTANDO CONFIGURAÇÃO DE MONITORAMENTO" $Blue
    Write-ColorOutput "==========================================" $Blue
    
    $results = @{}
    
    # Testar Vercel config
    if (Test-Path "vercel.json") {
        try {
            $vercelConfig = Get-Content "vercel.json" | ConvertFrom-Json
            $hasAnalytics = $vercelConfig.analytics.enabled -eq $true
            $hasSpeedInsights = $vercelConfig.speedInsights.enabled -eq $true
            
            if ($hasAnalytics -and $hasSpeedInsights) {
                $results["Vercel Analytics"] = "✅ Configurado"
            } else {
                $results["Vercel Analytics"] = "⚠️ Parcialmente configurado"
            }
        }
        catch {
            $results["Vercel Analytics"] = "❌ Erro na configuração"
        }
    } else {
        $results["Vercel Analytics"] = "❌ Não configurado"
    }
    
    # Testar Sentry
    if (Test-Path "src/config/sentry.ts") {
        $results["Sentry"] = "✅ Configurado"
    } else {
        $results["Sentry"] = "❌ Não configurado"
    }
    
    # Testar Health Check
    if (Test-Path "src/services/healthCheck.ts") {
        $results["Health Check"] = "✅ Configurado"
    } else {
        $results["Health Check"] = "❌ Não configurado"
    }
    
    # Testar Web Vitals
    if (Test-Path "src/utils/webVitals.ts") {
        $results["Web Vitals"] = "✅ Configurado"
    } else {
        $results["Web Vitals"] = "❌ Não configurado"
    }
    
    # Testar variáveis de ambiente
    $envVars = @("VITE_SENTRY_DSN", "VITE_GA_MEASUREMENT_ID")
    $envConfigured = 0
    
    foreach ($var in $envVars) {
        $value = [Environment]::GetEnvironmentVariable($var)
        if ($value) {
            $envConfigured++
        }
    }
    
    $results["Variáveis de Ambiente"] = "$envConfigured/$($envVars.Count) configuradas"
    
    # Mostrar resultados
    Write-ColorOutput "\n📊 Resultados:" $Blue
    foreach ($result in $results.GetEnumerator()) {
        Write-ColorOutput "   $($result.Key): $($result.Value)" $Reset
    }
    
    # Recomendações
    Write-ColorOutput "\n💡 Recomendações:" $Yellow
    Write-ColorOutput "1. Configure alertas no Vercel Dashboard" $Reset
    Write-ColorOutput "2. Defina thresholds para métricas críticas" $Reset
    Write-ColorOutput "3. Configure notificações por email/Slack" $Reset
    Write-ColorOutput "4. Monitore logs do Supabase regularmente" $Reset
    Write-ColorOutput "5. Execute health checks periódicos" $Reset
}

function Main {
    Write-ColorOutput "📊 CONFIGURADOR DE MONITORAMENTO" $Blue
    Write-ColorOutput "================================" $Blue
    Write-ColorOutput "Serviço: $Service | Ambiente: $Environment" $Yellow
    
    if ($Test) {
        Test-MonitoringSetup
        return
    }
    
    if (-not $Setup) {
        Write-ColorOutput "\n💡 Use -Setup para configurar monitoramento" $Yellow
        Write-ColorOutput "💡 Use -Test para validar configurações" $Yellow
        return
    }
    
    switch ($Service) {
        "vercel" {
            Setup-VercelMonitoring
        }
        "sentry" {
            Setup-SentryMonitoring
        }
        "supabase" {
            Setup-SupabaseMonitoring
        }
        "all" {
            Setup-VercelMonitoring
            Setup-SentryMonitoring
            Setup-SupabaseMonitoring
            Setup-WebVitalsMonitoring
        }
    }
    
    Write-ColorOutput "\n✅ PRÓXIMOS PASSOS:" $Green
    Write-ColorOutput "1. Configure as chaves de API necessárias" $Reset
    Write-ColorOutput "2. Execute: .\setup-monitoring.ps1 -Test" $Reset
    Write-ColorOutput "3. Configure alertas nos dashboards" $Reset
    Write-ColorOutput "4. Teste em produção" $Reset
}

# Executar script principal
Main