
import { useState, useCallback, useMemo, useRef } from "react";
import { debounce } from "@/utils/performance";

// Hook otimizado para inputs com debounce
export const useOptimizedInput = (initialValue: string = "", debounceMs: number = 300) => {
  const [value, setValue] = useState(initialValue);
  const [debouncedValue, setDebouncedValue] = useState(initialValue);
  
  const debouncedSetValue = useCallback(
    debounce((newValue: string) => setDebouncedValue(newValue), debounceMs),
    [debounceMs]
  );

  const handleChange = useCallback((e: React.ChangeEvent<HTMLInputElement>) => {
    const newValue = e.target.value;
    setValue(newValue);
    debouncedSetValue(newValue);
  }, [debouncedSetValue]);

  return {
    value,
    debouncedValue,
    handleChange,
    setValue
  };
};

// Hook para cache inteligente de cálculos
export const useCalculationCache = () => {
  const cache = useRef(new Map<string, any>());
  const stats = useRef({ hits: 0, misses: 0 });
  const maxCacheSize = 100;

  const getCacheKey = useCallback((params: any) => {
    return JSON.stringify(params);
  }, []);

  const getFromCache = useCallback((params: any) => {
    const key = getCacheKey(params);
    const result = cache.current.get(key);
    if (result !== undefined) {
      stats.current.hits++;
      return result;
    } else {
      stats.current.misses++;
      return null;
    }
  }, [getCacheKey]);

  const setInCache = useCallback((params: any, result: any) => {
    const key = getCacheKey(params);
    
    // Limpar cache se muito grande
    if (cache.current.size >= maxCacheSize) {
      const firstKey = cache.current.keys().next().value;
      if (firstKey) cache.current.delete(firstKey);
    }
    
    cache.current.set(key, result);
  }, [getCacheKey, maxCacheSize]);

  const clearCache = useCallback(() => {
    cache.current.clear();
    stats.current = { hits: 0, misses: 0 };
  }, []);

  const getCacheStats = useCallback(() => {
    const totalRequests = stats.current.hits + stats.current.misses;
    return {
      size: cache.current.size,
      maxSize: maxCacheSize,
      hitRate: totalRequests > 0 ? stats.current.hits / totalRequests : 0
    };
  }, [maxCacheSize]);

  return {
    getFromCache,
    setInCache,
    clearCache,
    getCacheStats
  };
};

// Hook para operações retry
export const useRetryOperation = () => {
  const [isRetrying, setIsRetrying] = useState(false);
  const [retryCount, setRetryCount] = useState(0);
  const maxRetries = 3;

  const executeWithRetry = useCallback(async (
    operation: () => Promise<any>,
    onSuccess?: (result: any) => void,
    onError?: (error: any) => void
  ) => {
    setIsRetrying(true);
    let attempts = 0;

    while (attempts < maxRetries) {
      try {
        attempts++;
        const result = await operation();
        setRetryCount(0);
        setIsRetrying(false);
        onSuccess?.(result);
        return result;
      } catch (error) {
        setRetryCount(attempts);
        
        if (attempts >= maxRetries) {
          setIsRetrying(false);
          onError?.(error);
          throw error;
        }
        
        // Delay progressivo: 1s, 2s, 4s
        await new Promise(resolve => setTimeout(resolve, 1000 * Math.pow(2, attempts - 1)));
      }
    }
  }, [maxRetries]);

  return {
    executeWithRetry,
    isRetrying,
    retryCount,
    maxRetries
  };
};

// Hook para monitoramento de performance
export const usePerformanceTracker = (componentName: string) => {
  const startTime = useRef<number>();
  const renderCount = useRef(0);

  const startTracking = useCallback(() => {
    const now = performance.now();
    console.log(`DEBUG startTracking: setting startTime to ${now}`);
    startTime.current = now;
  }, []);

  const endTracking = useCallback(() => {
    console.log(`DEBUG endTracking: startTime.current is ${startTime.current}`);
    if (startTime.current !== undefined) {
      const endTime = performance.now();
      const duration = endTime - startTime.current;
      console.log(`DEBUG endTracking: endTime=${endTime}, duration=${duration}`);
      renderCount.current++;
      
      if (duration > 16) { // Mais de 1 frame
        console.warn(`${componentName} render took ${Math.round(duration)}ms`);
      }
      
      startTime.current = undefined;
    }
  }, [componentName]);

  const resetTracking = useCallback(() => {
    renderCount.current = 0;
    startTime.current = undefined;
  }, []);

  return {
    startTracking,
    endTracking,
    resetTracking,
    renderCount: renderCount.current
  };
};
