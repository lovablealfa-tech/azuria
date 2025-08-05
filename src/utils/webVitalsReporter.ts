/**
 * Web Vitals Reporter - Monitoramento de Performance
 */

import { AnalyticsEvent } from '@/types/analytics';

interface WebVitalMetric {
  name: 'CLS' | 'FID' | 'FCP' | 'LCP' | 'TTFB' | 'INP';
  value: number;
  rating: 'good' | 'needs-improvement' | 'poor';
  delta: number;
  id: string;
  entries?: PerformanceEntry[];
}

interface PerformanceReport {
  metrics: WebVitalMetric[];
  deviceInfo: DeviceInfo;
  connectionInfo: ConnectionInfo;
  timestamp: number;
  sessionId: string;
  userId?: string;
}

interface DeviceInfo {
  userAgent: string;
  viewport: { width: number; height: number };
  deviceMemory?: number;
  hardwareConcurrency?: number;
  connectionType?: string;
}

interface ConnectionInfo {
  effectiveType?: string;
  downlink?: number;
  rtt?: number;
  saveData?: boolean;
}

class WebVitalsReporter {
  private metrics: Map<string, WebVitalMetric> = new Map();
  private sessionId: string;
  private isReporting: boolean = false;
  private reportQueue: PerformanceReport[] = [];
  private reportTimer?: NodeJS.Timeout;

  constructor() {
    this.sessionId = this.generateSessionId();
    this.initializeReporting();
  }

  private generateSessionId(): string {
    return `session_${Date.now()}_${Math.random().toString(36).substr(2, 9)}`;
  }

  async initializeReporting() {
    // Só ativar em produção ou se explicitamente habilitado
    const shouldReport = import.meta.env.PROD || 
                        localStorage.getItem('azuria-enable-vitals-reporting') === 'true';
    
    if (!shouldReport) {
      console.log('📊 Web Vitals: Reporting disabled in development');
      return;
    }

    this.isReporting = true;
    
    try {
      // Dynamic import to avoid loading web-vitals in development
      const webVitals = await import('web-vitals');
      
      if (webVitals) {
        const { onCLS, onFCP, onLCP, onTTFB, onINP } = webVitals;
        
        // Configurar coleta de métricas
        onCLS(this.handleMetric.bind(this), { reportAllChanges: true });
        onFCP(this.handleMetric.bind(this));
        onLCP(this.handleMetric.bind(this), { reportAllChanges: true });
        onTTFB(this.handleMetric.bind(this));
        
        // INP se disponível (substitui FID na nova versão)
        if (onINP) {
          onINP(this.handleMetric.bind(this), { reportAllChanges: true });
        }

        console.log('📊 Web Vitals: Reporting initialized');
        
        // Agendar envio de relatórios
        this.scheduleReporting();
      }
    } catch (error) {
      console.warn('📊 Web Vitals: Failed to initialize:', error);
    }
  }

  private handleMetric(metric: WebVitalMetric) {
    this.metrics.set(metric.name, metric);
    
    // Log em desenvolvimento
    if (import.meta.env.DEV) {
      const emoji = this.getMetricEmoji(metric.rating);
      console.log(
        `📊 ${emoji} [${metric.name}]:`, 
        `${metric.value.toFixed(2)}ms`, 
        `(${metric.rating})`
      );
    }

    // Reportar métricas críticas imediatamente
    if (metric.rating === 'poor' && this.shouldReportImmediately(metric)) {
      this.reportImmediately(metric);
    }
  }

  private getMetricEmoji(rating: string): string {
    switch (rating) {
      case 'good': return '✅';
      case 'needs-improvement': return '⚠️';
      case 'poor': return '❌';
      default: return '📊';
    }
  }

  private shouldReportImmediately(metric: WebVitalMetric): boolean {
    // Reportar imediatamente se for crítico
    const criticalThresholds = {
      CLS: 0.25,    // Muito ruim
      FID: 300,     // Muito lento
      LCP: 4000,    // Muito lento
      TTFB: 1800,   // Muito lento
      INP: 500      // Muito lento
    };

    return metric.value > (criticalThresholds[metric.name] || Infinity);
  }

  private async reportImmediately(metric: WebVitalMetric) {
    if (!this.isReporting) return;

    try {
      const report = this.createPerformanceReport([metric]);
      await this.sendReport(report);
      console.log(`📊 Critical metric reported: ${metric.name}`);
    } catch (error) {
      console.warn('📊 Failed to report critical metric:', error);
    }
  }

  private scheduleReporting() {
    // Enviar relatório a cada 30 segundos se houver métricas
    this.reportTimer = setInterval(() => {
      if (this.metrics.size > 0) {
        this.sendBatchReport();
      }
    }, 30000);

    // Enviar relatório quando a página for fechada
    window.addEventListener('beforeunload', () => {
      this.sendFinalReport();
    });

    // Enviar relatório quando a página ficar escondida
    document.addEventListener('visibilitychange', () => {
      if (document.visibilityState === 'hidden') {
        this.sendFinalReport();
      }
    });
  }

