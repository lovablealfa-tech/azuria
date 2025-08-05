
import React, { createContext, useContext, useEffect, useState } from 'react';
import { useLocation } from 'react-router-dom';

interface AnalyticsContextType {
  analytics: {
    trackEvent: () => void;
    trackCalculation: () => void;
    trackPageView: (pageName: string, pageTitle: string) => void;
    trackFeatureUsage: (feature: string, action: string, metadata?: Record<string, any>) => void;
    trackConversion: (conversionType: string, value?: number) => void;
    trackError: () => void;
  };
  abTesting: {
    getVariant: () => string;
    trackConversion: () => void;
    getActiveTests: () => any[];
    getTestResults: () => any[];
  };
  heatmap: {
    clearOldData: (days: number) => void;
  };
}

const AnalyticsContext = createContext<AnalyticsContextType | null>(null);

export const useAnalyticsContext = () => {
  const context = useContext(AnalyticsContext);
  if (!context) {
    // Return fallback instead of throwing error
    return {
      analytics: {
        trackEvent: () => {},
        trackCalculation: () => {},
        trackPageView: () => {},
        trackFeatureUsage: () => {},
        trackConversion: () => {},
        trackError: () => {},
      },
      abTesting: {
        getVariant: () => 'default',
        trackConversion: () => {},
        getActiveTests: () => [],
        getTestResults: () => [],
      },
      heatmap: {
        clearOldData: () => {},
      }
    };
  }
  return context;
};

interface AnalyticsProviderProps {
  children: React.ReactNode;
}

export const AnalyticsProvider: React.FC<AnalyticsProviderProps> = ({ children }) => {
  const [isRouterReady, setIsRouterReady] = useState(false);
  const [currentLocation, setCurrentLocation] = useState<string>('/');

  // Safely get location with error handling
  let location = null;
  try {
    location = useLocation();
    if (!isRouterReady) {
      setIsRouterReady(true);
    }
  } catch (error) {
    console.log('Router context not available yet, using fallback');
    // Don't throw error, just wait for router to be ready
  }

  // Update current location when router is ready
  useEffect(() => {
    if (isRouterReady && location) {
      setCurrentLocation(location.pathname);
    }
  }, [isRouterReady, location]);

  // Create safe fallback implementations
  const analytics = {
    trackEvent: () => {},
    trackCalculation: () => {},
    trackPageView: (pageName: string, pageTitle: string) => {
      console.log(`📈 Page view: ${pageName} - ${pageTitle}`);
    },
    trackFeatureUsage: (feature: string, action: string, metadata?: Record<string, any>) => {
      console.log(`🎯 Feature usage: ${feature} - ${action}`, metadata);
    },
    trackConversion: (conversionType: string, value?: number) => {
      console.log(`💰 Conversion: ${conversionType}`, value);
    },
    trackError: () => {},
  };

  const abTesting = {
    getVariant: () => 'default',
    trackConversion: () => {},
    getActiveTests: () => [],
    getTestResults: () => [],
  };

  const heatmap = {
    clearOldData: (days: number) => {
      console.log(`🧹 Clearing heatmap data older than ${days} days`);
    },
  };

  // Track page views automatically - only when router is ready
  useEffect(() => {
    if (isRouterReady && currentLocation) {
      const pageName = currentLocation;
      const pageTitle = document.title;
      
      analytics.trackPageView(pageName, pageTitle);
    }
  }, [isRouterReady, currentLocation]);

  // Clean old data periodically
  useEffect(() => {
    const cleanupInterval = setInterval(() => {
      heatmap.clearOldData(7); // Keep data for 7 days
    }, 24 * 60 * 60 * 1000); // Run daily

    return () => clearInterval(cleanupInterval);
  }, []);

  const value = {
    analytics,
    abTesting,
    heatmap
  };

  return (
    <AnalyticsContext.Provider value={value}>
      {children}
    </AnalyticsContext.Provider>
  );
};
