
/**
 * Utilitários de performance e monitoramento - Somente para desenvolvimento
 */

// Monitorar renderizações lentas
export const measureRender = (componentName: string) => {
  const start = performance.now();
  
  return () => {
    const end = performance.now();
    const duration = end - start;
    
    if (duration > 16) { // Mais de 1 frame (16ms)
      console.warn(`🐌 Renderização lenta em ${componentName}: ${duration.toFixed(2)}ms`);
    }
  };
};

// Debounce para otimizar eventos frequentes
export const debounce = <T extends (...args: any[]) => any>(
  func: T,
  wait: number
): ((...args: Parameters<T>) => void) => {
  let timeout: NodeJS.Timeout;
  
  return (...args: Parameters<T>) => {
    clearTimeout(timeout);
    timeout = setTimeout(() => func(...args), wait);
  };
};

// Throttle para limitar execução de funções
export const throttle = <T extends (...args: any[]) => any>(
  func: T,
  limit: number
): ((...args: Parameters<T>) => void) => {
  let inThrottle: boolean;
  
  return (...args: Parameters<T>) => {
    if (!inThrottle) {
      func(...args);
      inThrottle = true;
      setTimeout(() => inThrottle = false, limit);
    }
  };
};

// Detectar problemas de memory leaks - APENAS EM DESENVOLVIMENTO
export const detectMemoryLeaks = () => {
  if (process.env.NODE_ENV !== 'development') return;
  
  if (typeof window !== 'undefined' && 'performance' in window) {
    const memory = (performance as any).memory;
    
    if (memory) {
      const used = memory.usedJSHeapSize / 1048576; // MB
      const total = memory.totalJSHeapSize / 1048576; // MB
      const limit = memory.jsHeapSizeLimit / 1048576; // MB
      
      console.log(`💾 Memory usage: ${used.toFixed(2)}MB / ${total.toFixed(2)}MB (limit: ${limit.toFixed(2)}MB)`);
      
      if (used / limit > 0.8) {
        console.warn('⚠️ High memory usage detected!');
      }
    }
  }
};

// Monitor de performance geral - DESABILITADO POR PADRÃO
export const performanceMonitor = {
  init() {
    // Só inicializar se explicitamente habilitado
    const enableMonitoring = localStorage.getItem('azuria-enable-perf-monitor') === 'true';
    
    if (!enableMonitoring || process.env.NODE_ENV !== 'development') {
      return;
    }
    
    if (typeof window !== 'undefined') {
      // Monitorar carregamento inicial
      window.addEventListener('load', () => {
        setTimeout(() => {
          const navigation = performance.getEntriesByType('navigation')[0] as PerformanceNavigationTiming;
          console.log(`⚡ Page load time: ${navigation.loadEventEnd - navigation.loadEventStart}ms`);
        }, 0);
      });
      
      // Monitorar memory periodicamente em desenvolvimento
      setInterval(detectMemoryLeaks, 60000); // A cada 60 segundos
    }
  }
};

// Hook para medir performance de componentes - OPCIONAL
export const usePerformanceMonitor = (componentName: string) => {
  const measureStart = () => measureRender(componentName);
  
  return { measureStart };
};
