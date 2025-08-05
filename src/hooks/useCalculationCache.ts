
import { useState, useEffect } from "react";
import { CalculationResult } from "@/types/simpleCalculator";

interface CacheItem {
  key: string;
  result: CalculationResult;
  timestamp: number;
  accessCount: number;
  lastAccessed: number;
}

interface CacheConfig {
  maxSize: number;
  ttl: number; // Time to live in milliseconds
  maxAccessCount: number;
}

const DEFAULT_CONFIG: CacheConfig = {
  maxSize: 100,
  ttl: 30 * 60 * 1000, // 30 minutes
  maxAccessCount: 1000
};

export const useCalculationCache = (config: Partial<CacheConfig> = {}) => {
  const finalConfig = { ...DEFAULT_CONFIG, ...config };
  const [cache, setCache] = useState<Map<string, CacheItem>>(new Map());

  // Generate cache key from calculation inputs
  const generateCacheKey = (
    cost: string,
    margin: number,
    tax: string,
    cardFee: string,
    otherCosts: string,
    shipping: string,
    includeShipping: boolean
  ): string => {
    return `${cost}-${margin}-${tax}-${cardFee}-${otherCosts}-${shipping}-${includeShipping}`;
  };

  // Check if cache item is valid
  const isValidCacheItem = (item: CacheItem): boolean => {
    const now = Date.now();
    const isNotExpired = (now - item.timestamp) < finalConfig.ttl;
    const isUnderAccessLimit = item.accessCount < finalConfig.maxAccessCount;
    return isNotExpired && isUnderAccessLimit;
  };

  // Clean expired items from cache
  const cleanExpiredItems = () => {
    setCache(prevCache => {
      const newCache = new Map(prevCache);
      const now = Date.now();
      
      for (const [key, item] of newCache.entries()) {
        if (!isValidCacheItem(item)) {
          newCache.delete(key);
        }
      }
      
      return newCache;
    });
  };

  // LRU eviction when cache is full
  const evictLRU = () => {
    setCache(prevCache => {
      if (prevCache.size < finalConfig.maxSize) return prevCache;
      
      const newCache = new Map(prevCache);
      let oldestKey = '';
      let oldestTime = Date.now();
      
      for (const [key, item] of newCache.entries()) {
        if (item.lastAccessed < oldestTime) {
          oldestTime = item.lastAccessed;
          oldestKey = key;
        }
      }
      
      if (oldestKey) {
        newCache.delete(oldestKey);
      }
      
      return newCache;
    });
  };

  // Get from cache
  const getFromCache = (
    cost: string,
    margin: number,
    tax: string,
    cardFee: string,
    otherCosts: string,
    shipping: string,
    includeShipping: boolean
  ): CalculationResult | null => {
    const key = generateCacheKey(cost, margin, tax, cardFee, otherCosts, shipping, includeShipping);
    const item = cache.get(key);
    
    if (!item || !isValidCacheItem(item)) {
      return null;
    }
    
    // Update access statistics
    setCache(prevCache => {
      const newCache = new Map(prevCache);
      const updatedItem = {
        ...item,
        accessCount: item.accessCount + 1,
        lastAccessed: Date.now()
      };
      newCache.set(key, updatedItem);
      return newCache;
    });
    
    return item.result;
  };

  // Set in cache
  const setInCache = (
    cost: string,
    margin: number,
    tax: string,
    cardFee: string,
    otherCosts: string,
    shipping: string,
    includeShipping: boolean,
    result: CalculationResult
  ) => {
    const key = generateCacheKey(cost, margin, tax, cardFee, otherCosts, shipping, includeShipping);
    const now = Date.now();
    
    const cacheItem: CacheItem = {
      key,
      result,
      timestamp: now,
      accessCount: 1,
      lastAccessed: now
    };
    
    setCache(prevCache => {
      const newCache = new Map(prevCache);
      
      // Evict LRU if necessary
      if (newCache.size >= finalConfig.maxSize) {
        let oldestKey = '';
        let oldestTime = Date.now();
        
        for (const [k, item] of newCache.entries()) {
          if (item.lastAccessed < oldestTime) {
            oldestTime = item.lastAccessed;
            oldestKey = k;
          }
        }
        
        if (oldestKey) {
          newCache.delete(oldestKey);
        }
      }
      
      newCache.set(key, cacheItem);
      return newCache;
    });
  };

  // Clear cache
  const clearCache = () => {
    setCache(new Map());
  };

  // Get cache stats
  const getCacheStats = () => {
    return {
      size: cache.size,
      maxSize: finalConfig.maxSize,
      hitRate: 0, // Could be calculated if we track hits/misses
      oldestItem: Math.min(...Array.from(cache.values()).map(item => item.timestamp)),
      totalAccesses: Array.from(cache.values()).reduce((sum, item) => sum + item.accessCount, 0)
    };
  };

  // Cleanup effect
  useEffect(() => {
    const interval = setInterval(cleanExpiredItems, 5 * 60 * 1000); // Clean every 5 minutes
    return () => clearInterval(interval);
  }, []);

  return {
    getFromCache,
    setInCache,
    clearCache,
    getCacheStats,
    cleanExpiredItems
  };
};