  private async sendBatchReport() {
    if (!this.isReporting || this.metrics.size === 0) return;

    try {
      const metrics = Array.from(this.metrics.values());
      const report = this.createPerformanceReport(metrics);
      
      // Adicionar à fila
      this.reportQueue.push(report);
      
      // Enviar fila se tiver mais de 3 relatórios
      if (this.reportQueue.length >= 3) {
        await this.flushReportQueue();
      }
      
      // Limpar métricas já reportadas
      this.metrics.clear();
    } catch (error) {
      console.warn('📊 Failed to send batch report:', error);
    }
  }

  private async sendFinalReport() {
    if (!this.isReporting) return;

    try {
      // Enviar métricas restantes
      if (this.metrics.size > 0) {
        const metrics = Array.from(this.metrics.values());
        const report = this.createPerformanceReport(metrics);
        this.reportQueue.push(report);
      }

      // Enviar toda a fila
      await this.flushReportQueue();
      
      console.log('📊 Final Web Vitals report sent');
    } catch (error) {
      console.warn('📊 Failed to send final report:', error);
    }
  }

  private async flushReportQueue() {
    if (this.reportQueue.length === 0) return;

    try {
      // Usar sendBeacon se disponível para melhor confiabilidade
      if (navigator.sendBeacon) {
        const data = JSON.stringify(this.reportQueue);
        navigator.sendBeacon('/api/analytics/web-vitals', data);
      } else {
        await fetch('/api/analytics/web-vitals', {
          method: 'POST',
          headers: { 'Content-Type': 'application/json' },
          body: JSON.stringify(this.reportQueue),
          keepalive: true
        });
      }
      
      this.reportQueue = [];
    } catch (error) {
      console.warn('📊 Failed to flush report queue:', error);
    }
  }

  private async sendReport(report: PerformanceReport) {
    try {
      await fetch('/api/analytics/web-vitals', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify([report])
      });
    } catch (error) {
      // Adicionar à fila para retry
      this.reportQueue.push(report);
      throw error;
    }
  }

  private createPerformanceReport(metrics: WebVitalMetric[]): PerformanceReport {
    return {
      metrics,
      deviceInfo: this.getDeviceInfo(),
      connectionInfo: this.getConnectionInfo(),
      timestamp: Date.now(),
      sessionId: this.sessionId,
      userId: this.getUserId()
    };
  }

  private getDeviceInfo(): DeviceInfo {
    const nav = navigator as any;
    
    return {
      userAgent: navigator.userAgent,
      viewport: {
        width: window.innerWidth,
        height: window.innerHeight
      },
      deviceMemory: nav.deviceMemory,
      hardwareConcurrency: navigator.hardwareConcurrency,
      connectionType: nav.connection?.type
    };
  }

  private getConnectionInfo(): ConnectionInfo {
    const connection = (navigator as any).connection;
    
    if (!connection) return {};
    
    return {
      effectiveType: connection.effectiveType,
      downlink: connection.downlink,
      rtt: connection.rtt,
      saveData: connection.saveData
    };
  }

  private getUserId(): string | undefined {
    // Tentar recuperar ID do usuário do localStorage ou sessão
    try {
      return localStorage.getItem('azuria-user-id') || undefined;
    } catch {
      return undefined;
    }
  }

  // Métodos públicos para analytics customizada
  public getMetrics(): WebVitalMetric[] {
    return Array.from(this.metrics.values());
  }

  public getPerformanceScore(): number {
    const metrics = this.getMetrics();
    if (metrics.length === 0) return 100;

    const scores = metrics.map(metric => {
      switch (metric.rating) {
        case 'good': return 100;
        case 'needs-improvement': return 50;
        case 'poor': return 0;
        default: return 50;
      }
    });

    return Math.round(scores.reduce((a, b) => a + b, 0) / scores.length);
  }

  public destroy() {
    this.isReporting = false;
    if (this.reportTimer) {
      clearInterval(this.reportTimer);
    }
    this.metrics.clear();
    this.reportQueue = [];
  }
}

// Instância global
let webVitalsReporter: WebVitalsReporter | null = null;

export const initWebVitalsReporting = () => {
  if (!webVitalsReporter) {
    webVitalsReporter = new WebVitalsReporter();
  }
  return webVitalsReporter;
};

export const getWebVitalsReporter = () => webVitalsReporter;

export const reportCustomMetric = (name: string, value: number, metadata?: Record<string, any>) => {
  if (!webVitalsReporter) return;

  // Criar evento de analytics personalizado
  const event: AnalyticsEvent = {
    event: 'custom_performance_metric',
    category: 'Performance',
    action: name,
    value,
    timestamp: Date.now(),
    metadata
  };

  // Enviar para sistema de analytics
  window.gtag?.('event', event.action, {
    event_category: event.category,
    value: event.value,
    custom_parameters: event.metadata
  });
};